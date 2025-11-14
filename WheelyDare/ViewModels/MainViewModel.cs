using System.Windows.Input;
using WheelyDare.Models;
using WheelyDare.Services;
using Microsoft.Maui.Controls;
using System.Collections.Generic;
using WheelyDare.Controls;

namespace WheelyDare.ViewModels
{
    public class MainViewModel : BaseViewModel
    {
        private readonly IPlayerService _playerService;
        private readonly IChallengeService _challengeService;
        private bool _isSpinning;
        private Player? _currentPlayer;
        private float _rotationAngle;
        private string _statusMessage = string.Empty;
        private bool _canSpin;
        private bool _canChooseChallenge;
        private bool _canContinueIteration;
        private ChallengeDifficulty _selectedDifficulty;
        private bool _hasSpunWheel; // Nouvelle propriété pour suivre si la roue a été tournée dans cette session
        private Challenge? _currentChallenge;
        private bool _isAlertVisible;

        public MainViewModel(IPlayerService playerService, IChallengeService challengeService)
        {
            _playerService = playerService;
            _challengeService = challengeService;
            _selectedDifficulty = ChallengeDifficulty.Medium;
            _hasSpunWheel = false; // Initialiser à false au démarrage
            _statusMessage = "Bienvenue au jeu!"; // Initialiser pour éviter les problèmes de nullabilité

            SpinWheelCommand = new Command(ExecuteSpinWheel, () => CanSpin);
            TruthCommand = new Command(ExecuteTruthChallenge, () => CanChooseChallenge);
            DareCommand = new Command(ExecuteDareChallenge, () => CanChooseChallenge);
            NavigateToPlayersCommand = new Command(ExecuteNavigateToPlayers);
            ContinueIterationCommand = new Command(ExecuteContinueIteration, () => CanContinueIteration);
            ChangeDifficultyCommand = new Command<string>(ExecuteChangeDifficulty);
            CloseAlertCommand = new Command(ExecuteCloseAlert);

            // get difficulty from preferences
            var savedDifficulty = Preferences.Get("SelectedDifficulty", string.Empty);
            if (!string.IsNullOrEmpty(savedDifficulty) && Enum.TryParse<ChallengeDifficulty>(savedDifficulty, true, out var savedEnum))
            {
                SelectedDifficulty = savedEnum;
            }
            else
            {
                SelectedDifficulty = ChallengeDifficulty.Medium; // Valeur par défaut
            }
        }

        public bool IsSpinning
        {
            get => _isSpinning;
            set
            {
                if (SetProperty(ref _isSpinning, value))
                {
                    UpdateCommands();
                }
            }
        }

        public Player? CurrentPlayer
        {
            get => _currentPlayer;
            set => SetProperty(ref _currentPlayer, value);
        }

        public Challenge? CurrentChallenge
        {
            get => _currentChallenge;
            set => SetProperty(ref _currentChallenge, value);
        }

        public bool IsAlertVisible
        {
            get => _isAlertVisible;
            set => SetProperty(ref _isAlertVisible, value);
        }

        public float RotationAngle
        {
            get => _rotationAngle;
            set => SetProperty(ref _rotationAngle, value);
        }

        public string StatusMessage
        {
            get => _statusMessage;
            set => SetProperty(ref _statusMessage, value);
        }

        public bool CanSpin
        {
            get => _canSpin;
            private set => SetProperty(ref _canSpin, value);
        }

        public bool CanChooseChallenge
        {
            get => _canChooseChallenge;
            private set => SetProperty(ref _canChooseChallenge, value);
        }

        public bool CanContinueIteration
        {
            get => _canContinueIteration;
            private set => SetProperty(ref _canContinueIteration, value);
        }

        public ChallengeDifficulty SelectedDifficulty
        {
            get => _selectedDifficulty;
            set
            {
                if (SetProperty(ref _selectedDifficulty, value))
                {
                    _challengeService.CurrentDifficulty = value;
                    OnPropertyChanged(nameof(IsEasySelected));
                    OnPropertyChanged(nameof(IsMediumSelected));
                    OnPropertyChanged(nameof(IsHardSelected));
                    OnPropertyChanged(nameof(DifficultyText));
                }
            }
        }

        public bool IsEasySelected => SelectedDifficulty == ChallengeDifficulty.Easy;
        public bool IsMediumSelected => SelectedDifficulty == ChallengeDifficulty.Medium;
        public bool IsHardSelected => SelectedDifficulty == ChallengeDifficulty.Hard;

        public string DifficultyText => $"Difficulté : {GetDifficultyDisplayText(SelectedDifficulty)}";

