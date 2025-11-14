using SkiaSharp;
using SkiaSharp.Views.Maui;
using SkiaSharp.Views.Maui.Controls;
using WheelyDare.Models;
using System.Windows.Input;
using System.Text;

namespace WheelyDare.Controls
{
    public class CustomChallengeAlert : ContentView
    {
        private SKCanvasView _canvasView;
        private Challenge _challenge;
        private bool _isVisible = false;
        private Button _closeButton;
        private string _title = string.Empty;
        private float _animationProgress = 0;
        private IDispatcherTimer _animationTimer;
        private const float AnimationDuration = 500; // durée en millisecondes
        private const float AnimationFPS = 60;
        private bool _isAnimatingIn = false;
        private bool _isAnimatingOut = false;

        public static readonly BindableProperty ChallengeProperty =
            BindableProperty.Create(nameof(Challenge), typeof(Challenge), typeof(CustomChallengeAlert), null,
                propertyChanged: OnChallengeChanged);

        public static readonly BindableProperty CloseCommandProperty =
            BindableProperty.Create(nameof(CloseCommand), typeof(ICommand), typeof(CustomChallengeAlert));

        public ICommand CloseCommand
        {
            get => (ICommand)GetValue(CloseCommandProperty);
            set => SetValue(CloseCommandProperty, value);
        }

        public Challenge Challenge
        {
            get => (Challenge)GetValue(ChallengeProperty);
            set => SetValue(ChallengeProperty, value);
        }

        public CustomChallengeAlert()
        {
            // Initialiser le Canvas SkiaSharp
            _canvasView = new SKCanvasView();
            _canvasView.PaintSurface += OnPaintSurface;
            _canvasView.IgnorePixelScaling = true;

            // Créer le bouton de fermeture
            _closeButton = new Button
            {
                Text = "OK",
                BackgroundColor = Color.FromArgb("#9f1f35"),
                TextColor = Color.FromArgb("#F3EDF7"),
                FontAttributes = FontAttributes.Bold,
                CornerRadius = 20,
                Margin = new Thickness(0, 10, 0, 0),
                Opacity = 0, // Initialement caché
                IsVisible = false // Initialement caché
            };

            _closeButton.Clicked += OnCloseButtonClicked;

            // Configurer le timer d'animation
            _animationTimer = Dispatcher.CreateTimer();
            _animationTimer.Interval = TimeSpan.FromMilliseconds(1000 / AnimationFPS);
            _animationTimer.Tick += OnAnimationTimerTick;

            // Disposition du contenu avec Grid pour permettre un overlay complet
            var grid = new Grid
            {
                HorizontalOptions = LayoutOptions.Fill,
                VerticalOptions = LayoutOptions.Fill
            };

            grid.Add(_canvasView);
            grid.Add(new VerticalStackLayout
            {
                HorizontalOptions = LayoutOptions.Center,
                VerticalOptions = LayoutOptions.End,
                Margin = new Thickness(0, 0, 0, 130), // Marge en bas pour le bouton
                Children = { _closeButton }
            });

            Content = grid;

            // Par défaut, l'alerte est invisible
            IsVisible = false;
        }

        private static void OnChallengeChanged(BindableObject bindable, object oldValue, object newValue)
        {
            if (bindable is CustomChallengeAlert alert && newValue is Challenge challenge)
            {
                alert._challenge = challenge;
                alert._title = challenge.Type == ChallengeType.Truth ? "Vérité" : "Action";
                alert._canvasView.InvalidateSurface();
            }
        }

