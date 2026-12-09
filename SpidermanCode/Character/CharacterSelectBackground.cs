using Godot;
using Spiderman.SpidermanCode.Extensions;

namespace Spiderman.SpidermanCode.Character;

/// <summary>
/// The character select screen loads a Godot scene for each character's background. Our build tool can't pack
/// .tscn files, so the scene is built here at startup (a full-screen image of charui/char_select_bg.png) and
/// saved to the game's user folder, where the game can load it like any other scene.
/// </summary>
internal static class CharacterSelectBackground
{
    public const string ScenePath = "user://spiderman_mod/char_select_bg_spiderman.tscn";

    /// <summary>Builds and saves the scene. Returns false (and the placeholder background is used) on failure.</summary>
    public static bool Build()
    {
        try
        {
            var texture = ResourceLoader.Load<Texture2D>("char_select_bg.png".CharacterUiPath());
            if (texture == null)
            {
                MainFile.Logger.Warn("Character select background image missing; using the placeholder background.");
                return false;
            }

            var root = new Control { Name = "SpidermanCharSelectBg", MouseFilter = Control.MouseFilterEnum.Ignore };
            root.SetAnchorsPreset(Control.LayoutPreset.FullRect);

            var image = new TextureRect
            {
                Name = "Background",
                Texture = texture,
                ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
                StretchMode = TextureRect.StretchModeEnum.KeepAspectCovered,
                MouseFilter = Control.MouseFilterEnum.Ignore,
            };
            root.AddChild(image);
            image.Owner = root; // children need an owner to be saved into the scene
            image.SetAnchorsPreset(Control.LayoutPreset.FullRect);

            var scene = new PackedScene();
            var packError = scene.Pack(root);
            root.Free();
            if (packError != Error.Ok)
            {
                MainFile.Logger.Warn($"Could not pack character select background: {packError}");
                return false;
            }

            DirAccess.MakeDirRecursiveAbsolute(ScenePath.GetBaseDir());
            var saveError = ResourceSaver.Save(scene, ScenePath);
            if (saveError != Error.Ok)
            {
                MainFile.Logger.Warn($"Could not save character select background: {saveError}");
                return false;
            }
            return true;
        }
        catch (Exception e)
        {
            MainFile.Logger.Warn($"Character select background failed, using the placeholder: {e.Message}");
            return false;
        }
    }
}
