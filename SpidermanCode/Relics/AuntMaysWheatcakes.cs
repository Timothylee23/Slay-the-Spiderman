namespace Spiderman.SpidermanCode.Relics;

/// <summary>Common: Upon pickup, raise your Max HP by 8.</summary>
public sealed class AuntMaysWheatcakes : SpidermanRelic
{
    public override RelicRarity Rarity => RelicRarity.Common;
    public override bool HasUponPickupEffect => true;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new MaxHpVar(8)];

    public override async Task AfterObtained()
    {
        await CreatureCmd.GainMaxHp(Owner.Creature, DynamicVars.MaxHp.BaseValue);
    }
}
