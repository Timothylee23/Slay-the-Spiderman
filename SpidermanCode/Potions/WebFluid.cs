using MegaCrit.Sts2.Core.Entities.Potions;
using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Potions;

/// <summary>Common: Apply 4 Webbed to an enemy.</summary>
public sealed class WebFluid : SpidermanPotion
{
    public override PotionRarity Rarity => PotionRarity.Common;
    public override PotionUsage Usage => PotionUsage.CombatOnly;
    public override TargetType TargetType => TargetType.AnyEnemy;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(4)];
    public override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    protected override async Task OnUse(PlayerChoiceContext choiceContext, Creature? target)
    {
        AssertValidForTargetedPotion(target);
        await PowerCmd.Apply<WebbedPower>(choiceContext, target!, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, null);
    }
}
