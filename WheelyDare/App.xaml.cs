using Microsoft.Maui.ApplicationModel;

namespace WheelyDare;

public partial class App : Application
{
	public App()
	{
		InitializeComponent();
		MainPage = new AppShell();
	}

	protected override void OnStart()
	{
		base.OnStart();

		// Définir la route initiale vers le splash screen
		// Cette navigation doit être effectuée après l'initialisation complète de Shell
		MainThread.BeginInvokeOnMainThread(async () =>
		{
			await Shell.Current.GoToAsync("///splash");
		});
	}
}