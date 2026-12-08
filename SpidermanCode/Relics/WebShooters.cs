using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Relics;

/// <summary>Starter relic: at the start of each combat, apply 1 Webbed to ALL enemies.</summary>
public sealed class WebShooters : SpidermanRelic
{
    public override RelicRarity Rarity => RelicRarity.Starter;

    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(1m)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    public override async Task BeforeSideTurnStart(PlayerChoiceContext choiceContext, CombatSide side, IReadOnlyList<Creature> participants, ICombatState combatState)
    {
        if (participants.Contains(Owner.Creature) && Owner.PlayerCombatState!.TurnNumber <= 1)
        {
            Flash();
            await PowerCmd.Apply<WebbedPower>(choiceContext, combatState.HittableEnemies, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, null);
        }
    }
}