        private void OnPaintSurface(object sender, SKPaintSurfaceEventArgs e)
        {
            SKCanvas canvas = e.Surface.Canvas;
            canvas.Clear();

            if (!_isVisible || _challenge == null || _animationProgress <= 0)
                return;

            int width = e.Info.Width;
            int height = e.Info.Height;

            // Calculer les dimensions et l'échelle en fonction de l'animation
            float scale = _animationProgress;
            float alertWidth = width * 0.85f * scale; // 85% de la largeur de l'écran
            float alertHeight = height * 0.5f * scale; // 50% de la hauteur de l'écran
            float xOffset = (width - alertWidth) / 2;
            float yOffset = (height - alertHeight) / 2;

            // Déterminer la couleur de fond en fonction du type de défi
            SKColor backgroundColor = _challenge.Type == ChallengeType.Truth ?
                new SKColor(106, 63, 164, (byte)(255 * _animationProgress)) : // TruthColor avec opacité
                new SKColor(200, 66, 164, (byte)(255 * _animationProgress));  // DareColor avec opacité

            // Couleur des bordures (plus claire)
            SKColor strokeColor = _challenge.Type == ChallengeType.Truth ?
                new SKColor(139, 94, 196, (byte)(255 * _animationProgress)) : // TruthColorLight avec opacité
                new SKColor(218, 104, 188, (byte)(255 * _animationProgress)); // DareColorLight avec opacité

            // Overlay semi-transparent pour le fond
            using (var overlayPaint = new SKPaint
            {
                Color = new SKColor(27, 14, 42, (byte)(150 * _animationProgress)), // BackgroundOverlay color
                Style = SKPaintStyle.Fill
            })
            {
                canvas.DrawRect(0, 0, width, height, overlayPaint);
            }

            // Rectangle principal de l'alerte avec coins arrondis
            using (var backgroundPath = new SKPath())
            {
                float cornerRadius = 20.0f;
                backgroundPath.AddRoundRect(new SKRect(xOffset, yOffset, xOffset + alertWidth, yOffset + alertHeight), cornerRadius, cornerRadius);

                // Fond de l'alerte
                using (var backgroundPaint = new SKPaint
                {
                    Color = backgroundColor,
                    Style = SKPaintStyle.Fill,
                    IsAntialias = true
                })
                {
                    canvas.DrawPath(backgroundPath, backgroundPaint);
                }

                // Bordure de l'alerte
                using (var strokePaint = new SKPaint
                {
                    Color = strokeColor,
                    Style = SKPaintStyle.Stroke,
                    StrokeWidth = 3 * scale,
                    IsAntialias = true
                })
                {
                    canvas.DrawPath(backgroundPath, strokePaint);
                }
            }            // Dessiner le titre
            using (var titlePaint = new SKPaint
            {
                Color = SKColors.White,
                IsAntialias = true
            })
            using (var titleFont = new SKFont
            {
                Size = 32 * scale,
                Embolden = true
            })
            {
                float textYPosition = yOffset + 50 * scale;
                float xCenter = width / 2;
                canvas.DrawText(_title, xCenter, textYPosition, SKTextAlign.Center, titleFont, titlePaint);

                // Ligne de séparation sous le titre
                using (var linePaint = new SKPaint
                {
                    Color = SKColors.White,
                    StrokeWidth = 2 * scale,
                    IsAntialias = true
                })
                {
                    float lineYPosition = textYPosition + 10 * scale;
                    float lineWidth = alertWidth * 0.8f;
                    canvas.DrawLine(width / 2 - lineWidth / 2, lineYPosition, width / 2 + lineWidth / 2, lineYPosition, linePaint);
                }
            }

            // Dessiner le texte du défi avec enveloppement
            if (_challenge != null && !string.IsNullOrEmpty(_challenge.Text))
            {
                using (var textPaint = new SKPaint
                {
                    Color = SKColors.White,
                    IsAntialias = true
                })
                using (var font = new SKFont
                {
                    Size = 24 * scale
                })
                {
                    float maxWidth = alertWidth * 0.8f;
                    float textXPosition = xOffset + alertWidth * 0.1f;
                    float textYPosition = yOffset + 100 * scale;

                    // On divise le texte pour l'affichage multiligne
                    WrapTextAndDraw(canvas, _challenge.Text, textPaint, font, maxWidth, textXPosition, textYPosition);
                }
            }

            // Mettre à jour l'état du bouton de fermeture en fonction de l'animation
            Device.BeginInvokeOnMainThread(() =>
            {
                _closeButton.Opacity = _animationProgress;
                _closeButton.IsVisible = _animationProgress > 0.1;
            });
        }
        private void WrapTextAndDraw(SKCanvas canvas, string text, SKPaint paint, SKFont font, float maxWidth, float x, float y)
        {
            string[] words = text.Split(' ');
            float lineHeight = font.Size * 1.2f;

            StringBuilder currentLine = new StringBuilder();
            float currentY = y;

            foreach (string word in words)
            {
                string testLine = currentLine.Length == 0 ? word : currentLine.ToString() + " " + word; float testWidth = font.MeasureText(testLine);

                if (testWidth > maxWidth)
                {                    // Dessiner la ligne actuelle et commencer une nouvelle                    if (currentLine.Length > 0)
                    {
                        canvas.DrawText(currentLine.ToString(), x, currentY, SKTextAlign.Left, font, paint);
                        currentY += lineHeight;
                        currentLine.Clear();
                    }

                    // Si un seul mot est trop long, on le divise
                    if (font.MeasureText(word) > maxWidth)
                    {
                        // Diviser le mot caractère par caractère
                        string partialWord = "";
                        foreach (char c in word)
                        {
                            string testChar = partialWord + c; if (font.MeasureText(testChar) > maxWidth)
                            {
                                canvas.DrawText(partialWord, x, currentY, SKTextAlign.Left, font, paint);
                                currentY += lineHeight;
                                partialWord = c.ToString();
                            }
                            else
                            {
                                partialWord += c;
                            }
                        }

                        // Ajouter la dernière partie du mot
                        if (!string.IsNullOrEmpty(partialWord))
                        {
                            currentLine.Append(partialWord);
                        }
                    }
                    else
                    {
                        currentLine.Append(word);
                    }
                }
                else
                {
                    // Ajouter le mot à la ligne actuelle
                    if (currentLine.Length > 0)
                    {
                        currentLine.Append(" ");
                    }
                    currentLine.Append(word);
                }
            }            // Dessiner la dernière ligne
            if (currentLine.Length > 0)
            {
                canvas.DrawText(currentLine.ToString(), x, currentY, SKTextAlign.Left, font, paint);
            }
        }

