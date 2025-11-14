using System.Collections.ObjectModel;
using WheelyDare.Models;

namespace WheelyDare.Services
{
    public class PlayerService : IPlayerService
    {
        private readonly ObservableCollection<Player> _players = new ObservableCollection<Player>();
        private Player _currentPlayer;
        private readonly Random _random = new Random();

        public ObservableCollection<Player> Players => _players;

        public Player CurrentPlayer
        {
            get => _currentPlayer;
            set => _currentPlayer = value;
        }

        public bool AddPlayer(string name)
        {
            if (string.IsNullOrWhiteSpace(name))
                return false;

            string playerName = name.Trim();

            // Vérifier si le nom existe déjà
            if (_players.Any(p => p.Name.Equals(playerName, StringComparison.OrdinalIgnoreCase)))
                return false;

            _players.Add(new Player(playerName));
            return true;
        }

        public bool RemovePlayer(Player player)
        {
            if (player == null)
                return false;

            return _players.Remove(player);
        }

        public Player GetRandomPlayer()
        {
            if (_players == null || _players.Count == 0)
                return null;

            int index = _random.Next(_players.Count);
            return _players[index];
        }
    }
}