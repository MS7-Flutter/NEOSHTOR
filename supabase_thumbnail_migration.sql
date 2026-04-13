-- Adds optional thumbnail support for the catalog grid.
-- Existing rows keep working because the app falls back to image_path
-- whenever thumbnail_path is null or empty.

ALTER TABLE curtain_styles
ADD COLUMN IF NOT EXISTS thumbnail_path TEXT;

COMMENT ON COLUMN curtain_styles.thumbnail_path IS
'Optional smaller image stored in Supabase Storage for catalog grids and pickers.';
