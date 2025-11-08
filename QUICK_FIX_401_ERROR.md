# Quick Fix for 401 Unauthorized Error

## The Problem
You're getting `401 UNAUTHORIZED` with error code `ACCESS_TOKEN_ERR_04: Invalid authorization header format.`

This happens when the Authorization header is not in the correct format.

## Solution: Step-by-Step

### Step 1: Get Your Access Token

1. **Open Swagger UI**: http://localhost:8080/swagger
2. **Find the Authentication section**
3. **Click on `POST /auth/signin`**
4. **Click "Try it out"**
5. **Enter your credentials**:
   ```json
   {
     "email": "your-email@example.com",
     "password": "your-password"
   }
   ```
6. **Click "Execute"**
7. **Copy the `access_token`** from the response (it's inside `session.access_token`)

### Step 2: Authorize in Swagger

1. **Click the green "Authorize" button** at the top right of Swagger UI
2. **In the "Value" field, paste ONLY the token** (without "Bearer " prefix)
   - ✅ **Correct**: `eyJhbGciOiJIUzI1NiIsImtpZCI6I1c0Q0FtTURzd0FUZ2h1NzAiLCJ0eXAiOiJKV1QifQ...`
   - ❌ **Wrong**: `Bearer eyJhbGciOiJIUzI1NiIsImtpZCI6I1c0Q0FtTURzd0FUZ2h1NzAiLCJ0eXAiOiJKV1QifQ...`
3. **Click "Authorize"**
4. **Click "Close"**

### Step 3: Get Your Account ID

Your `account_id` is the `id` field from the login response (same as the `sub` field in the JWT token).

1. From the signin response, copy the `user.id` value
2. Or decode your JWT token at https://jwt.io to see the `sub` field

### Step 4: Test the API

1. **Try creating a task**: `POST /api/accounts/{account_id}/tasks`
2. **Use the account_id from Step 3**
3. **Enter the request body**:
   ```json
   {
     "title": "Test Task",
     "description": "Testing the API"
   }
   ```
4. **Click "Execute"**

## Common Mistakes

### ❌ Wrong: Missing "Bearer " prefix in manual curl
```bash
curl -H "Authorization: eyJhbGciOiJIUzI1NiIs..."  # WRONG!
```

### ✅ Correct: Include "Bearer " prefix in manual curl
```bash
curl -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIs..."  # CORRECT!
```

### ✅ Correct: In Swagger UI, paste token WITHOUT "Bearer "
- Swagger automatically adds "Bearer " prefix when you authorize
- Just paste the token: `eyJhbGciOiJIUzI1NiIs...`

## If You're Still Getting 401

1. **Check if token is expired**: Get a fresh token by logging in again
2. **Verify account_id matches**: The account_id in the URL must match the `sub` field in your JWT token
3. **Check backend logs**: Look for "Token verification failed" messages
4. **Verify Supabase config**: Make sure your Supabase credentials are correct in `config/development.yml`

## Quick Test

Run this in your browser console (after logging in via frontend):
```javascript
// Get token from localStorage
const token = localStorage.getItem('sb-<your-project-ref>-auth-token');
console.log('Token:', token);
```

Then use that token in Swagger's Authorize button.


