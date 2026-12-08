using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>Rare power (the symbiote): Your Attacks deal 50% more damage. Start of each turn, add a random free
/// Attack to your hand. Lose 1 HP per Attack played. Upgrade: costs 2.</summary>
public sealed class SpiderForm() : SpidermanCard(3, CardType.Power, CardRarity.Rare, TargetType.Self)
{
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<SpiderFormPower>(1)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<SpiderFormPower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        await CreatureCmd.TriggerAnim(Owner.Creature, "PowerUp", Owner.Character.PowerUpAnimDelay);
        await PowerCmd.Apply<SpiderFormPower>(choiceContext, Owner.Creature, DynamicVars["SpiderFormPower"].BaseValue, Owner.Creature, this);
    }

    protected override void OnUpgrade() => EnergyCost.UpgradeBy(-1);
}
