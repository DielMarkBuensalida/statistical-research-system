# 🚀 Quick Reference Guide

Fast lookup for common tasks and code snippets.

---

## 📁 File Locations

| Component | File | Purpose |
|-----------|------|---------|
| Configuration | `js/supabase-config.js` | Supabase URL & API keys |
| Auth Logic | `js/auth.js` | Login, logout, session guard |
| Upload Handler | `js/upload.js` | File validation & upload |
| Dashboard | `js/dashboard.js` | Statistics & real-time updates |
| Styling | `css/style.css` | All colors, layouts, animations |
| Schema | `research_database.sql` | Database tables & policies |

---

## 🔑 API Credentials Setup

```javascript
// js/supabase-config.js
import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js/+esm'

const supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';  // Anon Key

export const supabase = createClient(supabaseUrl, supabaseKey);
```

**Get from:** Supabase Dashboard → Settings → API

---

## 🔐 Authentication

### Check if User Logged In
```javascript
const { data } = await supabase.auth.getSession();
if (data.session) {
  console.log('User:', data.session.user.email);
} else {
  window.location.href = 'index.html';
}
```

### Login
```javascript
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'user@example.com',
  password: 'password123'
});
```

### Logout
```javascript
await supabase.auth.signOut();
```

### Get Current User
```javascript
const { data } = await supabase.auth.getSession();
const user = data.session?.user;
```

---

## 📤 File Upload

### Validate File
```javascript
const SUPPORTED = {
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'excel',
  'application/vnd.ms-excel': 'excel',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'word',
  'text/csv': 'csv'
};

function validateFile(file) {
  if (!SUPPORTED[file.type]) {
    return { valid: false, message: 'Unsupported file type' };
  }
  if (file.size > 10 * 1024 * 1024) {
    return { valid: false, message: 'File too large (max 10MB)' };
  }
  return { valid: true };
}
```

### Upload to Storage
```javascript
const { data, error } = await supabase.storage
  .from('uploads')
  .upload('filename.xlsx', file);

if (error) console.error('Upload failed:', error);
```

### Save Metadata
```javascript
const { error } = await supabase
  .from('uploads')
  .insert([{
    user_id: user.id,
    original_filename: file.name,
    stored_filename: 'hashed_filename',
    file_type: 'excel',
    file_size: file.size,
    validation_status: 'valid'
  }]);
```

---

## 📊 Fetch Data

### Get User's Uploads
```javascript
const { data: uploads, error } = await supabase
  .from('uploads')
  .select('*')
  .eq('user_id', user.id)
  .order('uploaded_at', { ascending: false });
```

### Get All Uploads (Admin)
```javascript
const { data: uploads, error } = await supabase
  .from('uploads')
  .select('*')
  .order('uploaded_at', { ascending: false });
```

### Filter by Status
```javascript
const { data } = await supabase
  .from('uploads')
  .select('*')
  .eq('validation_status', 'valid');
```

### Count Records
```javascript
const { count } = await supabase
  .from('uploads')
  .select('*', { count: 'exact', head: true });
```

---

## 🔄 Real-time Subscriptions

### Listen for Changes
```javascript
supabase
  .channel('uploads')
  .on(
    'postgres_changes',
    {
      event: '*',        // INSERT, UPDATE, DELETE
      schema: 'public',
      table: 'uploads'
    },
    (payload) => {
      console.log('Change received!', payload);
      loadStats(); // Refresh stats
    }
  )
  .subscribe();
```

### Unsubscribe
```javascript
const subscription = supabase.channel('uploads').subscribe();
// Later...
subscription.unsubscribe();
```

---

## 💾 Insert / Update / Delete

### Insert Record
```javascript
const { data, error } = await supabase
  .from('uploads')
  .insert([{ user_id: '123', original_filename: 'doc.xlsx' }]);
```

### Update Record
```javascript
const { data, error } = await supabase
  .from('uploads')
  .update({ validation_status: 'rejected' })
  .eq('id', uploadId);
```

### Delete Record
```javascript
const { error } = await supabase
  .from('uploads')
  .delete()
  .eq('id', uploadId);
```

---

## 📝 Common Queries

### Get Statistics
```javascript
async function getStats(userId) {
  const { data: uploads } = await supabase
    .from('uploads')
    .select('validation_status')
    .eq('user_id', userId);

  return {
    total: uploads?.length || 0,
    valid: uploads?.filter(u => u.validation_status === 'valid').length || 0,
    rejected: uploads?.filter(u => u.validation_status === 'rejected').length || 0
  };
}
```

### Get Recent Uploads
```javascript
const { data } = await supabase
  .from('uploads')
  .select('*')
  .eq('user_id', userId)
  .order('uploaded_at', { ascending: false })
  .limit(10);
```

### Search by Filename
```javascript
const { data } = await supabase
  .from('uploads')
  .select('*')
  .ilike('original_filename', `%${searchTerm}%`);
```

---

## 🎨 CSS Quick Changes

### Change Primary Color
```css
:root {
  --primary-color: #1e40af;      /* Blue */
  --primary-dark: #1e3a8a;
  --primary-light: #3b82f6;
}
```

**Popular Colors:**
- Blue: `#1e40af`
- Green: `#059669`
- Purple: `#7c3aed`
- Red: `#dc2626`
- Orange: `#ea580c`

