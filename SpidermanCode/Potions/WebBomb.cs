using MegaCrit.Sts2.Core.Entities.Potions;
using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Potions;

/// <summary>Uncommon: Apply 2 Webbed to ALL enemies.</summary>
public sealed class WebBomb : SpidermanPotion
{
    public override PotionRarity Rarity => PotionRarity.Uncommon;
    public override PotionUsage Usage => PotionUsage.CombatOnly;
    public override TargetType TargetType => TargetType.AllEnemies;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(2)];
    public override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    protected override async Task OnUse(PlayerChoiceContext choiceContext, Creature? target)
    {
        var enemies = Owner.Creature.CombatState!.HittableEnemies;
        await PowerCmd.Apply<WebbedPower>(choiceContext, enemies, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, null);
    }
}
