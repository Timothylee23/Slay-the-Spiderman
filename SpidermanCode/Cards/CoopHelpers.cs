namespace Spiderman.SpidermanCode.Cards;

/// <summary>Shared lookups for the co-op cards.</summary>
internal static class CoopHelpers
{
    /// <summary>Every living player in the fight, including the card's owner.</summary>
    public static IEnumerable<Creature> LivingPlayers(CardModel card) =>
        card.CombatState!.GetTeammatesOf(card.Owner.Creature).Where(c => c is { IsAlive: true, IsPlayer: true }).ToList();

    /// <summary>Every living player in the fight except the card's owner.</summary>
    public static IEnumerable<Creature> OtherLivingPlayers(CardModel card) =>
        LivingPlayers(card).Where(c => c != card.Owner.Creature).ToList();
}