### Adjust Spacing
```css
:root {
  --spacing-lg: 24px;    /* Larger padding */
  --spacing-xl: 32px;
  --spacing-2xl: 48px;
}
```

### Change Font Size
```css
body {
  font-size: 16px;       /* Instead of 14px */
}
```

---

## 🧪 Testing Data

### Create Test File
```javascript
// Create a test CSV file
const csvContent = 'Name,Email,Status\nJohn,john@example.com,Active';
const blob = new Blob([csvContent], { type: 'text/csv' });
const file = new File([blob], 'test.csv', { type: 'text/csv' });
```

### Test Upload
```javascript
// Simulate file upload
const input = document.getElementById('fileInput');
const file = new File(['test'], 'file.xlsx', { type: 'application/vnd.ms-excel' });
const dataTransfer = new DataTransfer();
dataTransfer.items.add(file);
input.files = dataTransfer.files;
```

---

## 🚨 Error Handling

### Common Errors

```javascript
// Authentication Error
if (error && error.message === 'Invalid login credentials') {
  alert('Wrong email or password');
}

// Storage Error
if (error && error.message.includes('bucket')) {
  alert('Storage bucket not found - check Supabase setup');
}

// RLS Policy Error
if (error && error.message.includes('row-level security')) {
  alert('Permissions denied - check RLS policies');
}
```

### Show Error UI
```javascript
function showError(message) {
  const alert = document.getElementById('errorAlert');
  const text = document.getElementById('errorMessage');
  
  text.innerText = message;
  alert.style.display = 'flex';
  
  setTimeout(() => {
    alert.style.display = 'none';
  }, 5000);
}
```

---

## 📋 SQL Snippets

### Add Test User Manually
```sql
INSERT INTO profiles (id, username, role)
VALUES ('uuid-here', 'testuser', 'researcher');
```

### Check RLS Policies
```sql
SELECT * FROM pg_policies WHERE tablename = 'uploads';
```

### View All Tables
```sql
SELECT * FROM information_schema.tables WHERE table_schema = 'public';
```

### Count Uploads
```sql
SELECT COUNT(*) FROM uploads;
```

### Get Upload Stats
```sql
SELECT 
  validation_status,
  COUNT(*) as count,
  SUM(file_size) as total_size
FROM uploads
GROUP BY validation_status;
```

---

## 🔧 Environment Setup

### Local Server Commands

**Python:**
```bash
cd c:\Users\admin\Desktop\research_platform
python -m http.server 8080
# Visit: http://localhost:8080
```

**Node.js:**
```bash
npm install -g http-server
http-server . -p 8080
```

**PHP:**
```bash
php -S localhost:8080
```

---

## 🚀 Deployment Commands

### ngrok
```bash
# Start ngrok tunnel
ngrok http 8080

# Get public URL (like https://abc123def456.ngrok.io)
```

### GitHub Pages
```bash
git push origin main
# Enable Pages in GitHub Settings → Pages
```

### Vercel
```bash
vercel
# Follow CLI prompts
```

---

## 🐛 Debugging Tips

### Check Browser Console
```javascript
// Opens browser developer tools
F12 or Ctrl+Shift+I
// Go to Console tab to see errors
```

### Log Data
```javascript
console.log('User:', user);
console.log('Uploads:', uploads);
console.log('Error:', error);
```

### Check Network
1. Open DevTools (F12)
2. Go to Network tab
3. Perform action
4. See all API calls
5. Click request to view details

### Test Supabase Connection
```javascript
// In browser console
import { supabase } from './js/supabase-config.js';
const { data, error } = await supabase.auth.getSession();
console.log(data, error);
```

---

## 📚 Quick Links

| Resource | Link |
|----------|------|
| Supabase Docs | https://supabase.com/docs |
| JavaScript Docs | https://developer.mozilla.org/en-US/docs/Web/JavaScript |
| CSS Reference | https://developer.mozilla.org/en-US/docs/Web/CSS |
| PostgreSQL Docs | https://www.postgresql.org/docs/ |
| ngrok Docs | https://ngrok.com/docs |

---

## ✅ Checklist Before Deployment

- [ ] Credentials in `supabase-config.js`
- [ ] Database schema created via SQL
- [ ] Storage bucket `uploads` created
- [ ] RLS policies enabled
- [ ] Test user created
- [ ] Login works
- [ ] Upload works
- [ ] Dashboard displays stats
- [ ] Project files structure correct
- [ ] All CSS/JS paths are correct

---

## 🎯 Common Workflows

### Add New User Feature
1. Create new HTML page
2. Import `auth.js` for session guard
3. Import `supabase-config.js`
4. Write logic
5. Add CSS styles in `style.css`
6. Test on all devices

### Debug Upload Issue
1. Check browser console (F12) for errors
2. Verify file type is supported
3. Check file size < 10MB
4. Verify storage bucket exists
5. Check RLS policies allow uploads
6. Test with simple CSV file first

### Monitor Performance
1. Open DevTools Network tab
2. Check load times
3. Look for large files
4. Check for failed requests
5. Use Lighthouse audit (right-click → Inspect)

---

**Happy coding! 🚀**

Last Updated: March 2, 2026
