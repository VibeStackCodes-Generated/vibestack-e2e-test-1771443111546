CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "recipes" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "title" TEXT NOT NULL,
  "slug" TEXT NOT NULL UNIQUE,
  "description" TEXT,
  "prep_time_minutes" INTEGER,
  "cook_time_minutes" INTEGER,
  "total_time_minutes" INTEGER,
  "servings" INTEGER,
  "difficulty" TEXT,
  "cuisine" TEXT,
  "image_url" TEXT,
  "source_url" TEXT,
  "published" BOOLEAN NOT NULL DEFAULT true,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipes_updated_at BEFORE UPDATE ON "recipes" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "tags" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "name" TEXT NOT NULL UNIQUE,
  "slug" TEXT NOT NULL UNIQUE,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_tags_updated_at BEFORE UPDATE ON "tags" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_ingredients" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "recipe_id" UUID NOT NULL REFERENCES "recipes"("id") ON DELETE CASCADE,
  "position" INTEGER NOT NULL DEFAULT 0,
  "quantity" TEXT,
  "unit" TEXT,
  "ingredient" TEXT NOT NULL,
  "note" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_ingredients_recipe_id ON "recipe_ingredients" ("recipe_id");

CREATE TRIGGER trg_recipe_ingredients_updated_at BEFORE UPDATE ON "recipe_ingredients" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_steps" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "recipe_id" UUID NOT NULL REFERENCES "recipes"("id") ON DELETE CASCADE,
  "position" INTEGER NOT NULL DEFAULT 0,
  "instruction" TEXT NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_steps_recipe_id ON "recipe_steps" ("recipe_id");

CREATE TRIGGER trg_recipe_steps_updated_at BEFORE UPDATE ON "recipe_steps" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_tags" (
  "id" UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  "recipe_id" UUID NOT NULL REFERENCES "recipes"("id") ON DELETE CASCADE,
  "tag_id" UUID NOT NULL REFERENCES "tags"("id") ON DELETE CASCADE,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_tags_recipe_id ON "recipe_tags" ("recipe_id");

CREATE INDEX idx_recipe_tags_tag_id ON "recipe_tags" ("tag_id");

CREATE TRIGGER trg_recipe_tags_updated_at BEFORE UPDATE ON "recipe_tags" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for recipes

CREATE OR REPLACE FUNCTION get_recipes_stats()
RETURNS TABLE(total_count bigint, avg_total_time_minutes numeric, sum_total_time_minutes numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(total_time_minutes)::numeric,
    sum(total_time_minutes)::numeric
  FROM public.recipes;
$$;