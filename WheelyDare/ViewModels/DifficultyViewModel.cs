using System.Windows.Input;
using System.Diagnostics;
using WheelyDare.Services;
using Microsoft.Maui.Controls;
using WheelyDare.Models;

namespace WheelyDare.ViewModels;

public class DifficultyViewModel : BaseViewModel
{
    private readonly IChallengeService _challengeService;

    public ICommand SetDifficultyAndNavigateCommand { get; }
    public ICommand NavigateBackCommand { get; }

    public DifficultyViewModel(IChallengeService challengeService)
    {
        _challengeService = challengeService;
        SetDifficultyAndNavigateCommand = new Command<string>(async (difficulty) => await SetDifficultyAndNavigate(difficulty));
        NavigateBackCommand = new Command(async () => await NavigateBack());
    }

    private async Task SetDifficultyAndNavigate(string difficulty)
    {
        Preferences.Default.Set("SelectedDifficulty", difficulty);
        if (Enum.TryParse<ChallengeDifficulty>(difficulty, true, out var difficultyEnum))
            {
                _challengeService.CurrentDifficulty = difficultyEnum;
                Debug.WriteLine($"Difficulté mise à jour dans le service: {difficultyEnum}");
            }
        await Shell.Current.GoToAsync("//main", true);
    }

    private async Task NavigateBack()
    {
        try
        {
            // Revenir à la page des joueurs
            await Shell.Current.GoToAsync("//players");
        }
        catch (Exception ex)
        {
            Debug.WriteLine($"Erreur lors du retour à la page des joueurs: {ex.Message}");
        }
    }
}