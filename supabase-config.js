// 1. Apna Admin Gmail yahan likhein (sirf isi Gmail ko sabhi employees ka data dikhega)
// Note: Same email supabase-schema.sql file mein bhi dalna zaroori hai.
export const ADMIN_EMAIL = "kuberalpharesearchra@gmail.com";

// 2. Supabase Dashboard -> Project Settings -> API se yeh 2 values copy karke paste karein
export const SUPABASE_URL = "https://flgdqbfohveopcexmetq.supabase.co";
export const SUPABASE_ANON_KEY = "sb_publishable_zdiygqSlXVaL7RPOBNJwBg_ORi5vE0M";

export function isSupabaseConfigured() {
  const url = String(SUPABASE_URL || "").trim();
  const key = String(SUPABASE_ANON_KEY || "").trim();
  const admin = String(ADMIN_EMAIL || "").trim();
  return (
    url.startsWith("https://") &&
    !url.includes("YOUR_") &&
    key.length > 20 &&
    !key.startsWith("YOUR_") &&
    admin.includes("@") &&
    !admin.startsWith("YOUR_")
  );
}
