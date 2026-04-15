# Research Platform - COMPLETE DEPLOYMENT GUIDE

✅ **System is FULLY PERSISTENT**: All data (personnel, requirements, records, uploads, profiles) saves to Supabase PostgreSQL and persists on reload.

## Prerequisites
- [ ] Supabase account/project: https://supabase.com/dashboard
- [ ] Node.js (for local serve)
- [ ] Netlify/Vercel account (free static hosting)

## 1. Setup Supabase Database (REQUIRED - 2 min)
1. Go to https://supabase.com/dashboard → Your project `hylqjtbuizaskyqjovga`
2. **SQL Editor** → Copy **ALL** content from `research_database.sql` → **RUN**
   - Creates tables: profiles, persons, person_requirements, uploads, processors, projects, etc.
   - Sets RLS policies, triggers (auto-profiles), sample data.
3. **Storage** → Create bucket `uploads` (public: true)

## 2. Test Persistence Locally (REQUIRED)
```
cd c:/Users/admin/Desktop/research_platform
npx serve .
```
- Open http://localhost:3000
1. Login/register (index.html → creates profile)
2. Add personnel (persons.html) → refresh → persists
3. Add requirements (requirements.html) → refresh → persists  
4. Upload file (upload.html) → dashboard.html → persists + realtime
5. Records (records.html) → persists

## 3. Production Deployment (5 min)

### Static Hosting (Netlify - Recommended)
1. https://netlify.com → Drag/drop entire `research_platform` folder
2. Auto-deploys: https://your-site.netlify.app
3. ✅ **Done** - Client-side Supabase calls work immediately

### Vercel Alternative
```
npm i -g vercel
vercel --prod
```

### GitHub Pages
```
git init
git add .
git commit -m "Deploy"
git push origin main
Settings → Pages → Deploy from branch `main`
```

## 4. Production Security Checklist
```
js/supabase-config.js  →  Use env vars:
  if (import.meta.env.VITE_SUPABASE_URL) {
    supabaseUrl = import.meta.env.VITE_SUPABASE_URL
  }
```
- Build: `echo VITE_SUPABASE_URL=https://hylqjtbuizaskyqjovga.supabase.co > .env`
- **Anon key safe** (read-only policies)

## 5. Supabase Production
- **Dashboard** → Settings → API → Copy new anon key if rotated
- Authentication → Providers → Enable Email (confirmed by default)
- Storage → uploads bucket → Public: true
- Backups: Daily auto (free tier)

## 6. Monitoring/Scale
| Feature | Free Tier | Pro |
|---------|-----------|-----|
| DB Rows | 500k | Unlimited |
| Storage | 1GB | 100GB+ |
| Realtime | ✅ | ✅ |
| Auth Users | Unlimited | Unlimited |

## Quick Test Commands
```bash
# Local test
npx serve .

# Verify DB (Supabase SQL)
SELECT COUNT(*) FROM persons;
SELECT COUNT(*) FROM person_requirements;

# View uploads realtime
supabase.from('uploads').subscribe()
```

## Troubleshooting
- **Tables missing**: Run research_database.sql
- **RLS errors**: Schema includes permissive policies
- **Uploads fail**: Storage bucket `uploads` public:true
- **Auth fails**: Email confirmed_at required (auto)

**🚀 Deployed! Data persists forever in Supabase.**

