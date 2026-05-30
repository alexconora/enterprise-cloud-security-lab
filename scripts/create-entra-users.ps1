# Create Entra ID Users via Microsoft Graph API
# This script demonstrates user creation automation

param(
    [string]$TenantId = "your-tenant-id",
    [string]$ClientId = "your-client-id",
    [string]$ClientSecret = "your-client-secret"
)

# Authentication to Microsoft Graph
$AuthUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
$Body = @{
    grant_type    = "client_credentials"
    client_id     = $ClientId
    client_secret = $ClientSecret
    scope         = "https://graph.microsoft.com/.default"
}

$Response = Invoke-RestMethod -Uri $AuthUrl -Method POST -Body $Body
$AccessToken = $Response.access_token

# Function to create a user
function New-EntraUser {
    param(
        [string]$DisplayName,
        [string]$UserPrincipalName
    )
    
    $UserBody = @{
        accountEnabled    = $true
        displayName       = $DisplayName
        userPrincipalName = $UserPrincipalName
        mailNickname      = ($UserPrincipalName -split "@")[0]
        passwordProfile   = @{
            forceChangePasswordNextSignIn = $true
            password                      = "TempPassword123!@#"
        }
    } | ConvertTo-Json
    
    $Headers = @{
        Authorization = "Bearer $AccessToken"
        "Content-Type" = "application/json"
    }
    
    $Uri = "https://graph.microsoft.com/v1.0/users"
    Invoke-RestMethod -Uri $Uri -Method POST -Headers $Headers -Body $UserBody
}

# Create test users
$Users = @(
    @{ DisplayName = "Test User 1"; UserPrincipalName = "testuser1@yourdomain.onmicrosoft.com" },
    @{ DisplayName = "Test User 2"; UserPrincipalName = "testuser2@yourdomain.onmicrosoft.com" },
    @{ DisplayName = "Test User 3"; UserPrincipalName = "testuser3@yourdomain.onmicrosoft.com" },
    @{ DisplayName = "Test User 4"; UserPrincipalName = "testuser4@yourdomain.onmicrosoft.com" },
    @{ DisplayName = "Test User 5"; UserPrincipalName = "testuser5@yourdomain.onmicrosoft.com" }
)

foreach ($User in $Users) {
    Write-Host "Creating user: $($User.DisplayName)"
    New-EntraUser -DisplayName $User.DisplayName -UserPrincipalName $User.UserPrincipalName
    Write-Host "User created successfully"
}

Write-Host "All users created"
