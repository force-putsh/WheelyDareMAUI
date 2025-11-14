using Microsoft.Extensions.Logging;
using SkiaSharp.Views.Maui.Controls.Hosting;
using WheelyDare.Services;
using WheelyDare.ViewModels;
using WheelyDare.Views;
using Microsoft.Maui.Hosting;
using SkiaSharp.Views.Maui.Controls;
using Microsoft.Maui.Controls.Hosting;
using SkiaSharp.Views.Maui.Handlers;

namespace WheelyDare;

public static class MauiProgram
{
    public static MauiApp CreateMauiApp()
    {
        var builder = MauiApp.CreateBuilder();
        builder
            .UseMauiApp<App>()
            .UseSkiaSharp() // Ajout de l'initialisation de SkiaSharp
            .ConfigureFonts(fonts =>
            {
                fonts.AddFont("OpenSans-Regular.ttf", "OpenSansRegular");
                fonts.AddFont("OpenSans-Semibold.ttf", "OpenSansSemibold");
            })
            .ConfigureMauiHandlers(handlers =>
            {
                // Enregistrement manuel du gestionnaire pour SKCanvasView
                handlers.AddHandler(typeof(SKCanvasView), typeof(SKCanvasViewHandler));
            });

        // Enregistrement des services
        builder.Services.AddSingleton<IPlayerService, PlayerService>();
        builder.Services.AddSingleton<IChallengeService, ChallengeService>();

        // Enregistrement des ViewModels
        builder.Services.AddTransient<MainViewModel>();
        builder.Services.AddTransient<PlayersViewModel>();
        builder.Services.AddTransient<DifficultyViewModel>();

        // Enregistrement des Pages
        builder.Services.AddTransient<MainPage>();
        builder.Services.AddTransient<PlayersPage>();
        builder.Services.AddTransient<DifficultyPage>();
        builder.Services.AddTransient<SplashPage>();

        //SupabaseClientService.InitializeAsync().Wait(); // Initialisation de SupabaseClientService

#if DEBUG
        builder.Logging.AddDebug();
#endif

        return builder.Build();
    }
}
