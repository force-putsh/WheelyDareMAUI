using WheelyDare.ViewModels;

namespace WheelyDare.Views
{
    [QueryProperty(nameof(IsFromMainPage), "fromMain")]
    public partial class PlayersPage : ContentPage
    {
        private readonly PlayersViewModel _viewModel;
        private bool _isFromMainPage;

        public bool IsFromMainPage
        {
            get => _isFromMainPage;
            set
            {
                _isFromMainPage = value;
                OnPropertyChanged();

                // Initialiser le ViewModel avec le bon contexte
                if (_viewModel != null)
                {
                    _viewModel.Initialize(_isFromMainPage);
                }
            }
        }

        public PlayersPage(PlayersViewModel viewModel)
        {
            InitializeComponent();
            _viewModel = viewModel;
            BindingContext = _viewModel;
        }

        protected override void OnNavigatedTo(NavigatedToEventArgs args)
        {
            base.OnNavigatedTo(args);

            // S'assurer que le ViewModel est initialisé avec le contexte correct
            _viewModel.Initialize(_isFromMainPage);
        }
    }
}
