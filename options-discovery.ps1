<#
.SYNOPSIS
    API Discovery using HTTP OPTIONS method
    
.DESCRIPTION
    Uses HTTP OPTIONS requests to discover available methods and endpoints.
    Some servers respond with Allow headers showing supported HTTP methods.
    
.PARAMETER BaseUrl
    The base URL of the API to scan
    
.PARAMETER Endpoints
    Array of specific endpoints to test (optional)
    
.PARAMETER Timeout
    Timeout in seconds for each request (default: 5)
    
.EXAMPLE
    .\options-discovery.ps1 -BaseUrl "https://asaljalan-back.onrender.com"
    
.EXAMPLE
    .\options-discovery.ps1 -BaseUrl "https://api.example.com" -Endpoints @("/api", "/users")
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$BaseUrl,
    
    [Parameter(Mandatory=$false)]
    [string[]]$Endpoints = @(),
    
    [Parameter(Mandatory=$false)]
    [int]$Timeout = 5
)

# Remove trailing slash
$BaseUrl = $BaseUrl.TrimEnd('/')

# Default endpoints to test if none provided
if ($Endpoints.Count -eq 0) {
    $Endpoints = @(
        "/",
        "/api",
        "/api/v1",
        "/health",
        "/status",
        "/users",
        "/api/users",
        "/strings",
        "/api/strings",
        "/docs",
        "/api-docs"
    )
}

Write-Host "[OPTIONS] HTTP OPTIONS Discovery Tool" -ForegroundColor Cyan
Write-Host "Target: $BaseUrl" -ForegroundColor Yellow
Write-Host "Testing $($Endpoints.Count) endpoints with OPTIONS method..." -ForegroundColor Yellow
Write-Host ""

$Results = @()

foreach ($endpoint in $Endpoints) {
    $url = "$BaseUrl$endpoint"
    
    try {
        # Try OPTIONS request
        $response = Invoke-WebRequest -Uri $url -Method OPTIONS -TimeoutSec $Timeout -ErrorAction Stop
        
        $allowedMethods = $response.Headers['Allow'] -join ', '
        $accessControlMethods = $response.Headers['Access-Control-Allow-Methods'] -join ', '
        
        $Results += [PSCustomObject]@{
            Endpoint = $endpoint
            StatusCode = $response.StatusCode
            AllowedMethods = $allowedMethods
            CORSMethods = $accessControlMethods
            ContentType = $response.Headers['Content-Type'] -join ', '
            Server = $response.Headers['Server'] -join ', '
        }
        
        Write-Host "[RESPONDED] $endpoint" -ForegroundColor Green
        Write-Host "   Status: $($response.StatusCode)" -ForegroundColor Gray
        
        if ($allowedMethods) {
            Write-Host "   Allowed Methods: $allowedMethods" -ForegroundColor Cyan
        }
        
        if ($accessControlMethods) {
            Write-Host "   CORS Methods: $accessControlMethods" -ForegroundColor Cyan
        }
        
        if ($response.Headers['Server']) {
            Write-Host "   Server: $($response.Headers['Server'] -join ', ')" -ForegroundColor Gray
        }
        
        Write-Host ""
        
    } catch {
        Write-Host "[NO OPTIONS] $endpoint" -ForegroundColor Red
        
        if ($_.Exception.Response) {
            Write-Host "   Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Gray
        }
        
        # Try a regular GET to see if endpoint exists
        try {
            $getResponse = Invoke-WebRequest -Uri $url -Method GET -TimeoutSec $Timeout -ErrorAction Stop
            Write-Host "   [INFO] Endpoint exists (GET works, OPTIONS doesn't)" -ForegroundColor Yellow
        } catch {
            # Endpoint likely doesn't exist
        }
        
        Write-Host ""
    }
}

# Summary
Write-Host "[SUMMARY] OPTIONS Discovery Results" -ForegroundColor Cyan
Write-Host "Endpoints tested: $($Endpoints.Count)" -ForegroundColor White
Write-Host "Responded to OPTIONS: $($Results.Count)" -ForegroundColor Green
Write-Host ""

if ($Results.Count -gt 0) {
    Write-Host "[RESULTS] Endpoints with OPTIONS Support:" -ForegroundColor Green
    $Results | Format-Table -Property Endpoint, StatusCode, AllowedMethods, CORSMethods -AutoSize
    
    # Export results
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $exportFile = "options-discovery-results_$timestamp.json"
    $Results | ConvertTo-Json -Depth 3 | Out-File -FilePath $exportFile -Encoding UTF8
    Write-Host "Results exported to: $exportFile" -ForegroundColor Cyan
} else {
    Write-Host "[NONE] No endpoints support OPTIONS method" -ForegroundColor Red
    Write-Host "This is common - many APIs don't implement OPTIONS properly" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[MANUAL] Testing Commands:" -ForegroundColor Cyan
Write-Host "# Test OPTIONS manually with curl:" -ForegroundColor Gray
foreach ($endpoint in $Endpoints[0..4]) {  # Show first 5 examples
    Write-Host "curl -X OPTIONS $BaseUrl$endpoint -v" -ForegroundColor White
}
Write-Host "# The -v flag shows response headers including Allow header" -ForegroundColor Gray
Write-Host ""
Write-Host "# Test with Invoke-WebRequest:" -ForegroundColor Gray
Write-Host "Invoke-WebRequest -Uri '$BaseUrl/api' -Method OPTIONS" -ForegroundColor White
Write-Host "# Check the Headers property in the response" -ForegroundColor Gray