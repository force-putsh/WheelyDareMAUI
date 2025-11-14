namespace WheelyDare.Services
{
    internal class SupabaseClientService
    {
        public static Supabase.Client Instance { get; private set; }

        public static async Task InitializeAsync()
        {
            var supabaseUrl = "supabase_url";
            var supabaseKey = "supabase_key";

            var options = new Supabase.SupabaseOptions
            {
                AutoRefreshToken = true,
                AutoConnectRealtime = true,
            };

            Instance = new Supabase.Client(supabaseUrl, supabaseKey, options);
            await Instance.InitializeAsync();
        }
    }
}
