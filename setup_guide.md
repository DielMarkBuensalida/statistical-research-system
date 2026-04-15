# 🚀 Setup Guide - Research Platform

Follow this step-by-step guide to get your Research Platform up and running with Supabase.

---

## ✅ Prerequisites Checklist

- [ ] Supabase account (sign up at https://supabase.com)
- [ ] Project files downloaded/cloned
- [ ] Text editor (VS Code recommended)
- [ ] Local web server (Python, Node.js, or PHP)
- [ ] ngrok account (optional, for HTTP tunneling)

---

## 📋 Setup Steps

### STEP 1️⃣: Create Supabase Project

1. Go to [app.supabase.com](https://app.supabase.com)
2. Click **"New Project"** (or sign in first)
3. Choose your organization or create new one
4. **Project Name:** `research_platform` (or your choice)
5. **Database Password:** Create a strong password
6. **Region:** Choose closest to your location
7. Click **"Create new project"** and wait 2-3 minutes

### STEP 2️⃣: Set Up Database

1. **Go to SQL Editor** in Supabase dashboard
2. **Create new query**
3. Open `research_database.sql` file from project
4. **Copy all SQL** and paste into SQL Editor
5. Click **"Run"** (or Cmd+Enter)
6. Wait for success message ✅

**What this does:**
- Creates 4 tables: departments, profiles, uploads, audit_logs
- Enables Row-Level Security (RLS)
- Sets up security policies
- Creates indexes for performance
- Adds sample departments

### STEP 3️⃣: Get Your API Keys

1. Go to **Settings → API** in Supabase
2. Look for these sections:

**Project Settings:**
- Copy **Project URL** (looks like `https://xxx.supabase.co`)
- Copy **Anon Key** (looks like `eyJhbGc...`)

3. **Paste into `js/supabase-config.js`:**

```javascript
const supabaseUrl = 'https://xxx.supabase.co';  // Your URL
const supabaseKey = 'eyJhbGc...';               // Your Anon Key

// ⚠️ IMPORTANT: Never paste Service Role Key here!
// Service Role Key = NEVER in frontend code
```

4. **Save the file**

### STEP 4️⃣: Set Up Storage Bucket

1. Go to **Storage → Buckets** in Supabase
2. Click **"New bucket"**
3. **Bucket name:** `uploads`
4. **Privacy:** Select **"Private"** (important for security!)
5. Click **"Create bucket"**

Now add upload policy:
1. Click on `uploads` bucket
2. Go to **Policies**
3. Click **"New policy"** under INSERT
4. Select **"Allow authenticated users..."**
5. Click **"Review"** then **"Save policy"**

### STEP 5️⃣: Enable Authentication

1. Go to **Authentication → Providers** in Supabase
2. Check that **Email** is enabled ✅
3. Go to **Authentication → Settings**
4. Verify **Email confirmations** setting (can be disabled for testing)

### STEP 6️⃣: Create Test User (Optional)

1. Go to **Authentication → Users** in Supabase
2. Click **"Invite user"**
3. Enter email: `test@example.com`
4. Set password: `TestPassword123!`
5. Copy sign-up link or just note the credentials

### STEP 7️⃣: Run Locally

Choose ONE option below:

**Option A: Python (Built-in)**
```bash
# Windows PowerShell
cd 'C:\Users\admin\Desktop\research_platform'
python -m http.server 8080
```
Visit: `http://localhost:8080`

**Option B: Node.js**
```bash
npm install -g http-server
cd C:\Users\admin\Desktop\research_platform
http-server . -p 8080
```
Visit: `http://localhost:8080`

**Option C: PHP**
```bash
cd C:\Users\admin\Desktop\research_platform
php -S localhost:8080
```
Visit: `http://localhost:8080`

### STEP 8️⃣: Test Login

1. Click **"Sign In"** on login page
2. Use credentials:
   - Email: `test@example.com`
   - Password: `TestPassword123!`
3. Should redirect to Dashboard ✅

If it doesn't work:
- Check browser console (F12) for errors
- Verify `supabase-config.js` has correct URL and key
- Check Supabase project is active

### STEP 9️⃣: Deploy with ngrok (Optional)

Perfect for sharing with team members!

1. **Sign up at** https://ngrok.com

2. **Install ngrok:**
   - Download from ngrok website
   - Or: `npm install -g ngrok`

3. **Authenticate:**
   ```bash
   ngrok config add-authtoken YOUR_TOKEN_HERE
   ```

4. **Start ngrok:**
   ```bash
   # Terminal 1: Keep web server running
   python -m http.server 8080

   # Terminal 2: Expose to internet
   ngrok http 8080
   ```

5. **You'll see:**
   ```
   Session Status       online
   Session Expires      2 hours, 57 minutes
   Version              3.3.5
   Region               us (United States)
   Forwarding           https://abc123def456.ngrok.io -> http://localhost:8080
   ```

6. **Share the HTTPS URL** with your team!
   - Open: `https://abc123def456.ngrok.io`
   - Works on any device with internet

---

## 🔍 Verification Checklist

After setup, verify everything works:

- [ ] Can access dashboard at `http://localhost:8080`
- [ ] Login page loads
- [ ] Can login with test user
- [ ] Dashboard shows 0 uploads
- [ ] Can navigate to Upload page
- [ ] Can upload a CSV file
- [ ] File appears in Recent Activity
- [ ] Statistics update (total = 1)
- [ ] Logout works

---

## ❌ Troubleshooting

### Problem: "Cannot connect to Supabase"

**Cause:** Wrong URL or key, or Supabase project is paused

**Solution:**
1. Check `js/supabase-config.js` has correct values
2. Go to Supabase → Settings → General
3. Verify project says "ACTIVE" (not paused)
4. Copy credentials again and paste

### Problem: "Invalid login credentials"

**Cause:** Wrong email/password or user doesn't exist

**Solution:**
1. Go to Supabase → Authentication → Users
2. Verify user exists
3. Reset password if needed
4. Try test account: `test@example.com` / `TestPassword123!`

### Problem: Upload fails / "Storage bucket not found"

**Cause:** Storage bucket not created or not named correctly

**Solution:**
1. Go to Supabase → Storage → Buckets
2. Verify bucket named `uploads` exists
3. Should be set to "Private"
4. Check Policies tab for INSERT policy

### Problem: "RLS policy violation"

**Cause:** Row-Level Security policies not set up correctly

**Solution:**
1. Go to Supabase → SQL Editor
2. Run this to check policies:
   ```sql
   SELECT * FROM pg_policies WHERE tablename = 'uploads';
   ```
3. Should see at least 2 policies
4. If missing, re-run `research_database.sql`

### Problem: Blank page or JS errors

**Cause:** Missing files or incorrect paths

**Solution:**
1. Check all files exist:
   - `index.html`
   - `dashboard.html`
   - `upload.html`
   - `css/style.css`
   - `js/supabase-config.js`
   - `js/auth.js`
   - `js/dashboard.js`
   - `js/upload.js`
2. Open browser console (F12) and check for errors
3. Verify CSS/JS paths in HTML files are correct

---

## 🎯 First-Time Use Guide

### For Researchers
1. **Login** with your email/password
2. **View Dashboard** to see your upload statistics
3. **Go to Upload** page
4. **Select file** (Excel, Word, or CSV)
5. **Click Upload** or drag-and-drop
6. **Wait for success** message
7. **Return to Dashboard** to see updated stats

### For Admins
1. **Login** with admin account
2. **Dashboard** shows all uploads (not just yours)
3. **Can review** and validate files
4. **Can see** statistics across entire org
5. **Can manage** departments and users

---

## 🔐 Security Reminders

⚠️ **CRITICAL:**
- ✅ Use Supabase **Anon Key** in frontend only
- ❌ Never expose **Service Role Key** in code
- ✅ Enable **HTTPS** when sharing with others
- ✅ Use **strong passwords** for all users
- ✅ Keep **database backup** regularly

---

## 📞 Getting Help

**Common Resources:**
- 📚 [Supabase Docs](https://supabase.com/docs)
- 🔍 [Supabase Community](https://github.com/supabase/supabase/discussions)
- 💬 [Stack Overflow - supabase tag](https://stackoverflow.com/questions/tagged/supabase)
- 📧 Supabase Support (in dashboard)

**Quick Debugging:**
1. **Open browser console:** Press F12
2. **Look for error messages** in Console tab
3. **Check Network tab** for failed API calls
4. **Take screenshot** of error for support

---

## 🎉 Next Steps

After successful setup:

1. **Create more test users** for team testing
2. **Upload test files** in different formats
3. **Customize departments** for your org
4. **Customize CSS colors** to match brand
5. **Add logo** in `assets/` folder
6. **Deploy to production** (Vercel, GitHub Pages, etc.)

---

**Congratulations! Your Research Platform is ready to use! 🚀**

Last Updated: March 2, 2026
Version: 2.0
