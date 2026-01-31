# Supabase Setup Guide - NEOSHTORI Curtain App

## Overview
This guide will help you set up Supabase as the backend for your curtain catalog. The app fetches curtain products from Supabase dynamically, allowing you to manage products without app updates.

---

## Step 1: Create Supabase Account

1. Go to **[supabase.com](https://supabase.com)**
2. Click **"Start your project"**
3. Sign up with GitHub or email
4. Create a **new project**:
   - Name: `curtain-app` (or your choice)
   - Database Password: Choose a strong password
   - Region: Select closest to your location
5. Wait 2-3 minutes for project to initialize

---

## Step 2: Set Up Database Schema

1. In Supabase dashboard, go to **SQL Editor** (left sidebar)
2. Click **"New query"**
3. Copy the entire contents of [`supabase_schema.sql`](file:///Users/macbook/StudioProjects/curtainapp/supabase_schema.sql)
4. Paste into the SQL editor
5. Click **"Run"** or press `Cmd+Enter`
6. ✅ You should see: "Success. No rows returned"

This creates the `curtain_styles` table with sample data.

---

## Step 3: Set Up Image Storage

1. Go to **Storage** (left sidebar)
2. Click **"Create a new bucket"**
3. Settings:
   - Name: `curtain-images`
   - ✅ **Public bucket** (check this!)
   - Click "Create bucket"

4. **Upload images:**
   - Click on `curtain-images` bucket
   - Click "Upload files"
   - Upload your curtain images with these exact names:
     - `neo_1.jpg`
     - `classic_1.jpg`
     - `hitech_1.jpg`
     - `baroque_1.jpg`
     - `cont_1.jpg`
     - `vict_1.jpg`
     - `artdeco_1.jpg`
     - `indust_1.jpg`

> **Note:** The sample data uses these filenames. You can change them later in the database.

---

## Step 4: Get API Credentials

1. Go to **Settings** → **API** (left sidebar)
2. Find these values:
   - **Project URL**: `https://xxxxxxxxxxxxx.supabase.co`
   - **anon public key**: Long string starting with `eyJ...`

3. Copy both values (you'll need them next)

---

## Step 5: Configure Flutter App

1. Open [`.env`](file:///Users/macbook/StudioProjects/curtainapp/.env) file in your project
2. Replace with your actual credentials:

```env
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

3. Save the file

> **Security Note:** `.env` is in `.gitignore` so your credentials won't be committed to Git.

---

## Step 6: Run the App

```bash
# Install dependencies (if needed)
flutter pub get

# Run the app
flutter run
```

The app should:
1. Initialize Supabase ✅
2. Fetch curtain catalog from database ✅
3. Load images from Storage ✅
4. Display all 8 sample curtains ✅

---

## Managing Your Catalog

### Add a New Curtain

**1. Upload Image**
- Storage → `curtain-images` → Upload file
- Example: `modern_minimal.jpg`

**2. Add Database Entry**
- Go to **Table Editor** → `curtain_styles`
- Click **Insert** → **Insert row**
- Fill in:
  ```
  id: modern_1
  name: Modern Minimal
  description: Clean lines with contemporary style
  image_path: modern_minimal.jpg
  price_usd: 28.00
  category: Modern
  sort_order: 9
  ```
- Click **Save**

**3. Done!** 
- App shows new curtain immediately
- No app update needed

---

### Update Prices

1. Table Editor → `curtain_styles`
2. Find the curtain row
3. Click on `price_usd` cell
4. Change value (e.g., `25.00` → `30.00`)
5. Click ✅ or press Enter
6. Changes appear in app instantly

---

### Change Images

1. Upload new image to Storage → `curtain-images`
2. In Table Editor, update `image_path` to new filename
3. Old image can be deleted from Storage

---

### Hide a Curtain

**Option 1:** Delete the row (permanent)
**Option 2:** Keep row and change `sort_order` to 9999 (hides at bottom)

---

## Database Structure

```sql
curtain_styles
├── id               (TEXT)      - Unique identifier
├── name             (TEXT)      - Display name
├── description      (TEXT)      - Product description
├── image_path       (TEXT)      - Filename in Storage
├── price_usd        (DECIMAL)   - Price in USD
├── category         (TEXT)      - Style category
├── sort_order       (INTEGER)   - Display order
├── created_at       (TIMESTAMP) - Auto-generated
└── updated_at       (TIMESTAMP) - Auto-generated
```

---

## Troubleshooting

### App shows empty catalog
- ✅ Check Supabase URL and Anon Key in `.env`
- ✅ Verify SQL schema ran successfully
- ✅ Check database has rows: Table Editor → `curtain_styles`

### Images not loading
- ✅ Verify bucket name is `curtain-images` (exact spelling)
- ✅ Bucket must be **Public**
- ✅ Check `image_path` in database matches uploaded filename

### Build errors
- Run: `flutter clean && flutter pub get`
- Restart your IDE
- Check `.env` file exists and has correct format

---

## Price Conversion

The app stores **USD only** in database. UZS conversion happens in the app:

```dart
// In app settings, you can change:
- Exchange rate (default: 12500)
- Display currency (USD or UZS)
```

To change default exchange rate:
- Go to Profile → Settings (gear icon)
- Update exchange rate value

---

## Next Steps

You now have:
- ✅ Dynamic curtain catalog
- ✅ Image storage
- ✅ Price management
- ✅ No-code product updates

**Enjoy managing your catalog!** 🎉
