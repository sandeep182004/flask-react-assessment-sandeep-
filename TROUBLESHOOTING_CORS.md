# Troubleshooting "TypeError: Failed to fetch" Error

## Problem
You're getting `TypeError: Failed to fetch` when testing the backend.

## Common Causes & Solutions

### 1. **Frontend Not Running** (Most Common)
The webpack dev server must be running for the proxy to work.

**Solution:**
```powershell
# Start the frontend dev server
npm run serve:frontend
```

The frontend should run on `http://localhost:3000` and proxy API requests to `http://localhost:8080`.

### 2. **Testing from Wrong URL**
- ✅ **Correct**: Make requests to `http://localhost:3000/api` (frontend with proxy)
- ❌ **Wrong**: Making requests directly to `http://localhost:8080/api` from browser

**Why?** 
- Browser enforces CORS when making requests from a web page
- The webpack proxy handles CORS for you
- Always use the frontend URL (`localhost:3000`) when testing from browser

### 3. **CORS Configuration**
The backend CORS has been updated to allow:
- `http://localhost:3000`
- `http://127.0.0.1:3000`
- All HTTP methods (GET, POST, PUT, DELETE, OPTIONS, PATCH)
- Authorization headers

**Note:** Backend must be restarted for CORS changes to take effect.

### 4. **Backend Not Running**
Verify backend is running on port 8080:

```powershell
# Check if port 8080 is listening
netstat -ano | Select-String ":8080.*LISTENING"

# Test backend directly
Invoke-WebRequest -Uri "http://localhost:8080/swagger" -UseBasicParsing
```

### 5. **Testing from Browser Console**
If testing from browser console on a page:

**Option A: Use the frontend URL (recommended)**
```javascript
// This works because it goes through the webpack proxy
fetch('http://localhost:3000/api')
  .then(r => r.json())
  .then(console.log)
```

**Option B: Use Swagger UI**
- Open: http://localhost:8080/swagger
- Test endpoints directly from Swagger UI
- No CORS issues when using Swagger

**Option C: Disable CORS in browser (NOT recommended for production)**
Only for development testing. Use a browser extension or start Chrome with:
```
chrome.exe --user-data-dir="C:/Chrome dev session" --disable-web-security
```

### 6. **Testing from Postman/curl**
These tools don't enforce CORS, so you can test directly:
```powershell
# Test API endpoint
curl http://localhost:8080/api

# Test with authentication
curl -H "Authorization: Bearer YOUR_TOKEN" http://localhost:8080/api/tasks
```

## Quick Fix Checklist

1. ✅ **Backend is running** on port 8080
2. ✅ **Frontend is running** on port 3000
3. ✅ **Using correct URL**: `http://localhost:3000/api` (not `:8080`)
4. ✅ **Backend CORS updated** and server restarted
5. ✅ **Testing from frontend app** or Swagger UI

## Testing Steps

### Step 1: Start Backend
```powershell
cd src\apps\backend
$env:APP_ENV = "development"
$env:PYTHONPATH = (Get-Location).Path
..\..\..\venv\Scripts\waitress-serve.exe --listen 127.0.0.1:8080 server:app
```

### Step 2: Start Frontend (in another terminal)
```powershell
npm run serve:frontend
```

### Step 3: Test from Browser
- Open: http://localhost:3000
- The frontend app should automatically use the correct API URL
- Check browser console for any errors

### Step 4: Test from Swagger UI
- Open: http://localhost:8080/swagger
- Test endpoints directly
- No CORS issues

## Common Error Messages

### "Failed to fetch"
- **Cause**: Network error, CORS issue, or server not running
- **Fix**: Check backend is running, use frontend URL, check CORS config

### "CORS policy: No 'Access-Control-Allow-Origin' header"
- **Cause**: Backend CORS not configured correctly
- **Fix**: Restart backend with updated CORS configuration

### "Network Error" or "ERR_CONNECTION_REFUSED"
- **Cause**: Backend not running or wrong port
- **Fix**: Start backend on port 8080

### "404 Not Found"
- **Cause**: Wrong API endpoint URL
- **Fix**: Use `/api` prefix, e.g., `http://localhost:3000/api/tasks`

## API Endpoints

### Base URLs
- **Frontend (with proxy)**: `http://localhost:3000/api`
- **Backend (direct)**: `http://localhost:8080/api`
- **Swagger UI**: `http://localhost:8080/swagger`

### Example Endpoints
- `GET /api` - API info
- `POST /api/auth/signin` - Sign in
- `GET /api/tasks` - Get tasks
- `POST /api/tasks` - Create task

## Still Having Issues?

1. Check browser console for detailed error messages
2. Check backend logs for request/response details
3. Verify both frontend and backend are running
4. Test with Swagger UI to isolate CORS issues
5. Check network tab in browser dev tools for request details

