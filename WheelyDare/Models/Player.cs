namespace WheelyDare.Models
{
    public class Player
    {
        public string Name { get; set; }
        public bool IsActive { get; set; } = true;

        public Player(string name)
        {
            Name = name;
        }
    }
}
