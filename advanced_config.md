# 🔧 Advanced Configuration Guide

Professional customizations and advanced features for the Research Platform.

---

## 📁 File Organization Best Practices

### Current Structure
```
research_platform/
├── Frontend Files (HTML, CSS, JS)
├── Database Setup (SQL)
├── Documentation (README, Setup)
└── Configuration Files
```

### Recommended Enhanced Structure
```
research_platform/
├── public/
│   ├── index.html
│   ├── dashboard.html
│   ├── upload.html
│   ├── css/
│   │   ├── style.css
│   │   ├── variables.css (custom properties)
│   │   └── animations.css
│   └── js/
│       ├── modules/
│       │   ├── auth.js
│       │   ├── upload.js
│       │   ├── dashboard.js
│       │   └── supabase-config.js
│       └── utils/
│           ├── validators.js
│           ├── formatters.js
│           └── constants.js
├── docs/
│   ├── README.md
│   ├── SETUP_GUIDE.md
│   ├── API_REFERENCE.md
│   └── TROUBLESHOOTING.md
├── database/
│   ├── schema.sql
│   ├── migrations/
│   └── seed-data.sql
├── config/
│   ├── environment.example
│   └── constants.js
└── .gitignore
```

---

## 🎨 Customization Guide

### Change Color Scheme

**File:** `css/style.css`

Find the `:root` section and modify:

```css
:root {
  /* Primary Colors */
  --primary-color: #1e40af;        /* Change this */
  --primary-dark: #1e3a8a;         /* And this */
  --primary-light: #3b82f6;        /* And this */
  
  /* Status Colors */
  --success-color: #10b981;
  --warning-color: #f59e0b;
  --danger-color: #ef4444;
  
  /* ... rest of colors */
}
```

**Example: Tech Blue Theme**
```css
--primary-color: #0066cc;
--primary-dark: #0052a3;
--primary-light: #3399ff;
--success-color: #00aa44;
--danger-color: #dd0000;
```

### Add Company Logo

1. **Save logo** as `assets/logo.png` (or `.svg`)
2. **Edit `index.html`** to replace icon:

```html
<!-- Before -->
<div class="logo-icon">
  <i class="fas fa-flask-vial"></i>
</div>

<!-- After -->
<div class="logo-icon">
  <img src="assets/logo.png" alt="Company Logo" style="width: 100%; height: 100%; object-fit: contain;">
</div>
```

### Customize Typography

**File:** `css/style.css`

```css
:root {
  /* Change font family */
  --font-family: 'Inter, -apple-system, BlinkMacSystemFont, sans-serif';
  
  /* Adjust sizes */
  --font-size-base: 15px;    /* Was 14px */
  --font-size-lg: 20px;      /* Was 18px */
}
```

---

## 🔐 Security Enhancements

### Enable Email Verification

**Supabase Settings → Authentication → Email**

```sql
-- Only allow verified emails to login
ALTER TABLE profiles ADD COLUMN email_verified BOOLEAN DEFAULT false;

-- Create policy
CREATE POLICY "Only verified users can upload"
ON uploads FOR INSERT
WITH CHECK (
  (SELECT email_confirmed_at FROM auth.users WHERE id = auth.uid()) IS NOT NULL
);
```

### Add IP Logging

**File:** `js/upload.js` (add to upload function)

```javascript
// Get user's IP address
async function getClientIP() {
  try {
    const response = await fetch('https://api.ipify.org?format=json');
    const data = await response.json();
    return data.ip;
  } catch (error) {
    console.error('IP fetch failed:', error);
    return null;
  }
}

// Store IP with upload
const clientIP = await getClientIP();
const { error: insertError } = await supabase
  .from('uploads')
  .insert([{
    user_id: user.id,
    // ... other fields
    client_ip: clientIP,  // Add this
    // ...
  }]);
```

### Enable 2FA

Supabase provides built-in 2FA. Enable via:
- Settings → Authentication → Security → Session Duration
- Set reasonable session timeout (e.g., 24 hours)

---

## 📊 Advanced Dashboard Features

### Add Charts & Analytics

Install Chart.js:

```html
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
```

**Example: Upload trend chart**

```javascript
// dashboard.js - Add this function
async function loadUploadTrends() {
  const { data: uploads } = await supabase
    .from('uploads')
    .select('uploaded_at')
    .gte('uploaded_at', new Date(Date.now() - 30*24*60*60*1000).toISOString());
  
  // Group by date
  const trend = {};
  uploads.forEach(u => {
    const date = new Date(u.uploaded_at).toLocaleDateString();
    trend[date] = (trend[date] || 0) + 1;
  });
  
  // Create chart
  new Chart(ctx, {
    type: 'line',
    data: {
      labels: Object.keys(trend),
      datasets: [{
        label: 'Uploads Per Day',
        data: Object.values(trend),
        borderColor: '#1e40af',
        fill: true
      }]
    }
  });
}
```

### Email Notifications

Use Supabase Functions (with Resend or SendGrid):

```javascript
// Function to send notification
async function notifyAdminOfUpload(uploadId) {
  const { error } = await supabase.functions.invoke('send-notification', {
    body: { uploadId }
  });
}
```

### Export Data

```javascript
// Export uploads as CSV
async function exportUploadsCSV() {
  const { data: uploads } = await supabase
    .from('uploads')
    .select('*');
  
  const csv = [
    ['ID', 'Filename', 'Status', 'Date'],
    ...uploads.map(u => [u.id, u.original_filename, u.validation_status, u.uploaded_at])
  ]
    .map(row => row.join(','))
    .join('\n');
  
  // Trigger download
  const blob = new Blob([csv], { type: 'text/csv' });
  const url = window.URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'uploads.csv';
  a.click();
}
```

