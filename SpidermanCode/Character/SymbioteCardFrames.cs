using BaseLib.Utils;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.Nodes.Cards;
using Spiderman.SpidermanCode.Extensions;
using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Character;

/// <summary>
/// While a player is in Spider Form, their Spider-Man cards get a black frame and writhing symbiote
/// tendrils around the edges. The patches restyle a card whenever the game (re)builds it on screen;
/// Refresh() restyles the cards already showing when Spider Form starts or ends.
/// </summary>
[HarmonyPatch(typeof(CardModel), nameof(CardModel.FrameMaterial), MethodType.Getter)]
public static class SymbioteCardFrames
{
    private const string OverlayName = "SpidermanSymbioteTendrils";

    // The tendril image is the card frame plus a margin on every side (see New-SymbioteTendrils in
    // tools/make-placeholder-art.ps1): frame 440 px wide, margin 80 px.
    private const float MarginRatio = 80f / 440f;

    private static ShaderMaterial? _black;
    private static ShaderMaterial Black => _black ??= ShaderUtils.GenerateHsv(1f, 0f, 0.22f);

    private static Texture2D? _tendrils;
    private static Texture2D? Tendrils => _tendrils ??= ResourceLoader.Load<Texture2D>("cards/symbiote_tendrils.png".ImagePath());

    private static readonly AccessTools.FieldRef<NCard, TextureRect> FrameField = AccessTools.FieldRefAccess<NCard, TextureRect>("_frame");

    [HarmonyPostfix]
    private static void UseSymbioteFrame(CardModel __instance, ref Material __result)
    {
        if (IsSymbiote(__instance)) __result = Black;
    }

    public static bool IsSymbiote(CardModel? card)
    {
        if (card == null || !card.IsMutable || card.VisualCardPool is not SpidermanCardPool) return false;
        var creature = card.Owner?.Creature;
        return creature != null && creature.HasPower<SpiderFormPower>();
    }

    /// <summary>Restyle every card currently on screen.</summary>
    public static void Refresh()
    {
        try
        {
            if (Engine.GetMainLoop() is not SceneTree tree) return;
            // Search every node: a type filter here only matches Godot's built-in class names, not C# ones like NCard.
            foreach (var card in tree.Root.FindChildren("*", "", true, false).OfType<NCard>())
            {
                if (card.Model == null || !card.IsNodeReady()) continue;
                var frame = FrameField(card);
                if (frame != null) frame.Material = card.Model.FrameMaterial;
                UpdateTendrils(card);
            }
        }
        catch (Exception e)
        {
            MainFile.Logger.Warn($"Could not restyle cards for Spider Form: {e.Message}");
        }
    }

    /// <summary>Add the tendril overlay to a symbiote card, or remove it from one that no longer is.</summary>
    public static void UpdateTendrils(NCard card)
    {
        var frame = FrameField(card);
        var parent = frame?.GetParent();
        if (frame == null || parent == null) return;
        var existing = parent.GetNodeOrNull<TextureRect>(OverlayName);

        if (!IsSymbiote(card.Model))
        {
            existing?.QueueFree();
            return;
        }
        if (existing != null || Tendrils == null) return;

        var size = frame.Size;
        if (size.X <= 0 && frame.Texture != null) size = frame.Texture.GetSize();
        if (size.X <= 0) return;
        var margin = size.X * MarginRatio;

        var overlay = new TextureRect
        {
            Name = OverlayName,
            Texture = Tendrils,
            ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
            StretchMode = TextureRect.StretchModeEnum.Scale,
            MouseFilter = Control.MouseFilterEnum.Ignore,
            Position = frame.Position - new Vector2(margin, margin),
            Size = size + new Vector2(margin * 2, margin * 2),
            Modulate = new Color(1, 1, 1, 0),
        };
        overlay.PivotOffset = overlay.Size / 2;
        // Just above the frame: over the card's border, under its art and text.
        parent.AddChild(overlay);
        parent.MoveChild(overlay, frame.GetIndex() + 1);

        // Creep in, then writhe: a slow pulse in size and opacity.
        overlay.Scale = new Vector2(0.9f, 0.9f);
        var appear = overlay.CreateTween().SetParallel();
        appear.TweenProperty(overlay, "modulate:a", 1f, 0.35f);
        appear.TweenProperty(overlay, "scale", Vector2.One, 0.35f).SetTrans(Tween.TransitionType.Back).SetEase(Tween.EaseType.Out);

        var writhe = overlay.CreateTween().SetLoops();
        writhe.TweenProperty(overlay, "scale", new Vector2(1.035f, 1.02f), 0.9f).SetTrans(Tween.TransitionType.Sine).SetEase(Tween.EaseType.InOut);
        writhe.TweenProperty(overlay, "scale", new Vector2(0.985f, 1.0f), 0.9f).SetTrans(Tween.TransitionType.Sine).SetEase(Tween.EaseType.InOut);
    }
}

/// <summary>Whenever the game rebuilds a card's visuals, add or remove its symbiote tendrils.</summary>
[HarmonyPatch(typeof(NCard), "Reload")]
public static class SymbioteCardReloadPatch
{
    [HarmonyPostfix]
    private static void AfterReload(NCard __instance)
    {
        try { SymbioteCardFrames.UpdateTendrils(__instance); }
        catch (Exception e) { MainFile.Logger.Warn($"Could not update symbiote tendrils: {e.Message}"); }
    }
}
