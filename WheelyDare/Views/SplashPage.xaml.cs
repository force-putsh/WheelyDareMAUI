using System.Diagnostics;

namespace WheelyDare.Views;

public partial class SplashPage : ContentPage
{
    public SplashPage()
    {
        InitializeComponent();
    }

    protected override async void OnNavigatedTo(NavigatedToEventArgs args)
    {
        base.OnNavigatedTo(args);

        // Simulation d'un délai pour le chargement des données
        await Task.Delay(2000);

        try
        {
            // Navigation vers la page d'ajout de joueurs comme landing page
            // avec le paramètre indiquant qu'on NE vient PAS de la page principale
            await Shell.Current.GoToAsync($"///players?fromMain=false");
        }
        catch (Exception ex)
        {
            Debug.WriteLine($"Erreur de navigation: {ex.Message}");
        }
    }
}