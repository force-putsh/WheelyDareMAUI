using System.Collections.ObjectModel;
using WheelyDare.Models;

namespace WheelyDare.Services
{
    public interface IPlayerService
    {
        ObservableCollection<Player> Players { get; }
        Player CurrentPlayer { get; set; }

        bool AddPlayer(string name);
        bool RemovePlayer(Player player);
        Player GetRandomPlayer();
    }
}