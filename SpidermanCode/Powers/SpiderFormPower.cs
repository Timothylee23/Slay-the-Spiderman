using Spiderman.SpidermanCode.Character;
using Spiderman.SpidermanCode.Utils;

namespace Spiderman.SpidermanCode.Powers;

/// <summary>
/// Spider Form (the symbiote): your Attacks deal 50% more damage. At the start of your turn, add Amount random
/// Attacks to your hand that are free this turn. Whenever you play an Attack, lose 1 HP.
/// </summary>
public sealed class SpiderFormPower : SpidermanPower
{
    public override PowerType Type => PowerType.Buff;
    public override PowerStackType StackType => PowerStackType.Counter;

    // 1.5 = +50%. Does not grow with extra stacks; extra stacks only add more free Attacks per turn.
    protected override IEnumerable<DynamicVar> CanonicalVars => [new DynamicVar("DamageMultiplier", 1.5m), new HpLossVar(1)];

    // The symbiote takes over: switch to the black suit while this power is active.
    public override Task AfterApplied(Creature? applier, CardModel? cardSource)
    {
        SpidermanVisuals.SetSymbioteSuit(Owner, symbiote: true);
        SymbioteCardFrames.Refresh();
        return Task.CompletedTask;
    }

    public override Task AfterRemoved(Creature oldOwner)
    {
        SpidermanVisuals.SetSymbioteSuit(oldOwner, symbiote: false);
        SymbioteCardFrames.Refresh();
        return Task.CompletedTask;
    }

    public override decimal ModifyDamageMultiplicative(Creature? target, decimal amount, ValueProp props, Creature? dealer, CardModel? cardSource, CardPlay? cardPlay)
    {
        if (dealer != Owner || !props.IsPoweredAttack()) return 1m;
        return DynamicVars["DamageMultiplier"].BaseValue;
    }

    public override async Task AfterSideTurnStart(CombatSide side, IReadOnlyList<Creature> participants, ICombatState combatState)
    {
        if (!participants.Contains(Owner) || Owner.Player is not { } player) return;
        Flash();
        await SymbioteAttacks.AddFreeRandomAttacks(player, Amount);
    }

    public override async Task AfterCardPlayed(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        if (cardPlay.Card.Owner.Creature != Owner || cardPlay.Card.Type != CardType.Attack) return;
        Flash();
        await CreatureCmd.Damage(choiceContext, Owner, DynamicVars.HpLoss.BaseValue,
            ValueProp.Unblockable | ValueProp.Unpowered, null, null, null);
    }
}
