using BaseLib.Utils.NodeFactories;
using Godot;
using MegaCrit.Sts2.Core.Nodes.Combat;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using Spiderman.SpidermanCode.Extensions;

namespace Spiderman.SpidermanCode.Character;

/// <summary>
/// Builds Spider-Man's in-combat body: the still image from charui/combat.png plus an AnimationPlayer whose
/// animations are made in code by moving, squashing, tilting and tinting that image.
///
/// BaseLib finds the AnimationPlayer and plays animations by the names the game uses:
/// Idle, Attack, Hit, Cast, Dead (and Relaxed). Anything else falls back to Idle.
/// </summary>
internal static class SpidermanVisuals
{
    private const string Sprite = "Visuals"; // node name BaseLib gives the image
    private const string Idle = "Idle";
    private const string Dead = "Dead";

    public static NCreatureVisuals Create()
    {
        var visuals = NodeFactory<NCreatureVisuals>.CreateFromResource("combat.png".CharacterUiPath());
        var sprite = visuals.GetNodeOrNull<Node2D>(Sprite);
        if (sprite == null)
        {
            MainFile.Logger.Warn("Spider-Man visuals: no 'Visuals' node found, skipping animations.");
            return visuals;
        }

        var basePos = sprite.Position;
        var library = new AnimationLibrary();
        library.AddAnimation(Idle, MakeIdle(basePos));
        library.AddAnimation("Relaxed", MakeIdle(basePos));
        library.AddAnimation("Attack", MakeAttack(basePos));
        library.AddAnimation("Hit", MakeHit(basePos));
        library.AddAnimation("Cast", MakeCast(basePos));
        library.AddAnimation(Dead, MakeDead(basePos));

        var player = new AnimationPlayer { Name = "SpidermanAnimations" };
        player.AddAnimationLibrary("", library);
        visuals.AddChild(player);
        player.RootNode = player.GetPathTo(visuals);
        player.Autoplay = Idle;

        // One-shot animations return to the idle loop when they finish (death stays down).
        player.AnimationFinished += name =>
        {
            var finished = name.ToString();
            if (finished != Idle && finished != Dead && GodotObject.IsInstanceValid(player))
                player.Play(Idle);
        };
        return visuals;
    }

    /// <summary>
    /// Switches a Spider-Man creature between the normal suit and the black symbiote suit (Spider Form).
    /// Does nothing for other characters or outside combat. Animations keep working because they move the
    /// image node, not a specific picture.
    /// </summary>
    public static void SetSymbioteSuit(Creature creature, bool symbiote)
    {
        if (creature.Player?.Character is not Spiderman) return;
        var sprite = NCombatRoom.Instance?.GetCreatureNode(creature)?.Visuals?.GetNodeOrNull<Sprite2D>(Sprite);
        if (sprite == null) return;

        var texture = ResourceLoader.Load<Texture2D>((symbiote ? "combat_symbiote.png" : "combat.png").CharacterUiPath());
        if (texture == null)
        {
            MainFile.Logger.Warn("Spider-Man visuals: suit texture missing.");
            return;
        }
        sprite.Texture = texture;

        if (symbiote)
        {
            // Dark pulse as the symbiote takes over: start nearly black and fade back to full colour.
            sprite.Modulate = new Color(0.15f, 0.1f, 0.2f);
            sprite.CreateTween().TweenProperty(sprite, "modulate", Colors.White, 0.5f);
        }
    }

    // Gentle breathing: a slow squash-and-stretch with a small bob.
    private static Animation MakeIdle(Vector2 basePos)
    {
        var anim = NewAnimation(2.0f, loop: true);
        Keys(anim, "scale", (0f, new Vector2(1f, 1f)), (1.0f, new Vector2(1.025f, 0.975f)), (2.0f, new Vector2(1f, 1f)));
        Keys(anim, "position", (0f, basePos), (1.0f, basePos + new Vector2(0, 4)), (2.0f, basePos));
        return anim;
    }

    // Wind up, lunge forward (to the right, toward the enemies), snap back.
    private static Animation MakeAttack(Vector2 basePos)
    {
        var anim = NewAnimation(0.5f);
        Keys(anim, "position",
            (0f, basePos), (0.1f, basePos + new Vector2(-14, 2)), (0.22f, basePos + new Vector2(55, -10)),
            (0.5f, basePos));
        Keys(anim, "rotation", (0f, 0f), (0.1f, -0.08f), (0.22f, 0.18f), (0.5f, 0f));
        return anim;
    }

    // Knocked back with a red flash.
    private static Animation MakeHit(Vector2 basePos)
    {
        var anim = NewAnimation(0.4f);
        Keys(anim, "position", (0f, basePos), (0.08f, basePos + new Vector2(-22, 0)), (0.4f, basePos));
        Keys(anim, "rotation", (0f, 0f), (0.08f, -0.12f), (0.4f, 0f));
        Keys(anim, "modulate", (0f, Colors.White), (0.06f, new Color(1f, 0.45f, 0.45f)), (0.4f, Colors.White));
        return anim;
    }

    // A quick hop with a stretch, like flipping into a web pose.
    private static Animation MakeCast(Vector2 basePos)
    {
        var anim = NewAnimation(0.55f);
        Keys(anim, "position", (0f, basePos), (0.12f, basePos + new Vector2(0, 6)), (0.3f, basePos + new Vector2(0, -34)), (0.55f, basePos));
        Keys(anim, "scale",
            (0f, new Vector2(1f, 1f)), (0.12f, new Vector2(1.08f, 0.9f)), (0.3f, new Vector2(0.94f, 1.08f)),
            (0.55f, new Vector2(1f, 1f)));
        return anim;
    }

    // Topple backwards and fade a little. Holds the last frame.
    private static Animation MakeDead(Vector2 basePos)
    {
        var anim = NewAnimation(0.9f);
        Keys(anim, "rotation", (0f, 0f), (0.9f, -1.45f));
        Keys(anim, "position", (0f, basePos), (0.9f, basePos + new Vector2(-40, 150)));
        Keys(anim, "modulate", (0f, Colors.White), (0.9f, new Color(0.7f, 0.7f, 0.7f, 0.6f)));
        return anim;
    }

    private static Animation NewAnimation(float length, bool loop = false) => new()
    {
        Length = length,
        LoopMode = loop ? Animation.LoopModeEnum.Linear : Animation.LoopModeEnum.None,
    };

    private static void Keys(Animation anim, string property, params (float time, Variant value)[] keys)
    {
        var track = anim.AddTrack(Animation.TrackType.Value);
        anim.TrackSetPath(track, $"{Sprite}:{property}");
        anim.TrackSetInterpolationType(track, Animation.InterpolationType.Cubic);
        foreach (var (time, value) in keys)
            anim.TrackInsertKey(track, time, value);
    }
}
