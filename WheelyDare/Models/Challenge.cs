using Supabase.Postgrest.Attributes;
using Supabase.Postgrest.Models;

namespace WheelyDare.Models
{
    public enum ChallengeType
    {
        Truth,
        Dare
    }

    public enum ChallengeDifficulty
    {
        Easy,
        Medium,
        Hard
    }

    [Table("truth_or_dare")]
    public class Challenge : BaseModel
    {
        [PrimaryKey("id")]
        public Guid Id { get; set; }
        [Column("type")]
        public string TypeString
        {
            get => TypeToString(Type);
            set => Type = StringToType(value);
        }
        public ChallengeType Type { get; set; }
        [Column("content")]
        public string Text { get; set; }
        [Column("difficulty")]
        public string DifficultyString
        {
            get => Difficulty.ToString().ToLower();
            set => Difficulty = StringToDifficulty(value);
        }
        public ChallengeDifficulty Difficulty { get; set; } = ChallengeDifficulty.Medium; // Par défaut Medium
        public DateTime CreatedAt { get; set; }

        // Méthodes pour convertir entre string et enum
        public static ChallengeType StringToType(string type)
        {
            return type.ToLower() == "truth" ? ChallengeType.Truth : ChallengeType.Dare;
        }

        public static ChallengeDifficulty StringToDifficulty(string difficulty)
        {
            return difficulty.ToLower() switch
            {
                "easy" => ChallengeDifficulty.Easy,
                "hard" => ChallengeDifficulty.Hard,
                _ => ChallengeDifficulty.Medium
            };
        }

        public static string TypeToString(ChallengeType type)
        {
            return type == ChallengeType.Truth ? "truth" : "dare";
        }
    }
}
