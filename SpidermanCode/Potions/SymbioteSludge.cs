using MegaCrit.Sts2.Core.Entities.Potions;
using Spiderman.SpidermanCode.Utils;

namespace Spiderman.SpidermanCode.Potions;

/// <summary>Rare: Add 3 random Attacks to your hand. They're free to play this turn.</summary>
public sealed class SymbioteSludge : SpidermanPotion
{
    public override PotionRarity Rarity => PotionRarity.Rare;
    public override PotionUsage Usage => PotionUsage.CombatOnly;
    public override TargetType TargetType => TargetType.Self;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new CardsVar(3)];

    protected override async Task OnUse(PlayerChoiceContext choiceContext, Creature? target)
    {
        await SymbioteAttacks.AddFreeRandomAttacks(Owner, DynamicVars.Cards.IntValue);
    }
}
