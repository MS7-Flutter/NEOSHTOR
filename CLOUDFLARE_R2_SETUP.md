# Cloudflare R2 Image Hosting Setup

This app can keep using Supabase for database reads while serving images from Cloudflare R2.

The image resolver now works in this order:

1. If `image_path` or `thumbnail_path` already contains a full `https://...` URL, the app uses it directly.
2. If `.env` contains `IMAGE_CDN_BASE_URL`, the app resolves image paths against that base URL.
3. If neither is true, the app falls back to Supabase Storage.

## Recommended Setup

### 1. Create an R2 bucket

Create a bucket for curtain images, for example `curtain-images`.

### 2. Expose the bucket publicly

Recommended for real app traffic:
- connect the bucket to a custom domain you control, such as `https://img.yourdomain.com/`

Okay for testing only:
- enable the R2 Public Development URL (`r2.dev`)

### 3. Upload your images

Upload the same filenames you already use in the database:
- `neo_1.jpg`
- `classic_1.jpg`
- `hitech_1.jpg`

If you are using thumbnails, upload those too:
- `neo_1_thumb.jpg`
- `classic_1_thumb.jpg`

### 4. Point the app at R2

Edit [`.env`](/Users/macbook/StudioProjects/curtainapp/.env):

```env
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=your_key_here
IMAGE_CDN_BASE_URL=https://img.yourdomain.com/
```

Keep the trailing slash.

If your database row says:

```text
image_path: neo_1.jpg
thumbnail_path: neo_1_thumb.jpg
```

the app will request:

```text
https://img.yourdomain.com/neo_1.jpg
https://img.yourdomain.com/neo_1_thumb.jpg
```

### 5. Restart the app

Run a full restart after changing `.env`.

## Migration Strategy

### Fastest path

1. Upload the same filenames to R2
2. Set `IMAGE_CDN_BASE_URL`
3. Restart the app

No database changes are required if the filenames stay the same.

### Better path

1. Run [supabase_thumbnail_migration.sql](/Users/macbook/StudioProjects/curtainapp/supabase_thumbnail_migration.sql)
2. Upload smaller thumbnail files to R2
3. Fill `thumbnail_path` for each curtain

This reduces bandwidth on the catalog grid and picker.

## Notes

- Supabase still stores your catalog metadata.
- Only the image traffic moves away from Supabase.
- If `IMAGE_CDN_BASE_URL` is removed, the app automatically falls back to Supabase Storage again.
