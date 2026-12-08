using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>Power: at the start of your turn, gain 3 Block.</summary>
public sealed class SpiderSense() : SpidermanCard(1, CardType.Power, CardRarity.Uncommon, TargetType.Self)
{
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<SpiderSensePower>(3)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<SpiderSensePower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        await CreatureCmd.TriggerAnim(Owner.Creature, "PowerUp", Owner.Character.PowerUpAnimDelay);
        await PowerCmd.Apply<SpiderSensePower>(choiceContext, Owner.Creature, DynamicVars["SpiderSensePower"].BaseValue, Owner.Creature, this);
    }

    protected override void OnUpgrade() => DynamicVars["SpiderSensePower"].UpgradeValueBy(1);
}
