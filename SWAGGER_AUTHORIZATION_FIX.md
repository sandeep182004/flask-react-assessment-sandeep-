# Fixing "Authorization header is missing" Error in Swagger

## The Problem
When testing API endpoints in Swagger UI, you're getting:
```
401 Unauthorized
{
  "code": "ACCESS_TOKEN_ERR_03",
  "message": "Authorization header is missing."
}
```

## The Solution

### Step 1: Get Your Access Token

1. **In Swagger UI**, find the **Authentication** section
2. Use `POST /auth/signin` endpoint
3. Enter your credentials:
   ```json
   {
     "email": "your-email@example.com",
     "password": "your-password"
   }
   ```
4. Click **"Try it out"** then **"Execute"**
5. **Copy the `access_token`** from the response:
   ```json
   {
     "user": {
       "id": "your-account-id-here"
     },
     "session": {
       "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."  // COPY THIS
     }
   }
   ```

### Step 2: Authorize in Swagger

1. **Look for the "Authorize" button** at the top right of Swagger UI
   - It's usually a padlock icon 🔒 or says "Authorize"
   - If you don't see it, scroll to the top of the page

2. **Click the "Authorize" button**

3. **In the "Value" field**, paste your access token:
   - ✅ **CORRECT**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (just the token)
   - ❌ **WRONG**: `Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (don't add "Bearer")

4. **Click "Authorize"** button
   - You should see a checkmark ✅ next to "Bearer"

5. **Click "Close"**

### Step 3: Test Your API

1. Now try your API call again (e.g., `POST /accounts/{account_id}/tasks`)
2. The Authorization header should now be automatically included
3. You should see `Authorization: Bearer <your-token>` in the curl command

## Visual Guide

```
┌─────────────────────────────────────────┐
│  Swagger UI                             │
│                                         │
│  [🔒 Authorize]  ← Click this button!  │
│                                         │
└─────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────┐
│  Available authorizations               │
│                                         │
│  Bearer (apiKey)                        │
│  ┌─────────────────────────────────┐   │
│  │ Value: [paste token here]       │   │
│  │                                 │   │
│  │ [Authorize] [Close]             │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

## Common Issues

### Issue 1: "Authorize" button not visible
- **Solution**: Scroll to the very top of the Swagger UI page
- The button is usually in the top-right corner

### Issue 2: Token not being sent
- **Solution**: Make sure you clicked "Authorize" and then "Close"
- Refresh the page and try authorizing again
- Check that you see a ✅ checkmark next to "Bearer"

### Issue 3: Still getting 401 error
- **Solution**: 
  1. Verify your token is valid (not expired)
  2. Get a fresh token by logging in again
  3. Make sure you're using the correct account_id (from `user.id` in signin response)

### Issue 4: "Invalid token signature" error
- **Solution**: 
  1. Make sure you're using the token from `/auth/signin` endpoint
  2. Verify your Supabase JWT secret is correct in `config/development.yml`
  3. The token should start with `eyJ` (base64 encoded)

## Quick Test

1. **Login**: `POST /auth/signin` → Copy `access_token` and `user.id`
2. **Authorize**: Click 🔒 Authorize → Paste token → Authorize → Close
3. **Create Task**: `POST /accounts/{user.id}/tasks` → Should work!
4. **Create Comment**: `POST /accounts/{user.id}/tasks/{task_id}/comments` → Should work!

## Alternative: Use curl with Authorization Header

If Swagger UI authorization doesn't work, you can test manually with curl:

```bash
# 1. Get token (replace with your credentials)
curl -X POST "http://localhost:8080/api/auth/signin" \
  -H "Content-Type: application/json" \
  -d '{"email": "your-email@example.com", "password": "your-password"}'

# 2. Use the token from step 1
curl -X POST "http://localhost:8080/api/accounts/YOUR_ACCOUNT_ID/tasks" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN_HERE" \
  -d '{"title": "Test Task", "description": "Test Description"}'
```

## Still Having Issues?

1. **Check backend logs** for detailed error messages
2. **Verify Supabase configuration** in `config/development.yml`
3. **Try using the frontend UI** instead of Swagger (it handles authentication automatically)
4. **Restart the backend server** to ensure all changes are applied



