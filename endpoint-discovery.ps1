<#
.SYNOPSIS
    API Endpoint Discovery Tool - Brute Force Method
    
.DESCRIPTION
    This script attempts to discover API endpoints by testing common patterns.
    Works on any web service without requiring source code access.
    
.PARAMETER BaseUrl
    The base URL of the API to scan (e.g., https://api.example.com)
    
.PARAMETER Timeout
    Timeout in seconds for each request (default: 5)
    
.PARAMETER ShowDetails
    Show detailed output including failed attempts
    
.EXAMPLE
    .\endpoint-discovery.ps1 -BaseUrl "https://asaljalan-back.onrender.com"
    
.EXAMPLE
    .\endpoint-discovery.ps1 -BaseUrl "https://api.example.com" -Timeout 3 -ShowDetails
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$BaseUrl,
    
    [Parameter(Mandatory=$false)]
    [int]$Timeout = 5,
    
    [Parameter(Mandatory=$false)]
    [switch]$ShowDetails
)

# Remove trailing slash from base URL
$BaseUrl = $BaseUrl.TrimEnd('/')

# Comprehensive list of common API endpoint patterns
$CommonEndpoints = @(
    # Root and health checks
    "/",
    "/health", "/status", "/ping", "/alive", "/ready",
    "/heartbeat", "/check", "/info", "/version",
    
    # API roots
    "/api", "/api/v1", "/api/v2", "/api/v3",
    "/v1", "/v2", "/v3",
    
    # API health endpoints
    "/api/health", "/api/status", "/api/ping",
    "/api/v1/health", "/api/v1/status",
    
    # Documentation endpoints
    "/docs", "/api-docs", "/swagger", "/openapi",
    "/api/docs", "/api/swagger", "/api/openapi",
    "/swagger-ui", "/redoc", "/documentation",
    
    # Discovery endpoints
    "/endpoints", "/api/endpoints", "/routes", "/api/routes",
    
    # Authentication endpoints
    "/auth", "/login", "/logout", "/register", "/signin", "/signup",
    "/api/auth", "/api/login", "/api/register",
    "/oauth", "/token", "/refresh",
    
    # User management
    "/users", "/user", "/profile", "/account",
    "/api/users", "/api/user", "/api/profile",
    
    # Common resources
    "/data", "/items", "/posts", "/products", "/services",
    "/api/data", "/api/items", "/api/posts",
    "/strings", "/api/strings",
    
    # Admin endpoints
    "/admin", "/dashboard", "/panel",
    "/api/admin", "/management",
    
    # File operations
    "/files", "/upload", "/download", "/media",
    "/api/files", "/api/upload",
    
    # Search and filtering
    "/search", "/filter", "/query",
    "/api/search", "/api/filter",
    
    # Configuration
    "/config", "/settings", "/options",
    "/api/config", "/api/settings"
)

Write-Host "[SCAN] API Endpoint Discovery Tool" -ForegroundColor Cyan
Write-Host "Target: $BaseUrl" -ForegroundColor White
Write-Host "Testing $($CommonEndpoints.Count) common endpoint patterns..." -ForegroundColor Yellow
Write-Host ""

$FoundEndpoints = @()
$TestCount = 0

foreach ($endpoint in $CommonEndpoints) {
    $TestCount++
    $FullUrl = "$BaseUrl$endpoint"
    
    try {
        $Response = Invoke-WebRequest -Uri $FullUrl -Method GET -TimeoutSec $Timeout -ErrorAction Stop
        
        $EndpointInfo = [PSCustomObject]@{
            Endpoint = $endpoint
            StatusCode = $Response.StatusCode
            StatusDescription = $Response.StatusDescription
            ContentLength = $Response.Content.Length
            ContentType = $Response.Headers['Content-Type']
            Server = $Response.Headers['Server']
            Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        }
        
        $FoundEndpoints += $EndpointInfo
        
        Write-Host "[FOUND] $endpoint" -ForegroundColor Green
        Write-Host "   Status: $($Response.StatusCode) $($Response.StatusDescription)" -ForegroundColor White
        if ($Response.Headers['Content-Type']) {
            Write-Host "   Content-Type: $($Response.Headers['Content-Type'])" -ForegroundColor Gray
        }
        Write-Host ""
        
    } catch {
        if ($_.Exception.Response.StatusCode -eq 'NotFound') {
            if ($ShowDetails) {
                Write-Host "[404] $endpoint" -ForegroundColor DarkGray
            }
        } elseif ($_.Exception.Response.StatusCode) {
            Write-Host "[ERROR] $endpoint - Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
        } else {
            if ($ShowDetails) {
                Write-Host "[ERROR] $endpoint - $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
    
    # Progress indicator
    if ($TestCount % 10 -eq 0) {
        Write-Host "[PROGRESS] Tested $TestCount/$($CommonEndpoints.Count) endpoints..." -ForegroundColor Yellow
    }
}

Write-Host "[SUMMARY] Endpoint Discovery Results" -ForegroundColor Cyan
Write-Host "Endpoints tested: $($CommonEndpoints.Count)" -ForegroundColor White
Write-Host "Endpoints found: $($FoundEndpoints.Count)" -ForegroundColor Green
Write-Host ""

if ($FoundEndpoints.Count -gt 0) {
    Write-Host "[RESULTS] Found Endpoints:" -ForegroundColor Green
    Write-Host ""
    
    $FoundEndpoints | Format-Table -Property Endpoint, StatusCode, StatusDescription, ContentLength, ContentType -AutoSize
    
    # Export results to JSON
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $OutputFile = "endpoint-discovery-results_$Timestamp.json"
    $FoundEndpoints | ConvertTo-Json -Depth 3 | Out-File -FilePath $OutputFile -Encoding UTF8
    
    Write-Host "Results exported to: $OutputFile" -ForegroundColor Cyan
} else {
    Write-Host "[NO RESULTS] No accessible endpoints found with GET method" -ForegroundColor Yellow
    Write-Host "This could mean:" -ForegroundColor Gray
    Write-Host "- Endpoints require authentication" -ForegroundColor Gray
    Write-Host "- Different HTTP methods are required (POST, PUT, etc.)" -ForegroundColor Gray
    Write-Host "- Endpoints use different URL patterns" -ForegroundColor Gray
}

Write-Host ""
Write-Host "[MANUAL] Testing Commands:" -ForegroundColor Cyan
Write-Host "# Test specific endpoints manually:" -ForegroundColor Gray
Write-Host "curl -X GET $BaseUrl/api -v" -ForegroundColor White
Write-Host "curl -X GET $BaseUrl/health -v" -ForegroundColor White
Write-Host "Invoke-WebRequest -Uri '$BaseUrl/api' -Method GET" -ForegroundColor White