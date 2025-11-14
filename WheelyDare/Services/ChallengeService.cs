using WheelyDare.Models;

namespace WheelyDare.Services
{
    public class ChallengeService : IChallengeService
    {
        private List<Challenge> _truthChallenges;
        private List<Challenge> _dareChallenges;
        private readonly Random _random = new();

        public ChallengeDifficulty CurrentDifficulty { get; set; } = ChallengeDifficulty.Medium;

        public ChallengeService()
        {
            _truthChallenges = [];
            _dareChallenges = [];

            // initialise supabase client
            Task.Run(async () =>
            {
                await SupabaseClientService.InitializeAsync();
                await LoadChallengesFromSupabaseAsync();
            });
        }

        private async Task LoadChallengesFromSupabaseAsync()
        {
            try
            {
                // Récupérer l'instance de Supabase
                var client = SupabaseClientService.Instance;

                // Récupérer tous les défis depuis la table truth_or_dare
                var response = await client.From<Challenge>().Get();
                var challenges = response.Models;

                // Vider les listes existantes
                _truthChallenges.Clear();
                _dareChallenges.Clear();

                foreach (var item in challenges)
                {

                    // Ajouter à la liste appropriée
                    if (item.Type == ChallengeType.Truth)
                        _truthChallenges.Add(item);
                    else
                        _dareChallenges.Add(item);
                }

                // Afficher un message de confirmation
                System.Diagnostics.Debug.WriteLine($"Défis chargés depuis Supabase: {_truthChallenges.Count} vérités, {_dareChallenges.Count} actions");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Erreur lors du chargement depuis Supabase: {ex.Message}");
                // En cas d'erreur, ne pas bloquer l'application
            }
        }

        // Méthode pour rafraîchir manuellement les défis
        public async Task RefreshChallengesAsync()
        {
            await LoadChallengesFromSupabaseAsync();
        }

        public List<Challenge> GetTruthChallenges()
        {
            return _truthChallenges;
        }

        public List<Challenge> GetDareChallenges()
        {
            return _dareChallenges;
        }

        public List<Challenge> GetTruthChallenges(ChallengeDifficulty difficulty)
        {
            return _truthChallenges.Where(c => c.Difficulty == difficulty).ToList();
        }

        public List<Challenge> GetDareChallenges(ChallengeDifficulty difficulty)
        {
            return _dareChallenges.Where(c => c.Difficulty == difficulty).ToList();
        }

        public Challenge GetRandomTruthChallenge()
        {
            // Utilise la difficulté actuelle
            return GetRandomTruthChallenge(CurrentDifficulty);
        }

        public Challenge GetRandomDareChallenge()
        {
            // Utilise la difficulté actuelle
            return GetRandomDareChallenge(CurrentDifficulty);
        }

        public Challenge GetRandomTruthChallenge(ChallengeDifficulty difficulty)
        {
            var filteredChallenges = _truthChallenges.Where(c => c.Difficulty == CurrentDifficulty).ToList();
            if (filteredChallenges.Count == 0)
            {
                // Si aucun défi ne correspond à la difficulté, on utilise tous les défis
                filteredChallenges = _truthChallenges;
            }

            if (filteredChallenges.Count == 0)
            {
                System.Diagnostics.Debug.WriteLine("Aucun défi de type vérité disponible.");
                return null;
            }

            return filteredChallenges[_random.Next(filteredChallenges.Count)];
        }

        public Challenge GetRandomDareChallenge(ChallengeDifficulty difficulty)
        {
            var filteredChallenges = _dareChallenges.Where(c => c.Difficulty == CurrentDifficulty).ToList();
            if (filteredChallenges.Count == 0)
            {
                // Si aucun défi ne correspond à la difficulté, on utilise tous les défis
                filteredChallenges = _dareChallenges;
            }

            if (filteredChallenges.Count == 0)
            {
                System.Diagnostics.Debug.WriteLine("Aucun défi de type action disponible.");
                return null;
            }

            return filteredChallenges[_random.Next(filteredChallenges.Count)];
        }

        // public async Task AddChallengeAsync(Challenge challenge)
        // {
        //     try
        //     {
        //         var client = SupabaseClientService.Instance;

        //         // Préparer les données pour l'insertion
        //         var data = new
        //         {
        //             type = challenge.Type == ChallengeType.Truth ? "truth" : "dare",
        //             content = challenge.Text,
        //             difficulty = challenge.Difficulty.ToString().ToLower()
        //         };

        //         // Insérer dans Supabase
        //         var response = await client.From("truth_or_dare").Insert(data);

        //         // Rafraîchir les défis après insertion
        //         await RefreshChallengesAsync();
        //     }
        //     catch (Exception ex)
        //     {
        //         System.Diagnostics.Debug.WriteLine($"Erreur lors de l'ajout d'un défi: {ex.Message}");
        //         // Ajouter localement quand même
        //         AddChallenge(challenge);
        //     }
        // }

        // public void AddChallenge(Challenge challenge)
        // {
        //     if (challenge.Type == ChallengeType.Truth)
        //         _truthChallenges.Add(challenge);
        //     else
        //         _dareChallenges.Add(challenge);
        // }

        // public async Task RemoveChallengeAsync(Challenge challenge)
        // {
        //     if (challenge.Id == Guid.Empty)
        //     {
        //         RemoveChallenge(challenge);
        //         return;
        //     }

        //     try
        //     {
        //         var client = SupabaseClientService.Instance;

        //         // Supprimer de Supabase
        //         await client.From("truth_or_dare").Filter("id", "eq", challenge.Id.ToString()).Delete();

        //         // Rafraîchir les défis après suppression
        //         await RefreshChallengesAsync();
        //     }
        //     catch (Exception ex)
        //     {
        //         System.Diagnostics.Debug.WriteLine($"Erreur lors de la suppression d'un défi: {ex.Message}");
        //         // Supprimer localement quand même
        //         RemoveChallenge(challenge);
        //     }
        // }

        // public void RemoveChallenge(Challenge challenge)
        // {
        //     if (challenge.Type == ChallengeType.Truth)
        //         _truthChallenges.Remove(challenge);
        //     else
        //         _dareChallenges.Remove(challenge);
        // }
    }
}