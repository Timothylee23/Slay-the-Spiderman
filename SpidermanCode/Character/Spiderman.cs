using BaseLib.Abstracts;
using BaseLib.Utils.NodeFactories;
using Spiderman.SpidermanCode.Extensions;
using Godot;
using MegaCrit.Sts2.Core.Nodes.Combat;
using MegaCrit.Sts2.Core.Entities.Characters;
using MegaCrit.Sts2.Core.Models;
using Spiderman.SpidermanCode.Cards;
using Spiderman.SpidermanCode.Relics;

namespace Spiderman.SpidermanCode.Character;

public class Spiderman : PlaceholderCharacterModel
{
    public const string CharacterId = "Spiderman";

    public static readonly Color Color = new("e23636"); // Spidey red

    public override Color NameColor => Color;
    public override CharacterGender Gender => CharacterGender.Masculine;
    public override int StartingHp => 72;

    public override IEnumerable<CardModel> StartingDeck => [
        ModelDb.Card<StrikeSpiderman>(),
        ModelDb.Card<StrikeSpiderman>(),
        ModelDb.Card<StrikeSpiderman>(),
        ModelDb.Card<StrikeSpiderman>(),
        ModelDb.Card<StrikeSpiderman>(),
        ModelDb.Card<DefendSpiderman>(),
        ModelDb.Card<DefendSpiderman>(),
        ModelDb.Card<DefendSpiderman>(),
        ModelDb.Card<DefendSpiderman>(),
        ModelDb.Card<WebShot>()
    ];

    public override IReadOnlyList<RelicModel> StartingRelics =>
    [
        ModelDb.Relic<WebShooters>()
    ];
    
    public override CardPoolModel CardPool => ModelDb.CardPool<SpidermanCardPool>();
    public override RelicPoolModel RelicPool => ModelDb.RelicPool<SpidermanRelicPool>();
    public override PotionPoolModel PotionPool => ModelDb.PotionPool<SpidermanPotionPool>();
    
    /*  PlaceholderCharacterModel will utilize placeholder basegame assets for most of your character assets until you
        override all the other methods that define those assets. 
        These are just some of the simplest assets, given some placeholders to differentiate your character with. 
        You don't have to, but you're suggested to rename these images. */
    public override Control CustomIcon
    {
        get
        {
            var icon = NodeFactory<Control>.CreateFromResource(CustomIconTexturePath);
            icon.SetAnchorsAndOffsetsPreset(Control.LayoutPreset.FullRect);
            return icon;
        }
    }
    public override string CustomIconTexturePath => "character_icon_char_name.png".CharacterUiPath();
    public override string CustomCharacterSelectIconPath => "char_select_char_name.png".CharacterUiPath();
    public override string CustomCharacterSelectLockedIconPath => "char_select_char_name_locked.png".CharacterUiPath();
    public override string CustomMapMarkerPath => "map_marker_char_name.png".CharacterUiPath();

    /// <summary>
    /// In-combat body: the image Spiderman/images/charui/combat.png, animated in code (see SpidermanVisuals)
    /// instead of the placeholder Ironclad model.
    /// Rest site and merchant scenes still use the placeholder until we make scenes for them.
    /// </summary>
    public override NCreatureVisuals? CreateCustomVisuals() => SpidermanVisuals.Create();

    /// <summary>Character select background: our own scene if it was built at startup, otherwise the placeholder.</summary>
    public override string CustomCharacterSelectBg =>
        MainFile.HasCharacterSelectBackground ? CharacterSelectBackground.ScenePath : base.CustomCharacterSelectBg;

    /// <summary>How long the game waits for the death animation (matches SpidermanVisuals' Dead animation).</summary>
    public override float DeathAnimTime => 1.0f;
}