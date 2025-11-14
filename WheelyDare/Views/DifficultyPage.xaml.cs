using WheelyDare.ViewModels;

namespace WheelyDare.Views;

public partial class DifficultyPage : ContentPage
{
    public DifficultyPage(DifficultyViewModel viewModel)
    {
        InitializeComponent();
        BindingContext = viewModel;
    }
}