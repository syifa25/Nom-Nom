-- Nom-Nom: dukungan resep komunitas di Supabase.
-- Jalankan sekali di Supabase SQL Editor sebelum memakai fitur Tambah Resep.
-- Tidak menghapus atau mengubah 20 resep admin yang sudah ada.

BEGIN;

ALTER TABLE public.recipes
  ADD COLUMN IF NOT EXISTS category text DEFAULT 'Lainnya',
  ADD COLUMN IF NOT EXISTS cooking_time_minutes integer,
  ADD COLUMN IF NOT EXISTS servings integer NOT NULL DEFAULT 1;

CREATE TABLE IF NOT EXISTS public.recipe_tools (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  name text NOT NULL,
  created_at timestamptz DEFAULT now(),
  CONSTRAINT recipe_tools_name_not_empty CHECK (length(trim(name)) > 0)
);

CREATE INDEX IF NOT EXISTS idx_recipe_tools_recipe_id
  ON public.recipe_tools(recipe_id);
CREATE INDEX IF NOT EXISTS idx_recipes_user_source_created
  ON public.recipes(user_id, source, created_at DESC);

ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_tools ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.recipes TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.recipe_ingredients TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.recipe_tools TO authenticated;

-- Semua pengguna login dapat melihat resep admin dan resep komunitas.
DROP POLICY IF EXISTS "Authenticated users can view all recipes" ON public.recipes;
CREATE POLICY "Authenticated users can view all recipes"
  ON public.recipes FOR SELECT TO authenticated
  USING (true);

-- Pengguna dapat membuat dan mengelola resep komunitas miliknya sendiri.
DROP POLICY IF EXISTS "Community users can insert own recipes" ON public.recipes;
CREATE POLICY "Community users can insert own recipes"
  ON public.recipes FOR INSERT TO authenticated
  WITH CHECK (source = 'community' AND user_id = auth.uid());

DROP POLICY IF EXISTS "Community users can update own recipes" ON public.recipes;
CREATE POLICY "Community users can update own recipes"
  ON public.recipes FOR UPDATE TO authenticated
  USING (source = 'community' AND user_id = auth.uid())
  WITH CHECK (source = 'community' AND user_id = auth.uid());

DROP POLICY IF EXISTS "Community users can delete own recipes" ON public.recipes;
CREATE POLICY "Community users can delete own recipes"
  ON public.recipes FOR DELETE TO authenticated
  USING (source = 'community' AND user_id = auth.uid());

-- Bahan resep: dapat dibaca pengguna login, tetapi hanya pemilik/admin yang dapat menambah/menghapus.
DROP POLICY IF EXISTS "Authenticated users can view recipe ingredients" ON public.recipe_ingredients;
CREATE POLICY "Authenticated users can view recipe ingredients"
  ON public.recipe_ingredients FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Owners and admins can insert recipe ingredients" ON public.recipe_ingredients;
CREATE POLICY "Owners and admins can insert recipe ingredients"
  ON public.recipe_ingredients FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.recipes r
      WHERE r.id = recipe_ingredients.recipe_id
        AND (
          (r.source = 'community' AND r.user_id = auth.uid())
          OR (r.source = 'admin' AND EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.role = 'admin'
          ))
        )
    )
  );

DROP POLICY IF EXISTS "Owners and admins can delete recipe ingredients" ON public.recipe_ingredients;
CREATE POLICY "Owners and admins can delete recipe ingredients"
  ON public.recipe_ingredients FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.recipes r
      WHERE r.id = recipe_ingredients.recipe_id
        AND (
          (r.source = 'community' AND r.user_id = auth.uid())
          OR (r.source = 'admin' AND EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.role = 'admin'
          ))
        )
    )
  );

-- Alat resep memakai aturan akses yang sama dengan bahan resep.
DROP POLICY IF EXISTS "Authenticated users can view recipe tools" ON public.recipe_tools;
CREATE POLICY "Authenticated users can view recipe tools"
  ON public.recipe_tools FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Owners and admins can insert recipe tools" ON public.recipe_tools;
CREATE POLICY "Owners and admins can insert recipe tools"
  ON public.recipe_tools FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.recipes r
      WHERE r.id = recipe_tools.recipe_id
        AND (
          (r.source = 'community' AND r.user_id = auth.uid())
          OR (r.source = 'admin' AND EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.role = 'admin'
          ))
        )
    )
  );

DROP POLICY IF EXISTS "Owners and admins can delete recipe tools" ON public.recipe_tools;
CREATE POLICY "Owners and admins can delete recipe tools"
  ON public.recipe_tools FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.recipes r
      WHERE r.id = recipe_tools.recipe_id
        AND (
          (r.source = 'community' AND r.user_id = auth.uid())
          OR (r.source = 'admin' AND EXISTS (
            SELECT 1 FROM public.profiles p
            WHERE p.id = auth.uid() AND p.role = 'admin'
          ))
        )
    )
  );

COMMIT;

-- Minta PostgREST memperbarui relasi tabel agar recipe_tools langsung terbaca.
NOTIFY pgrst, 'reload schema';
