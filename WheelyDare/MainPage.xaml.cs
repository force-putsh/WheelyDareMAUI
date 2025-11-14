using SkiaSharp;
using SkiaSharp.Views.Maui;
using WheelyDare.Models;
using WheelyDare.ViewModels;

namespace WheelyDare
{
    public partial class MainPage : ContentPage
    {
        private MainViewModel _viewModel;
        private readonly Random _random = new();
        private float _currentAngle = 0;
        private float _targetAngle = 0;
        private bool _isAnimating = false;
        private IDispatcherTimer _timer;

        public MainPage(MainViewModel viewModel)
        {
            InitializeComponent();
            _viewModel = viewModel;
            BindingContext = _viewModel;

            _timer = Dispatcher.CreateTimer();
            _timer.Interval = TimeSpan.FromMilliseconds(16); // ~60fps
            _timer.Tick += OnTimerTick;

            // S'abonner aux changements du ViewModel
            _viewModel.PropertyChanged += ViewModel_PropertyChanged;
        }

        protected override void OnAppearing()
        {
            base.OnAppearing();
            _viewModel.Initialize();
        }

        private void ViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e)
        {
            if (e.PropertyName == nameof(_viewModel.IsSpinning) && _viewModel.IsSpinning)
            {
                StartSpinningAnimation();
            }
            else if (e.PropertyName == nameof(_viewModel.IsAlertVisible))
            {
                if (_viewModel.IsAlertVisible && _viewModel.CurrentChallenge != null)
                {
                    ChallengeAlert.ShowAlert(_viewModel.CurrentChallenge);
                }
                else
                {
                    ChallengeAlert.HideAlert();
                }
            }
        }

        private void StartSpinningAnimation()
        {
            if (_isAnimating)
                return;

            _isAnimating = true;

            // Calculer un angle aléatoire entre 1440° et 2160° (4-6 tours complets) + offset aléatoire
            // Ces valeurs donnent une bonne animation de ralentissement
            _targetAngle = _currentAngle + 1440 + _random.Next(720);

            _timer.Start();
        }

        private void OnTimerTick(object sender, EventArgs e)
        {
            if (!_isAnimating)
                return;

            // Calculer un effet d'animation avec ralentissement
            float difference = _targetAngle - _currentAngle;

            if (difference < 0.5f)
            {
                // Animation terminée
                _timer.Stop();
                _isAnimating = false;
                _currentAngle = _targetAngle % 360;

                // Déterminer le joueur sélectionné
                Player selectedPlayer = DetermineSelectedPlayer();
                _viewModel.OnSpinCompleted(selectedPlayer);
            }
            else
            {
                // Mettre à jour l'angle avec un ralentissement progressif
                float step = Math.Max(0.5f, difference * 0.05f);
                _currentAngle += step;
                canvasView.InvalidateSurface();
            }
        }

        private Player DetermineSelectedPlayer()
        {
            if (_viewModel.Players.Count == 0)
                return null;

            // Déterminer le joueur sélectionné en fonction de l'angle actuel
            float normalizedAngle = 360 - (_currentAngle % 360); // Inverser car la roue tourne dans le sens horaire
            float segmentSize = 360f / _viewModel.Players.Count;
            int selectedIndex = (int)(normalizedAngle / segmentSize) % _viewModel.Players.Count;

            return _viewModel.Players[selectedIndex];
        }

