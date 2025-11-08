# PowerShell script to test authentication and API calls
# Usage: .\test_auth.ps1

$baseUrl = "http://localhost:8080/api"

Write-Host "=== Flask React Assessment - Authentication Test ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Get credentials
Write-Host "Step 1: Enter your credentials" -ForegroundColor Yellow
$email = Read-Host "Email"
$password = Read-Host "Password" -AsSecureString
$plainPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
)

Write-Host ""
Write-Host "Step 2: Logging in..." -ForegroundColor Yellow

# Step 2: Login
$loginBody = @{
    email = $email
    password = $plainPassword
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/auth/signin" `
        -Method Post `
        -ContentType "application/json" `
        -Body $loginBody `
        -ErrorAction Stop
    
    $accessToken = $loginResponse.session.access_token
    $accountId = $loginResponse.user.id
    
    Write-Host "✓ Login successful!" -ForegroundColor Green
    Write-Host "  Account ID: $accountId" -ForegroundColor Gray
    Write-Host "  Token: $($accessToken.Substring(0, 50))..." -ForegroundColor Gray
    Write-Host ""
    
    # Step 3: Test API call
    Write-Host "Step 3: Testing API call with token..." -ForegroundColor Yellow
    
    $headers = @{
        "Authorization" = "Bearer $accessToken"
        "Content-Type" = "application/json"
    }
    
    $taskBody = @{
        title = "Test Task from PowerShell"
        description = "Testing authentication"
    } | ConvertTo-Json
    
    try {
        $taskResponse = Invoke-RestMethod -Uri "$baseUrl/accounts/$accountId/tasks" `
            -Method Post `
            -Headers $headers `
            -Body $taskBody `
            -ErrorAction Stop
        
        Write-Host "✓ Task created successfully!" -ForegroundColor Green
        Write-Host "  Task ID: $($taskResponse.id)" -ForegroundColor Gray
        Write-Host ""
        Write-Host "=== Summary ===" -ForegroundColor Cyan
        Write-Host "Access Token: $accessToken" -ForegroundColor White
        Write-Host "Account ID: $accountId" -ForegroundColor White
        Write-Host ""
        Write-Host "Use these values in Swagger UI:" -ForegroundColor Yellow
        Write-Host "1. Click 'Authorize' button" -ForegroundColor White
        Write-Host "2. Paste this token (without 'Bearer '): $accessToken" -ForegroundColor White
        Write-Host "3. Click 'Authorize' then 'Close'" -ForegroundColor White
        Write-Host "4. Use Account ID: $accountId" -ForegroundColor White
        
    } catch {
        Write-Host "✗ Task creation failed!" -ForegroundColor Red
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        if ($_.ErrorDetails.Message) {
            Write-Host "  Details: $($_.ErrorDetails.Message)" -ForegroundColor Red
        }
        Write-Host ""
        Write-Host "But your token is valid! Use it in Swagger:" -ForegroundColor Yellow
        Write-Host "  Token: $accessToken" -ForegroundColor White
        Write-Host "  Account ID: $accountId" -ForegroundColor White
    }
    
} catch {
    Write-Host "✗ Login failed!" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        Write-Host "  Details: $($_.ErrorDetails.Message)" -ForegroundColor Red
    }
}


