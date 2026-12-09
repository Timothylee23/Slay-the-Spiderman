using MegaCrit.Sts2.Core.Rooms;

namespace Spiderman.SpidermanCode.Relics;

/// <summary>Common: After each combat, gain 12 Gold (selling photos of yourself).</summary>
public sealed class DailyBugle : SpidermanRelic
{
    public override RelicRarity Rarity => RelicRarity.Common;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new GoldVar(12)];

    public override async Task AfterCombatVictory(CombatRoom _)
    {
        if (Owner.Creature.IsDead) return;
        Flash();
        await PlayerCmd.GainGold(DynamicVars.Gold.BaseValue, Owner);
    }
}
