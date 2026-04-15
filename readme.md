# # 🏗️ Research Platform — Supabase + Frontend Version (ngrok-ready)

A professional, secure research document management platform built with modern web technologies. Designed for teams to upload, validate, and manage research documents with role-based access control.

---

## 📋 System Overview

**Technology Stack:**
- **Frontend:** HTML5, CSS3, JavaScript (ES6+)
- **Backend:** Supabase (PostgreSQL, Auth, Storage)
- **Authentication:** Email/Password via Supabase Auth
- **Deployment:** ngrok (local development) or cloud hosting
- **Real-time:** Supabase PostgreSQL subscriptions

**Key Benefits:**
✅ No server-side code needed  
✅ Built-in authentication system  
✅ Secure file storage with hashing  
✅ Real-time dashboard updates  
✅ Mobile-responsive design  
✅ Department-based organization  
✅ File validation & metadata tracking  

---

## 🎯 Key Features

### Authentication & Security
- ✅ User registration and login (email/password)
- ✅ Session management with automatic guards
- ✅ Secure password handling via Supabase
- ✅ Role-based access control (admin, researcher)
- ✅ Row-Level Security (RLS) in PostgreSQL

### File Management
- ✅ Upload multiple file types (Excel, Word, CSV)
- ✅ Drag-and-drop file upload
- ✅ File size validation (max 10 MB)
- ✅ Secure filename hashing
- ✅ MIME type verification
- ✅ Real-time upload progress

### Dashboard & Analytics
- ✅ Statistics panel (total, valid, rejected)
- ✅ Recent activity feed
- ✅ Department filtering
- ✅ Real-time updates via subscriptions
- ✅ Professional UI with smooth animations

### Professional Features
- ✅ Form validation and error handling
- ✅ Loading states and feedback
- ✅ Responsive design (desktop, tablet, mobile)
- ✅ Dark & light mode support
- ✅ Accessibility features (ARIA labels, semantic HTML)
- ✅ XSS protection and input sanitization

---

## 📁 Project Structure

```
research_platform/
├── index.html              # Login page
├── dashboard.html          # Dashboard with statistics
├── upload.html             # File upload page
├── README.md              # This file
├── research_database.sql  # Database schema
├── css/
│   └── style.css          # Professional styling (1000+ lines)
├── js/
│   ├── supabase-config.js # Supabase initialization
│   ├── auth.js            # Authentication logic
│   ├── upload.js          # Upload handling & validation
│   └── dashboard.js       # Statistics & real-time updates
└── assets/
    └── (optional images, logos)
```

---

## 🗄️ Database Schema

### `departments` Table
```sql
CREATE TABLE departments (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT now()
);
```

### `profiles` Table (via Supabase Auth)
```sql
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username VARCHAR(100) NOT NULL UNIQUE,
  role TEXT CHECK(role IN ('admin','researcher')) DEFAULT 'researcher',
  department_id INT REFERENCES departments(id),
  created_at TIMESTAMP DEFAULT now()
);
```

### `uploads` Table
```sql
CREATE TABLE uploads (
  id SERIAL PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  department_id INT REFERENCES departments(id),
  original_filename TEXT NOT NULL,
  stored_filename TEXT NOT NULL,
  file_type TEXT CHECK(file_type IN ('excel','word','csv')),
  file_size INT NOT NULL,
  validation_status TEXT CHECK(validation_status IN ('valid','rejected','pending')) DEFAULT 'pending',
  uploaded_at TIMESTAMP DEFAULT now(),
  INDEX(user_id),
  INDEX(uploaded_at)
);
```

---

## 🚀 Quick Start