        public System.Collections.ObjectModel.ObservableCollection<Player> Players => _playerService.Players;

        public ICommand SpinWheelCommand { get; }
        public ICommand TruthCommand { get; }
        public ICommand DareCommand { get; }
        public ICommand NavigateToPlayersCommand { get; }
        public ICommand ContinueIterationCommand { get; }
        public ICommand ChangeDifficultyCommand { get; }
        public ICommand CloseAlertCommand { get; }

        public void Initialize()
        {
            _hasSpunWheel = false; // Réinitialiser à chaque initialisation de la vue
            UpdateStatusMessage();
            UpdateCommands();
        }

        private void UpdateStatusMessage()
        {
            if (Players.Count < 2)
            {
                StatusMessage = "Ajoutez au moins deux joueurs pour commencer";
                return;
            }

            if (CurrentPlayer == null)
            {
                StatusMessage = "Tournez la roue pour sélectionner un joueur";
                return;
            }

            StatusMessage = $"C'est au tour de {CurrentPlayer.Name}";
        }

        private void UpdateCommands()
        {
            // Peut tourner si a au moins 2 joueurs et n'est pas en train de tourner
            CanSpin = Players.Count >= 2 && !IsSpinning;

            // Peut choisir un défi si un joueur est sélectionné, la roue n'est pas en train de tourner,
            // et la roue a été tournée au moins une fois dans cette session
            CanChooseChallenge = CurrentPlayer != null && !IsSpinning && _hasSpunWheel;

            // Peut continuer l'itération après qu'un défi a été choisi
            CanContinueIteration = !CanChooseChallenge && CurrentPlayer != null && !IsSpinning;

            (SpinWheelCommand as Command)?.ChangeCanExecute();
            (TruthCommand as Command)?.ChangeCanExecute();
            (DareCommand as Command)?.ChangeCanExecute();
            (ContinueIterationCommand as Command)?.ChangeCanExecute();
        }

        private void ExecuteSpinWheel()
        {
            if (Players.Count < 2)
                return;

            IsSpinning = true;
            CanChooseChallenge = false;
            StatusMessage = "La roue tourne...";

            // La logique d'animation sera dans la vue
        }

        public void OnSpinCompleted(Player selectedPlayer)
        {
            IsSpinning = false;
            CurrentPlayer = selectedPlayer;
            _playerService.CurrentPlayer = selectedPlayer;
            _hasSpunWheel = true; // Marquer que la roue a été tournée dans cette session

            UpdateStatusMessage();
            UpdateCommands();
        }

        private void ExecuteTruthChallenge()
        {
            if (CurrentPlayer == null)
                return;

            Challenge challenge = _challengeService.GetRandomTruthChallenge(SelectedDifficulty);
            CurrentChallenge = challenge;
            IsAlertVisible = true;

            // Désactiver la possibilité de choisir un autre défi sans tourner à nouveau
            _hasSpunWheel = false;
            UpdateCommands();
        }

        private void ExecuteDareChallenge()
        {
            if (CurrentPlayer == null)
                return;

            Challenge challenge = _challengeService.GetRandomDareChallenge(SelectedDifficulty);
            CurrentChallenge = challenge;
            IsAlertVisible = true;

            // Désactiver la possibilité de choisir un autre défi sans tourner à nouveau
            _hasSpunWheel = false;
            UpdateCommands();
        }

        private void ExecuteCloseAlert()
        {
            IsAlertVisible = false;
            CurrentChallenge = null;
            StatusMessage = "Défi terminé. Tournez la roue pour continuer.";
            UpdateCommands();
        }

        private async void ExecuteNavigateToPlayers()
        {
            // Navigation vers la page des joueurs avec un paramètre indiquant qu'on vient de la page principale
            await Shell.Current.GoToAsync($"players?fromMain=true");
        }

        private void ExecuteContinueIteration()
        {
            CurrentPlayer = null;
            StatusMessage = "Tournez la roue pour sélectionner un joueur";
            _hasSpunWheel = false; // Réinitialiser pour la prochaine itération
            UpdateCommands();
        }

        private void ExecuteChangeDifficulty(string difficulty)
        {
            if (Enum.TryParse<ChallengeDifficulty>(difficulty, true, out var result))
            {
                SelectedDifficulty = result;
            }
        }

        private string GetDifficultyDisplayText(ChallengeDifficulty difficulty)
        {
            return difficulty switch
            {
                ChallengeDifficulty.Easy => "Facile",
                ChallengeDifficulty.Medium => "Moyen",
                ChallengeDifficulty.Hard => "Difficile",
                _ => "Moyen"
            };
        }
    }
}