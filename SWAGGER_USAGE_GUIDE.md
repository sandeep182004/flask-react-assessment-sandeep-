# Swagger API Usage Guide

## Understanding Account ID and Task ID

### Account ID (`account_id`)
- **What it is**: Your Supabase user ID
- **Where to find it**: 
  1. **From Supabase Dashboard**: Go to Authentication > Users, find your user, and copy the UUID
  2. **From JWT Token**: After logging in, decode your JWT token and look for the `sub` field (subject)
  3. **From Frontend**: In the browser console after logging in, run:
     ```javascript
     // After logging in through the frontend
     // The account_id is your Supabase user ID
     // Check the browser's localStorage or session
     ```
  4. **From Login Response**: After successful login via `/auth/signin`, the response contains user data with the ID

### Task ID (`task_id`)
- **What it is**: The unique identifier of a task
- **How to get it**:
  1. **Create a task first**: Use the `POST /api/accounts/{account_id}/tasks` endpoint
  2. **From the response**: After creating a task, the response will contain an `id` field - that's your task_id
  3. **List tasks**: Use `GET /api/accounts/{account_id}/tasks` to see all your tasks and their IDs
  4. **From Frontend**: Create a task in the frontend UI, then check the browser's network tab to see the task ID in the response

## Getting an Access Token

### Option 1: Using the Frontend (Easiest)
1. Log in through the frontend application (http://localhost:3000)
2. Open browser Developer Tools (F12)
3. Go to the **Console** tab
4. Run:
   ```javascript
   // Get Supabase session
   const supabase = window.supabase || (await import('@supabase/supabase-js')).createClient(
     'YOUR_SUPABASE_URL',
     'YOUR_SUPABASE_ANON_KEY'
   );
   const { data: { session } } = await supabase.auth.getSession();
   console.log('Access Token:', session?.access_token);
   ```

### Option 2: Using Supabase Auth Endpoint
1. Use the `/auth/signin` endpoint in Swagger to log in
2. Copy the `access_token` from the response
3. Use this token in the "Authorize" button

### Option 3: From Browser LocalStorage
1. Log in through the frontend
2. Open Developer Tools (F12)
3. Go to **Application** tab (Chrome) or **Storage** tab (Firefox)
4. Navigate to **Local Storage** > `http://localhost:3000`
5. Look for keys like `sb-<project-ref>-auth-token` or similar
6. Copy the access token value

## Using Swagger UI with Authentication

### Step 1: Get Your Access Token
Follow one of the methods above to get your access token.

### Step 2: Authorize in Swagger
1. Open Swagger UI: http://localhost:8080/swagger
2. Click the **"Authorize"** button at the top right
3. In the "Value" field, enter your access token in one of these formats:
   - **Format 1 (Recommended)**: Just the token itself (Swagger will add "Bearer " automatically)
   - **Format 2**: `Bearer <your-token-here>`
4. Click **"Authorize"**
5. Click **"Close"**

### Step 3: Get Your Account ID
1. After authorizing, test with `GET /api/accounts/{account_id}/tasks`
2. Try using the account_id from your JWT token (the `sub` field)
3. Or decode your JWT token at https://jwt.io to see the `sub` field

### Step 4: Create a Task (to get Task ID)
1. Use `POST /api/accounts/{account_id}/tasks`
2. Enter your `account_id` in the path
3. In the request body, enter:
   ```json
   {
     "title": "My Test Task",
     "description": "This is a test task"
   }
   ```
4. Click **"Try it out"**
5. Copy the `id` from the response - that's your `task_id`

### Step 5: Create a Comment
1. Use `POST /api/accounts/{account_id}/tasks/{task_id}/comments`
2. Enter your `account_id` and `task_id` from previous steps
3. In the request body, enter:
   ```json
   {
     "content": "This is a test comment"
   }
   ```
4. Click **"Try it out"**

## Troubleshooting Authorization Errors

### Error: "Unable to authorize" or "401 Unauthorized"

**Possible causes:**
1. **Token format is wrong**: Make sure you're entering just the token (not "Bearer Token" - Swagger adds "Bearer " automatically)
2. **Token is expired**: Get a fresh token by logging in again
3. **Token is invalid**: Verify the token is from Supabase and matches your project
4. **Wrong account_id**: The account_id in the URL must match the `sub` field in your JWT token

**Solutions:**
1. **Check token format**:
   - ❌ Wrong: `Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
   - ✅ Correct: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (just the token)

2. **Verify token is valid**:
   - Go to https://jwt.io
   - Paste your token
   - Check that it decodes correctly
   - Verify the `sub` field matches your account_id

3. **Get a new token**:
   - Log out and log in again
   - Get a fresh access token
   - Try authorizing again

4. **Check backend logs**:
   - Look at the backend console for error messages
   - Check for "Token verification failed" messages
   - Verify the JWT secret in config matches your Supabase project

## Quick Test Flow

1. **Login**: `POST /auth/signin` with email/password → Get `access_token`
2. **Authorize**: Click "Authorize" button → Paste `access_token` → Authorize
3. **Get Account ID**: Decode JWT token at jwt.io → Find `sub` field (that's your account_id)
4. **Create Task**: `POST /accounts/{account_id}/tasks` → Get `task_id` from response
5. **Create Comment**: `POST /accounts/{account_id}/tasks/{task_id}/comments` → Success!

## Example Values

- **Account ID format**: `550e8400-e29b-41d4-a716-446655440000` (UUID)
- **Task ID format**: `123e4567-e89b-12d3-a456-426614174000` (UUID)
- **Access Token format**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`

## Need Help?

If you're still having issues:
1. Check the backend logs for detailed error messages
2. Verify your Supabase configuration in `config/development.yml`
3. Make sure the JWT secret matches your Supabase project settings
4. Try using the frontend UI to create tasks/comments instead of Swagger

