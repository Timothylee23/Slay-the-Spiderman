using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Relics;

/// <summary>Uncommon: Your Attacks deal 2 additional damage to Webbed enemies (per hit).</summary>
public sealed class SpiderTracer : SpidermanRelic
{
    public override RelicRarity Rarity => RelicRarity.Uncommon;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new DamageVar(2, ValueProp.Unpowered)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    public override decimal ModifyDamageAdditive(Creature? target, decimal amount, ValueProp props, Creature? dealer, CardModel? cardSource, CardPlay? cardPlay)
    {
        if (dealer != Owner.Creature || target == null || !props.IsPoweredAttack() || !target.HasPower<WebbedPower>()) return 0m;
        return DynamicVars.Damage.BaseValue;
    }
}
