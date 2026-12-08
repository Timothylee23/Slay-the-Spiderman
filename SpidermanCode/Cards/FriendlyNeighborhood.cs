using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>Co-op power: At the start of your turn, ALL other players gain 3 Block.</summary>
public sealed class FriendlyNeighborhood() : SpidermanCard(2, CardType.Power, CardRarity.Uncommon, TargetType.Self)
{
    public override CardMultiplayerConstraint MultiplayerConstraint => CardMultiplayerConstraint.MultiplayerOnly;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<FriendlyNeighborhoodPower>(3)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<FriendlyNeighborhoodPower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        await CreatureCmd.TriggerAnim(Owner.Creature, "PowerUp", Owner.Character.PowerUpAnimDelay);
        await PowerCmd.Apply<FriendlyNeighborhoodPower>(choiceContext, Owner.Creature, DynamicVars["FriendlyNeighborhoodPower"].BaseValue, Owner.Creature, this);
    }

    protected override void OnUpgrade() => DynamicVars["FriendlyNeighborhoodPower"].UpgradeValueBy(2);
}
