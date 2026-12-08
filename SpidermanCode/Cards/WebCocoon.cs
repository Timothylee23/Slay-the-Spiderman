using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>2 cost: Apply 3 Webbed and 2 Weak.</summary>
public sealed class WebCocoon() : SpidermanCard(2, CardType.Skill, CardRarity.Uncommon, TargetType.AnyEnemy)
{
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(3), new PowerVar<WeakPower>(2)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>(), HoverTipFactory.FromPower<WeakPower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        ArgumentNullException.ThrowIfNull(cardPlay.Target);
        await PowerCmd.Apply<WebbedPower>(choiceContext, cardPlay.Target, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, this);
        await PowerCmd.Apply<WeakPower>(choiceContext, cardPlay.Target, DynamicVars.Weak.BaseValue, Owner.Creature, this);
    }

    protected override void OnUpgrade()
    {
        DynamicVars["WebbedPower"].UpgradeValueBy(1);
        DynamicVars.Weak.UpgradeValueBy(1);
    }
}
