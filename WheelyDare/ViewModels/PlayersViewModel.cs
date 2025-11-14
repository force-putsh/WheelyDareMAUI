using System.Collections.ObjectModel;
using System.Windows.Input;
using WheelyDare.Models;
using WheelyDare.Services;

namespace WheelyDare.ViewModels
{
    public class PlayersViewModel : BaseViewModel
    {
        private readonly IPlayerService _playerService;
        private string _playerName;
        private string _errorMessage;
        private bool _isAlertVisible;
        private bool _isFromMainPage;
        private string _continueButtonText;

        public PlayersViewModel(IPlayerService playerService)
        {
            _playerService = playerService;
            _isFromMainPage = false; // Par défaut, on considère qu'on vient de la landing page
            _continueButtonText = "Continuer au jeu";

            AddPlayerCommand = new Command(ExecuteAddPlayer, CanAddPlayer);
            RemovePlayerCommand = new Command<Player>(ExecuteRemovePlayer);
            NavigateBackCommand = new Command(ExecuteNavigateBack);
            // Modifier la commande pour ne plus utiliser CanContinueToDifficulty comme condition d'activation
            ContinueToDifficultyCommand = new Command(ExecuteContinue);
            _isAlertVisible = false;
        }

        public ObservableCollection<Player> Players => _playerService.Players;

        public string PlayerName
        {
            get => _playerName;
            set
            {
                if (SetProperty(ref _playerName, value))
                {
                    (AddPlayerCommand as Command)?.ChangeCanExecute();
                }
            }
        }

        public string ErrorMessage
        {
            get => _errorMessage;
            set => SetProperty(ref _errorMessage, value);
        }

        public bool IsAlertVisible
        {
            get => _isAlertVisible;
            set => SetProperty(ref _isAlertVisible, value);
        }

        public bool IsFromMainPage
        {
            get => _isFromMainPage;
            set => SetProperty(ref _isFromMainPage, value);
        }

        public string ContinueButtonText
        {
            get => _continueButtonText;
            set => SetProperty(ref _continueButtonText, value);
        }

        public ICommand AddPlayerCommand { get; }
        public ICommand RemovePlayerCommand { get; }
        public ICommand NavigateBackCommand { get; }
        public ICommand ContinueToDifficultyCommand { get; }

        // Méthode d'initialisation qui peut être appelée depuis la page
        public void Initialize(bool isFromMainPage)
        {
            IsFromMainPage = isFromMainPage;
            ContinueButtonText = isFromMainPage ? "Retourner au jeu" : "Continuer au jeu";
        }

        private bool CanAddPlayer() => !string.IsNullOrWhiteSpace(PlayerName);

        // Cette méthode est toujours utile pour vérifier le statut, mais n'est plus utilisée 
        // pour activer/désactiver le bouton
        private bool HasEnoughPlayers() => Players.Count >= 2;

        private void ExecuteAddPlayer()
        {
            if (_playerService.AddPlayer(PlayerName))
            {
                ErrorMessage = string.Empty;
                PlayerName = string.Empty;
                IsAlertVisible = false;
            }
            else
            {
                ErrorMessage = "Ce nom de joueur existe déjà ou est invalide";
            }
        }

        private void ExecuteRemovePlayer(Player player)
        {
            _playerService.RemovePlayer(player);
        }

        private async void ExecuteNavigateBack()
        {
            // Vérifier si le nombre de joueurs est suffisant
            if (Players.Count < 2)
            {
                // Afficher l'alerte et empêcher la navigation
                ErrorMessage = "Ajoutez au moins 2 joueurs pour continuer";
                IsAlertVisible = true;
                return;
            }

            // Si nombre suffisant, réinitialiser les alertes et naviguer
            IsAlertVisible = false;
            ErrorMessage = string.Empty;

            // Navigation sécurisée vers la page principale
            await Shell.Current.GoToAsync("..");
        }

        private async void ExecuteContinue()
        {
            // Vérification du nombre minimum de joueurs
            if (!HasEnoughPlayers())
            {
                ErrorMessage = "Ajoutez au moins 2 joueurs pour commencer";
                IsAlertVisible = true;
                return;
            }

            // Si nombre suffisant, réinitialiser les alertes et naviguer
            IsAlertVisible = false;
            ErrorMessage = string.Empty;

            try
            {
                if (IsFromMainPage)
                {
                    // Si on vient de la page principale, on y retourne
                    await Shell.Current.GoToAsync("//main");
                }
                else
                {
                    // Sinon, on va à la page de difficulté (landing page)
                    await Shell.Current.GoToAsync("//difficulty");
                }
            }
            catch (Exception ex)
            {
                // Afficher l'erreur pour le débogage
                ErrorMessage = $"Erreur de navigation: {ex.Message}";
                IsAlertVisible = true;
                System.Diagnostics.Debug.WriteLine($"Erreur de navigation: {ex.Message}");
            }
        }
    }
}