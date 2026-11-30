# Bhimoju Adithi: portfolio website and admin dashboard

The website reads all of its content from your Supabase project
(`nvbnfmceocwmmbtifvon`), and you change that content at `admin.html`.

## What's in the folder

| File | What it is |
|---|---|
| `index.html` | The public website. It loads its content from Supabase. If Supabase can't be reached, it shows the built-in copy of the original content instead. |
| `admin.html` | The admin dashboard, with an email and password login. |
| `config.js` | Your Supabase address and publishable key. This key is meant to be public. The database security rules decide who can change anything. |
| `img/` | The original photos and posters. |
| `supabase/schema.sql` | A record of the database setup that has already been applied to your project. |

## Already done in your Supabase project

- **Tables:**
  - `site_settings`: the hero, about, profile, social and casting text.
  - `projects`: Movies & web.
  - `credits`: Serials & ads.
  - `media`: Gallery & reels.
  - `skills`
  - `highlights`: the Instagram highlight circles.
  - `admins`
- **Content:** all of the site's current content has been copied into these tables.
- **Security rules:**
  - Anyone can read published content.
  - Only accounts listed in `admins` can add, change, hide or delete anything, or upload files.
- **Storage:** a `media` bucket holds photos and videos uploaded from the dashboard.
- **Checks:** Supabase's security and performance checks pass with no warnings.

## Your setup steps (about 5 minutes)

### 1. Create your admin login
1. Open the Supabase Dashboard and go to **Authentication → Users → Add user → Create new user**.
2. Enter the admin email and a strong password, and tick **Auto Confirm User**.
3. Open **SQL Editor**, paste the line below with your email in it, and click **Run**:

   ```sql
   insert into public.admins (user_id)
   select id from auth.users where email = 'YOUR-EMAIL@example.com';
   ```

To add another admin later, repeat these steps with their email.

### 2. Stop strangers from creating accounts
Go to **Authentication → Sign In / Providers** and turn off **Allow new users to sign up**.
Accounts that aren't on the admin list can't edit anything anyway, but this keeps the user list clean.

### 3. Put the site online
Upload the whole folder to any static host. The easiest options:
- **Netlify Drop** (app.netlify.com/drop): drag the folder onto the page.
- **Vercel**, **Cloudflare Pages** or **GitHub Pages**.

The site will then be at `https://your-site/`, and the admin dashboard at `https://your-site/admin.html`.

### 4. Make the "Forgot password?" emails work
In **Authentication → URL Configuration**:
- set **Site URL** to your site's address;
- add `https://your-site/admin.html` under **Redirect URLs**.

## Using the dashboard

- **Page content:** fill in the forms for the hero banner, about & profile, Instagram & YouTube, and casting & contact, then click **Save changes**.
  - In the about text and the casting headline, put stars around a word to colour it, like `*acting*`.
  - The casting phone and email appear on the site as soon as you fill them in.
- **Collections** (Movies & web, Serials & ads, Gallery & reels, Skills, Instagram highlights):
  - **Add** creates a new item and **Edit** changes one.
  - **↑ ↓** change the order.
  - **Hide / Show** removes an item from the site, or brings it back, without deleting it.
  - **🗑** deletes an item for good.
- **Gallery & reels:** for each photo or reel, choose where it appears: the curved gallery, the expressions strip (the first 4 are used) or the Instagram phone grid.
  - For a reel, upload an MP4 so it plays inside the gallery, and/or paste its Instagram link.
- **Uploads:** each file can be up to 50 MB. It's stored in Supabase and linked to the item automatically. Click **Save** afterwards.

Changes show on the live site as soon as you refresh it.