        private void OnCloseButtonClicked(object sender, EventArgs e)
        {
            CloseCommand?.Execute(null);
            HideAlert();
        }

        private void OnAnimationTimerTick(object sender, EventArgs e)
        {
            if (_isAnimatingIn)
            {
                _animationProgress += 1.0f / (AnimationDuration / (1000 / AnimationFPS));
                if (_animationProgress >= 1.0)
                {
                    _animationProgress = 1.0f;
                    _isAnimatingIn = false;
                    _animationTimer.Stop();
                }
            }
            else if (_isAnimatingOut)
            {
                _animationProgress -= 1.0f / (AnimationDuration / (1000 / AnimationFPS));
                if (_animationProgress <= 0)
                {
                    _animationProgress = 0;
                    _isAnimatingOut = false;
                    _animationTimer.Stop();
                    _isVisible = false;
                    IsVisible = false;
                }
            }

            _canvasView.InvalidateSurface();
        }

        public void ShowAlert(Challenge challenge)
        {
            if (challenge == null)
                return;

            Challenge = challenge;
            _isVisible = true;
            IsVisible = true;
            _animationProgress = 0;
            _isAnimatingIn = true;
            _isAnimatingOut = false;
            _animationTimer.Start();
        }

        public void HideAlert()
        {
            _isAnimatingOut = true;
            _isAnimatingIn = false;
            _animationTimer.Start();
        }
    }
}
