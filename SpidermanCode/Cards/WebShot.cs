using Spiderman.SpidermanCode.Powers;

namespace Spiderman.SpidermanCode.Cards;

/// <summary>Starter: Apply 2 Webbed. Draw 1 card.</summary>
public sealed class WebShot() : SpidermanCard(1, CardType.Skill, CardRarity.Basic, TargetType.AnyEnemy)
{
    protected override IEnumerable<DynamicVar> CanonicalVars => [new PowerVar<WebbedPower>(2), new CardsVar(1)];
    protected override IEnumerable<IHoverTip> ExtraHoverTips => [HoverTipFactory.FromPower<WebbedPower>()];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        ArgumentNullException.ThrowIfNull(cardPlay.Target);
        await PowerCmd.Apply<WebbedPower>(choiceContext, cardPlay.Target, DynamicVars["WebbedPower"].BaseValue, Owner.Creature, this);
        await CardPileCmd.Draw(choiceContext, DynamicVars.Cards.BaseValue, Owner);
    }

    protected override void OnUpgrade() => DynamicVars["WebbedPower"].UpgradeValueBy(1);
}
