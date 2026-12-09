using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Factories;

namespace Spiderman.SpidermanCode.Utils;

/// <summary>Shared by Spider Form and Symbiote Sludge: adds random Attacks from the player's card pool to their hand, free this turn.</summary>
internal static class SymbioteAttacks
{
    public static async Task AddFreeRandomAttacks(Player player, int count)
    {
        if (count <= 0) return;
        var attacks = player.Character.CardPool
            .GetUnlockedCards(player.UnlockState, player.RunState.CardMultiplayerConstraint)
            .Where(c => c.Type == CardType.Attack);
        foreach (var card in CardFactory.GetDistinctForCombat(player, attacks, count, player.RunState.Rng.CombatCardGeneration))
        {
            card.SetToFreeThisTurn();
            await CardPileCmd.AddGeneratedCardToCombat(card, PileType.Hand, player);
        }
    }
}