        private void OnCanvasViewPaintSurface(object sender, SKPaintSurfaceEventArgs e)
        {
            var surface = e.Surface;
            var canvas = surface.Canvas;
            var width = e.Info.Width;
            var height = e.Info.Height;

            // Effacer le canvas
            canvas.Clear(SKColors.Transparent);

            // Vérifier s'il y a des joueurs à dessiner
            if (_viewModel.Players.Count == 0)
                return;

            float centerX = width / 2;
            float centerY = height / 2;
            float radius = Math.Min(width, height) / 2 - 10; // -10 pour la marge

            // Dessiner les segments pour chaque joueur
            int playerCount = _viewModel.Players.Count;
            float segmentAngle = 360f / playerCount;

            // Dessiner un cercle blanc comme fond de base
            using (var backgroundPaint = new SKPaint { Color = SKColors.White, IsAntialias = true })
            {
                canvas.DrawCircle(centerX, centerY, radius, backgroundPaint);
            }

            // Placer le canvas au centre pour faciliter les rotations
            canvas.Save();
            canvas.Translate(centerX, centerY);
            canvas.RotateDegrees(_currentAngle);

            // Commencer à l'angle 0
            float currentStartAngle = 0;

            // Créer un pinceau pour le texte
            using (var textPaint = new SKPaint
            {
                Color = SKColors.White,
                TextSize = 32,
                IsAntialias = true,
                TextAlign = SKTextAlign.Center,
                FakeBoldText = true
            })
            {
                // Créer un pinceau pour le fond du texte
                using (var textBgPaint = new SKPaint
                {
                    //Color = new SKColor(0, 0, 0, 180), // Fond noir semi-transparent
                    IsAntialias = true
                })
                {
                    // Dessiner chaque segment de joueur
                    for (int i = 0; i < playerCount; i++)
                    {
                        // Calculer l'angle de fin pour ce segment
                        float currentEndAngle = currentStartAngle + segmentAngle;
                        SKColor segmentColor = (i % 4) switch
                        {
                            0 => new SKColor(65,105,225),  // #4169E1 (Primary)
                            1 => new SKColor(93,133,232), // #5D85E8 (Light Blue)
                            2 => new SKColor(34,139,34),  // #228B22 (Green)
                            3 => new SKColor(255,165,0),  // #FFA500 (Orange)
                            _ => SKColors.White
                        };

                        // Dessiner le segment en partant du centre
                        using (var segmentPaint = new SKPaint { Color = segmentColor, IsAntialias = true })
                        {
                            using (var path = new SKPath())
                            {
                                path.MoveTo(0, 0); // Commencer au centre

                                // Calculer les points de l'arc
                                float x1 = radius * (float)Math.Cos(DegToRad(currentStartAngle));
                                float y1 = radius * (float)Math.Sin(DegToRad(currentStartAngle));
                                float x2 = radius * (float)Math.Cos(DegToRad(currentEndAngle));
                                float y2 = radius * (float)Math.Sin(DegToRad(currentEndAngle));

                                // Ajouter les points au chemin
                                path.LineTo(x1, y1);
                                path.ArcTo(radius, radius, 0, SKPathArcSize.Small, SKPathDirection.Clockwise, x2, y2);
                                path.Close();

                                canvas.DrawPath(path, segmentPaint);
                            }
                        }

                        // Sauvegarder le canvas pour positionner le nom
                        canvas.Save();

                        // Calculer l'angle central du segment pour le texte
                        float textAngle = currentStartAngle + (segmentAngle / 2);

                        // Rotation pour aligner avec le segment
                        canvas.RotateDegrees(textAngle);

                        // Obtenir le nom du joueur actuel
                        string playerName = _viewModel.Players[i].Name;

                        // Mesurer le texte pour bien dimensionner le fond
                        SKRect textBounds = new SKRect();
                        textPaint.MeasureText(playerName, ref textBounds);

                        // Distance du texte du centre (environ 60% du rayon)
                        float textDistance = radius * 0.6f;

                        // Rotation pour que le texte soit lisible de l'extérieur
                        if (textAngle > 90 && textAngle < 270)
                        {
                            // Si le texte est dans la moitié inférieure, le retourner
                            canvas.RotateDegrees(180);
                            textDistance = -textDistance;
                        }

                        // Dessiner un fond pour le texte
                        float padding = 6;
                        float rectWidth = textBounds.Width + (padding * 2);
                        float rectHeight = textBounds.Height + (padding * 2);

                        canvas.DrawRoundRect(
                            new SKRect(
                                textDistance - (rectWidth / 2),
                                -(rectHeight / 2),
                                textDistance + (rectWidth / 2),
                                rectHeight / 2
                            ),
                            6, 6, textBgPaint);

                        // Dessiner le nom du joueur
                        canvas.DrawText(playerName, textDistance, textBounds.Height / 2, textPaint);

                        // Restaurer pour le prochain segment
                        canvas.Restore();

                        // Avancer à l'angle de début du prochain segment
                        currentStartAngle = currentEndAngle;
                    }
                }
            }

            // Restaurer le canvas à sa position initiale
            canvas.Restore();

            // Dessiner le contour extérieur de la roue
            using (var borderPaint = new SKPaint
            {
                Color = new SKColor(42, 67, 149), // #2A4395 (Plus foncé)
                IsAntialias = true,
                Style = SKPaintStyle.Stroke,
                StrokeWidth = 3
            })
            {
                canvas.DrawCircle(centerX, centerY, radius, borderPaint);
            }

            // Dessiner le point central
            using (var centerPaint = new SKPaint
            {
                Color = new SKColor(233, 30, 99), // #E91E63 (DareColor)
                IsAntialias = true
            })
            {
                canvas.DrawCircle(centerX, centerY, 10, centerPaint);
            }
        }

        private static float DegToRad(float degrees)
        {
            return (float)(degrees * Math.PI / 180);
        }
    }
}

