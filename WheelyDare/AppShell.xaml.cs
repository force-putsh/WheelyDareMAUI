using WheelyDare.Views;

namespace WheelyDare;

public partial class AppShell : Shell
{
	public AppShell()
	{
		InitializeComponent();

		// Enregistrement des routes
		Routing.RegisterRoute("splash", typeof(SplashPage));
		Routing.RegisterRoute("players", typeof(PlayersPage));
		Routing.RegisterRoute("difficulty", typeof(DifficultyPage));
		Routing.RegisterRoute("main", typeof(MainPage));
	}
}
