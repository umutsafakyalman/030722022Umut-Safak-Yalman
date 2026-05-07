-- =============================================================
-- Supabase Kurulum SQL'i
-- Supabase Dashboard -> SQL Editor icine yapistirip Run yapin.
-- =============================================================

-- 1) tblprofil tablosu (auth.users ile 1-1 baglanti)
CREATE TABLE IF NOT EXISTS public.tblprofil (
  id                        uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  ad                        text,
  kullaniciadi              text UNIQUE,
  eposta                    text,
  ozgecmis                  text DEFAULT 'Yazilim Gelistirici',
  resimurl                  text DEFAULT 'https://via.placeholder.com/150',
  gonderisayisi             integer DEFAULT 0,
  takpcisayisi              integer DEFAULT 0,
  takipedilenlersayisi      integer DEFAULT 0,
  created_at                timestamptz DEFAULT now()
);

-- 2) Row Level Security (RLS) ac
ALTER TABLE public.tblprofil ENABLE ROW LEVEL SECURITY;

-- 3) Politikalar: kullanici sadece kendi profilini gorur/yazar/gunceller

DROP POLICY IF EXISTS "Kullanici kendi profilini gorebilir"   ON public.tblprofil;
DROP POLICY IF EXISTS "Kullanici kendi profilini olusturabilir" ON public.tblprofil;
DROP POLICY IF EXISTS "Kullanici kendi profilini guncelleyebilir" ON public.tblprofil;

CREATE POLICY "Kullanici kendi profilini gorebilir"
  ON public.tblprofil
  FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Kullanici kendi profilini olusturabilir"
  ON public.tblprofil
  FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Kullanici kendi profilini guncelleyebilir"
  ON public.tblprofil
  FOR UPDATE
  USING (auth.uid() = id);

-- =============================================================
-- NOT: lib/main.dart icindeki supabaseUrl ve supabaseAnonKey
-- degerlerini Supabase Dashboard -> Project Settings -> API
-- bolumunden alip degistirmeyi unutmayin.
-- =============================================================