### Prerequisites
- A Supabase account (free tier available at https://supabase.com)
- Node.js installed (for http-server or similar tools)
- ngrok account (optional, for testing via internet)

### Step 1: Set Up Supabase

1. **Create a Supabase Project**
   - Go to https://app.supabase.com
   - Click "New Project"
   - Choose your region
   - Set a strong password for the database

2. **Run SQL Setup**
   - Go to SQL Editor in Supabase console
   - Copy the SQL from `research_database.sql`
   - Paste and execute

3. **Enable Row-Level Security (RLS)**
   ```sql
   -- For profiles table
   ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
   
   -- For uploads table
   ALTER TABLE uploads ENABLE ROW LEVEL SECURITY;
   
   -- Policy: Users can only see their own uploads
   CREATE POLICY "Users can view own uploads" ON uploads
   FOR SELECT USING (auth.uid() = user_id);
   
   -- Policy: Users can insert their own uploads
   CREATE POLICY "Users can insert own uploads" ON uploads
   FOR INSERT WITH CHECK (auth.uid() = user_id);
   ```

4. **Set Up Storage Bucket**
   - Go to Storage → Buckets
   - Create a new bucket named `uploads`
   - Set to Private
   - Add policy: Allow authenticated users to upload/download their own files

5. **Get Your Credentials**
   - Go to Settings → API
   - Copy `Project URL` and `Anon Key`
   - **Never expose your `Service Key` in frontend code!**

### Step 2: Configure Frontend

1. **Edit `js/supabase-config.js`**
   ```javascript
   const supabaseUrl = 'YOUR_SUPABASE_URL';  // Paste here
   const supabaseKey = 'YOUR_ANON_PUBLIC_KEY'; // Paste here
   ```

2. **Verify file structure**
   - All HTML, CSS, and JS files are in place
   - Check folder paths in HTML `<link>` and `<script>` tags

### Step 3: Run Locally

**Option A: Using Python (built-in)**
```bash
cd c:\Users\admin\Desktop\research_platform
python -m http.server 8080
```

**Option B: Using Node.js**
```bash
npm install -g http-server
http-server . -p 8080
```

**Option C: Using PHP**
```bash
cd c:\Users\admin\Desktop\research_platform
php -S localhost:8080
```

Visit: http://localhost:8080

### Step 4: Deploy with ngrok (Optional)

1. **Create ngrok account**
   - Sign up at https://ngrok.com
   - Download ngrok

2. **Connect your account**
   ```bash
   ngrok config add-authtoken YOUR_AUTH_TOKEN
   ```

3. **Expose your local server**
   ```bash
   # Terminal 1: Start local server
   python -m http.server 8080

   # Terminal 2: Start ngrok
   ngrok http 8080
   ```

4. **Share the HTTPS link**
   - ngrok will show: `https://xxxx-xxx-xxx.ngrok.io`
   - Share this URL with your team
   - Access works globally via HTTPS

---

## 👥 User Roles & Permissions

### Researcher Role
- ✅ View own uploads
- ✅ Upload new files
- ✅ See own statistics
- ❌ Cannot access other users' files
- ❌ Cannot access admin features

### Admin Role
- ✅ View all uploads
- ✅ See all statistics
- ✅ Manage users and departments
- ✅ Validate rejected files
- ✅ Download any file

---

## 📝 File Upload Flow

```
1. User selects file
   ↓
2. Browser-side validation
   - Check MIME type
   - Check file size (< 10MB)
   ↓
3. Generate secure filename
   - Format: {timestamp}_{random}.{extension}
   ↓
4. Upload to Supabase Storage
   - Encrypted at rest
   - HTTPS in transit
   ↓
5. Save metadata to database
   - Original filename
   - Hashed filename
   - User ID
   - Timestamp
   - Status: 'valid' or 'pending'
   ↓
6. Real-time dashboard update
   - Statistics refresh
   - Upload appears in activity feed
```

---

## 🔐 Security Measures

### Frontend Security
- ✅ Input validation for all forms
- ✅ MIME type checking
- ✅ File size limits
- ✅ XSS prevention (input sanitization)
- ✅ CSRF tokens via Supabase session

### Backend Security
- ✅ Supabase Auth with hashed passwords
- ✅ Row-Level Security (RLS) policies
- ✅ Encrypted file storage
- ✅ HTTPS-only communication
- ✅ Session tokens expire after 24 hours
- ✅ Service key never exposed in frontend

### Best Practices
```javascript
// ✅ DO: Use anon key in frontend
const supabaseKey = 'eyJhbG...'; // Anon/public key only

// ❌ DON'T: Never use service key in frontend
const serviceKey = 'eyJhbG...'; // NEVER in client code
```

---

## 🎨 UI/UX Features

### Professional Design
- Modern gradient backgrounds
- Smooth animations and transitions
- Consistent color scheme
- Professional typography
- Clear visual hierarchy

### Responsive Layout
- **Desktop:** Full features, side-by-side layouts
- **Tablet:** Stacked layouts, optimized touch targets
- **Mobile:** Single-column, large buttons, readable fonts

### User Feedback
- Loading spinners during operations
- Success/error alerts with icons
- Form validation messages
- Real-time statistics updates
- Drag-and-drop visual feedback

### Accessibility
- Semantic HTML (`<nav>`, `<main>`, `<section>`)
- ARIA labels for screen readers
- Keyboard navigation support
- Color contrast meets WCAG standards
- Form labels properly associated

---

## 🧪 Testing

### Test Account
```
Email: test@example.com
Password: TestPassword123!
```

### Test Scenarios
1. **Login**
   - Try with wrong password → Error message
   - Try with empty fields → Validation error
   - Try with correct credentials → Redirect to dashboard

2. **Upload**
   - Drag and drop a file → Preview shown
   - Upload valid Excel file → Success message
   - Try uploading 20MB file → Error (too large)
   - Try uploading .txt file → Error (unsupported)

3. **Dashboard**
   - Check statistics accuracy
   - Verify upload appears in recent activity
   - Test real-time refresh (open 2 tabs, upload in one)

4. **Responsive**
   - Test on mobile device (375px width)
   - Test on tablet (768px width)
   - Test on desktop (1200px+ width)

---

## 🔧 Troubleshooting

### Issue: "Cannot connect to Supabase"
**Solution:**
- Check `supabase-config.js` credentials
- Verify Supabase project is active
- Check internet connection

### Issue: File upload fails
**Solution:**
- Verify storage bucket exists and is public
- Check RLS policies allow uploads
- Ensure file size < 10MB
- Check file type is supported

### Issue: Real-time updates not working
**Solution:**
- Verify Supabase subscriptions are enabled
- Check browser console for errors
- Refresh page to resync

### Issue: "Unauthorized" error
**Solution:**
- Log out and log back in
- Session may have expired (24 hours)
- Check user role and permissions

---

## 📊 Performance Optimization

Implemented features:
- ✅ Lazy loading for uploads list
- ✅ Minimal page reloads
- ✅ CSS animations use GPU (transform, opacity)
- ✅ Debounced file input
- ✅ Cached file previews
- ✅ Optimized Supabase queries with indexes

---

## 🚀 Production Deployment

### Option 1: Vercel (Recommended)
```bash
# 1. Push to GitHub
git push origin main

# 2. Connect to Vercel
# Go to vercel.com → Import project

# 3. Set environment variables in Vercel dashboard
VITE_SUPABASE_URL=your_url
VITE_SUPABASE_KEY=your_key
```

### Option 2: GitHub Pages
```bash
# Static files only (no backend)
# Push repo to GitHub
# Go to Settings → Pages → Deploy from main branch
```

### Option 3: Traditional Hosting
```bash
# Upload files via FTP to any web host
# Update supabase-config.js with your credentials
```

### Option 4: Docker
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY . .
RUN npm install -g http-server
EXPOSE 8080
CMD ["http-server", ".", "-p", "8080"]
```

---

## 📝 Database Backup

```bash
# Backup PostgreSQL database
pg_dump postgresql://user:password@db.supabase.co:5432/postgres > backup.sql

# Backup files from storage
# (Use Supabase dashboard or AWS CLI for S3-compatible API)
```

---

## 🤝 Contributing

To enhance the platform:
1. Create new branch: `git checkout -b feature/new-feature`
2. Make changes and test thoroughly
3. Commit changes: `git commit -m "Add new feature"`
4. Push to branch: `git push origin feature/new-feature`
5. Open pull request

---

## 📞 Support & Documentation

- **Supabase Docs:** https://supabase.com/docs
- **PostgreSQL Docs:** https://www.postgresql.org/docs/
- **ngrok Docs:** https://ngrok.com/docs
- **HTML/CSS/JS:** https://developer.mozilla.org

---

## 📄 License

This project is provided as-is for internal research use.

---

## 🎉 What's New in v2.0

**Enhanced Features:**
- ✨ Professional modern UI with gradient backgrounds
- ✨ Drag-and-drop file upload
- ✨ Real-time statistics with animations
- ✨ Enhanced error handling & user feedback
- ✨ Recent activity feed
- ✨ Better mobile responsiveness
- ✨ Accessibility improvements
- ✨ Comprehensive documentation

**Technical Improvements:**
- 🔧 Modularized JavaScript code
- 🔧 Better error messages
- 🔧 Extended CSS design system
- 🔧 Performance optimizations
- 🔧 Security hardening

---

**Built with ❤️ for research teams worldwide**

## Setup

1. Create Supabase project
2. Run SQL tables from project plan
3. Create storage bucket named 'uploads' (private)
4. Enable RLS and apply policies:
   - Users can insert/select own uploads
   - Admin can view all

## Local Run

npx http-server . -p 8080

## ngrok

ngrok http 8080

## Test Accounts

Create via Supabase Auth:

Admin:
admin@test.com / password123

Researcher:
researcher@test.com / password123