---

## ⚡ Performance Optimization

### 1. Lazy Loading Images

```html
<img 
  src="logo.png" 
  loading="lazy"
  alt="Logo"
>
```

### 2. Optimize CSS

Remove unused CSS via PurgeCSS:

```bash
npm install -g purgecss
purgecss --css css/style.css --content index.html dashboard.html upload.html --output css/style.min.css
```

### 3. Minify JavaScript

```bash
npm install -g terser
terser js/auth.js -o js/auth.min.js
```

### 4. Enable GZIP Compression

In `.htaccess` or web server config:

```apache
<IfModule mod_deflate.c>
  AddOutputFilterByType DEFLATE text/html
  AddOutputFilterByType DEFLATE text/plain
  AddOutputFilterByType DEFLATE text/xml
  AddOutputFilterByType DEFLATE text/css
  AddOutputFilterByType DEFLATE text/javascript
  AddOutputFilterByType DEFLATE application/javascript
</IfModule>
```

### 5. Browser Caching

Set cache headers:

```apache
<IfModule mod_expires.c>
  ExpiresActive On
  ExpiresByType text/css "access plus 1 month"
  ExpiresByType text/javascript "access plus 1 month"
  ExpiresByType image/jpeg "access plus 1 year"
  ExpiresByType image/png "access plus 1 year"
</IfModule>
```

---

## 🧪 Testing Strategies

### Unit Tests (JavaScript)

Using Jest:

```javascript
// js/__tests__/upload.test.js
describe('File Validation', () => {
  test('rejects files over 10MB', () => {
    const largeFile = { size: 11 * 1024 * 1024 };
    expect(validateFile(largeFile)).toEqual({ 
      valid: false, 
      message: 'File too large' 
    });
  });
  
  test('accepts CSV files', () => {
    const csvFile = { type: 'text/csv', size: 1024 };
    expect(validateFile(csvFile).valid).toBe(true);
  });
});
```

### Integration Tests

```javascript
// Test full upload flow
describe('Upload Flow', () => {
  test('uploads file and updates dashboard', async () => {
    // 1. Upload file
    // 2. Check database
    // 3. Verify dashboard updates
  });
});
```

### Load Testing

Use Apache JMeter or k6:

```bash
k6 run load-test.js
```

---

## 🌍 Multi-Language Support (i18n)

### Setup i18n

```javascript
// js/i18n.js
const translations = {
  en: {
    login: 'Sign In',
    upload: 'Upload File',
    dashboard: 'Dashboard'
  },
  es: {
    login: 'Iniciar Sesión',
    upload: 'Subir Archivo',
    dashboard: 'Panel de Control'
  }
};

function t(key, lang = 'en') {
  return translations[lang][key];
}
```

**Use in HTML:**

```html
<button>{{ t('login') }}</button>
```

---

## 📱 Progressive Web App (PWA)

Add to make installable:

**1. Create `manifest.json`:**

```json
{
  "name": "Research Platform",
  "short_name": "Research",
  "start_url": "/index.html",
  "display": "standalone",
  "theme_color": "#1e40af",
  "background_color": "#ffffff",
  "icons": [
    {
      "src": "assets/icon-192.png",
      "sizes": "192x192",
      "type": "image/png"
    }
  ]
}
```

**2. Add to HTML:**

```html
<link rel="manifest" href="manifest.json">
<meta name="theme-color" content="#1e40af">
<link rel="icon" type="image/png" href="assets/icon-192.png">
```

---

## 🔄 CI/CD Pipeline

### GitHub Actions Example

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to Vercel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: vercel/action@master
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
```

---

## 📈 Monitoring & Analytics

### Add Google Analytics

```html
<script async src="https://www.googletagmanager.com/gtag/js?id=GA_ID"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());
  gtag('config', 'GA_ID');
</script>
```

### Track User Events

```javascript
// Track upload
function trackUpload(fileSize, fileType) {
  gtag('event', 'file_upload', {
    'file_size': fileSize,
    'file_type': fileType
  });
}
```

---

## 🛠️ Environment Variables

**Create `.env` file (don't commit):**

```env
VITE_SUPABASE_URL=https://xxx.supabase.co
VITE_SUPABASE_SECRET_KEY=eyJhbGc...
VITE_ENVIRONMENT=production
```

**Use in code:**

```javascript
const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
```

---

## 🔄 Database Versioning

Track migration history:

```sql
-- migrations/001_initial_schema.sql
CREATE TABLE schema_versions (
  id SERIAL PRIMARY KEY,
  version VARCHAR(20) NOT NULL UNIQUE,
  executed_at TIMESTAMP DEFAULT now()
);

INSERT INTO schema_versions (version) VALUES ('001');
```

---

## 🚀 Production Deployment Checklist

- [ ] Environment variables configured
- [ ] SSL certificates installed
- [ ] Database backups automated
- [ ] Monitoring & alerts set up
- [ ] Rate limiting configured
- [ ] CORS properly configured
- [ ] Error logging enabled
- [ ] Performance metrics tracked
- [ ] Security headers added
- [ ] User data encryption at rest
- [ ] Incident response plan ready

---

**Advanced Customization Complete! 🎉**

For more information, see main README.md and SETUP_GUIDE.md
