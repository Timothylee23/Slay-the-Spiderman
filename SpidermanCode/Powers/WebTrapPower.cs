namespace Spiderman.SpidermanCode.Powers;

/// <summary>At the start of your turn, apply Webbed equal to the amount to ALL enemies.</summary>
public sealed class WebTrapPower : SpidermanPower
{
    public override PowerType Type => PowerType.Buff;
    public override PowerStackType StackType => PowerStackType.Counter;
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    public override async Task BeforeSideTurnStart(PlayerChoiceContext choiceContext, CombatSide side, IReadOnlyList<Creature> participants, ICombatState combatState)
    {
        if (!participants.Contains(Owner)) return;
        Flash();
        await PowerCmd.Apply<WebbedPower>(choiceContext, combatState.HittableEnemies, Amount, Owner, null);
    }
}
