using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>Co-op: Apply 1 Webbed to ALL enemies. ALL other players gain 4 Block.</summary>
public sealed class CoveringFire() : SpidermanCard(1, CardType.Skill, CardRarity.Common, TargetType.AllEnemies)
{
    public override CardMultiplayerConstraint MultiplayerConstraint => CardMultiplayerConstraint.MultiplayerOnly;
    public override bool GainsBlock => true;
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(1), new BlockVar(4, ValueProp.Move)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        await PowerCmd.Apply<WebbedPower>(choiceContext, CombatState!.HittableEnemies, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, this);
        foreach (var ally in CoopHelpers.OtherLivingPlayers(this))
            await CreatureCmd.GainBlock(ally, DynamicVars.Block, cardPlay);
    }

    protected override void OnUpgrade()
    {
        DynamicVars["WebbedPower"].UpgradeValueBy(1);
        DynamicVars.Block.UpgradeValueBy(2);
    }
}
