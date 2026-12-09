using MegaCrit.Sts2.Core.Entities.Players;
using Spiderman.SpidermanCode.Cards;

namespace Spiderman.SpidermanCode.Relics;

/// <summary>Uncommon: At the start of each combat, add a Web Shot to your hand.</summary>
public sealed class SpareCartridge : SpidermanRelic
{
    public override RelicRarity Rarity => RelicRarity.Uncommon;
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromCard<WebShot>()];

    public override async Task BeforeHandDraw(Player player, PlayerChoiceContext choiceContext, ICombatState combatState)
    {
        if (player != Owner || Owner.PlayerCombatState!.TurnNumber > 1) return;
        Flash();
        var card = combatState.CreateCard<WebShot>(Owner);
        await CardPileCmd.AddGeneratedCardToCombat(card, PileType.Hand, Owner);
    }
}
