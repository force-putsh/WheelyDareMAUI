using WheelyDare.Models;

namespace WheelyDare.Services
{
    public interface IChallengeService
    {
        Challenge GetRandomTruthChallenge();
        Challenge GetRandomDareChallenge();
        Challenge GetRandomTruthChallenge(ChallengeDifficulty difficulty);
        Challenge GetRandomDareChallenge(ChallengeDifficulty difficulty);
        List<Challenge> GetTruthChallenges();
        List<Challenge> GetDareChallenges();
        List<Challenge> GetTruthChallenges(ChallengeDifficulty difficulty);
        List<Challenge> GetDareChallenges(ChallengeDifficulty difficulty);
        // void AddChallenge(Challenge challenge);
        // void RemoveChallenge(Challenge challenge);
        // Task AddChallengeAsync(Challenge challenge);
        // Task RemoveChallengeAsync(Challenge challenge);
        Task RefreshChallengesAsync();
        ChallengeDifficulty CurrentDifficulty { get; set; }
    }
}