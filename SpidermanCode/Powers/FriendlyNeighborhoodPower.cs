namespace Spiderman.SpidermanCode.Powers;

/// <summary>At the start of your turn, ALL other living players gain Block equal to the amount.</summary>
public sealed class FriendlyNeighborhoodPower : SpidermanPower
{
    public override PowerType Type => PowerType.Buff;
    public override PowerStackType StackType => PowerStackType.Counter;
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.Static(StaticHoverTip.Block)];

    public override async Task AfterSideTurnStart(CombatSide side, IReadOnlyList<Creature> participants, ICombatState combatState)
    {
        if (!participants.Contains(Owner)) return;
        var allies = combatState.GetTeammatesOf(Owner).Where(c => c != Owner && c is { IsAlive: true, IsPlayer: true }).ToList();
        if (allies.Count == 0) return;
        Flash();
        foreach (var ally in allies)
            await CreatureCmd.GainBlock(ally, Amount, ValueProp.Unpowered, null);
    }
}
