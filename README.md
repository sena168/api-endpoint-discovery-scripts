# API Endpoint Discovery Tools

A collection of PowerShell scripts for discovering API endpoints on web services without requiring source code access or prior knowledge of the API structure.

## 🎯 Purpose

These tools help developers, security researchers, and API testers discover available endpoints on web services using two different approaches:

1. **Brute Force Discovery** - Tests common endpoint patterns
2. **HTTP OPTIONS Discovery** - Uses the OPTIONS method to check endpoint capabilities

## 📋 Requirements

### System Requirements
- **Windows PowerShell 5.1+** or **PowerShell Core 6.0+**
- **Internet connection** for testing remote APIs
- **Windows 10/11** or **Windows Server 2016+**

### Dependencies
- **Built-in PowerShell cmdlets only** - No external modules required
- Uses `Invoke-WebRequest` (available in all modern PowerShell versions)
- Uses `ConvertTo-Json` for result export

### Optional Tools (for manual testing)
- **curl** - For manual endpoint verification
- **Postman** or similar API testing tools

## 🛠️ Scripts Overview

### 1. endpoint-discovery.ps1
**Brute Force API Endpoint Discovery**

- Tests 86+ common API endpoint patterns
- Uses GET requests to discover accessible endpoints
- Exports results to JSON format
- Shows detailed response information (status codes, content types, etc.)

### 2. options-discovery.ps1
**HTTP OPTIONS Method Discovery**

- Uses HTTP OPTIONS requests to check endpoint capabilities
- Discovers CORS-enabled endpoints
- Shows supported HTTP methods for each endpoint
- More elegant and less intrusive than brute force

## 🚀 Usage

### Basic Usage

```powershell
# Brute force discovery
.\endpoint-discovery.ps1 -BaseUrl "https://api.example.com"

# OPTIONS method discovery
.\options-discovery.ps1 -BaseUrl "https://api.example.com"
```

### Advanced Usage

```powershell
# Brute force with detailed output and custom timeout
.\endpoint-discovery.ps1 -BaseUrl "https://api.example.com" -ShowDetails -Timeout 10

# OPTIONS discovery with custom timeout
.\options-discovery.ps1 -BaseUrl "https://api.example.com" -Timeout 8
```

### Parameters

#### endpoint-discovery.ps1
- `BaseUrl` (Required) - The base URL of the API to scan
- `Timeout` (Optional) - Request timeout in seconds (default: 5)
- `ShowDetails` (Optional) - Show detailed output including failed attempts

#### options-discovery.ps1
- `BaseUrl` (Required) - The base URL of the API to scan
- `Timeout` (Optional) - Request timeout in seconds (default: 5)

## 📊 Output

### Console Output
Both scripts provide real-time feedback:
- **[SCAN]** - Script initialization
- **[FOUND]** - Discovered endpoints
- **[PROGRESS]** - Testing progress
- **[SUMMARY]** - Final results
- **[MANUAL]** - Manual testing commands

### JSON Export
Results are automatically exported to timestamped JSON files:
- `endpoint-discovery-results_YYYYMMDD_HHMMSS.json`
- `options-discovery-results_YYYYMMDD_HHMMSS.json`

### Sample Output Structure
```json
[
  {
    "Endpoint": "/health",
    "StatusCode": 200,
    "StatusDescription": "OK",
    "ContentLength": 54,
    "ContentType": "application/json; charset=utf-8",
    "Server": "nginx",
    "Timestamp": "2024-01-15 14:30:22"
  }
]
```

## 🎯 Use Cases

### Security Testing
- **API Surface Discovery** - Find all accessible endpoints
- **Penetration Testing** - Identify potential attack vectors
- **Security Audits** - Verify endpoint exposure

### Development
- **API Documentation** - Discover undocumented endpoints
- **Integration Testing** - Verify API availability
- **Debugging** - Check endpoint accessibility

### DevOps
- **Health Monitoring** - Verify service endpoints
- **Load Balancer Testing** - Check endpoint routing
- **Deployment Verification** - Confirm API deployment

## 🔍 Endpoint Patterns Tested

The brute force script tests these common patterns:

### Health & Status
- `/health`, `/status`, `/ping`, `/alive`, `/ready`
- `/heartbeat`, `/check`, `/info`, `/version`

### API Roots
- `/api`, `/api/v1`, `/api/v2`, `/api/v3`
- `/v1`, `/v2`, `/v3`

### Documentation
- `/docs`, `/api-docs`, `/swagger`, `/openapi`
- `/swagger-ui`, `/redoc`, `/documentation`

### Authentication
- `/auth`, `/login`, `/logout`, `/register`
- `/oauth`, `/token`, `/refresh`

### Resources
- `/users`, `/data`, `/items`, `/posts`
- `/files`, `/upload`, `/download`
- `/search`, `/config`, `/settings`

## ⚠️ Important Notes

### Rate Limiting
- Scripts include built-in delays to avoid overwhelming servers
- Adjust timeout values based on target server response times
- Consider rate limiting when testing production APIs

### Permissions
- Ensure you have permission to test the target API
- Some endpoints may require authentication
- Respect robots.txt and API terms of service

### CORS Considerations
- OPTIONS method works best with CORS-enabled APIs
- Some servers may block OPTIONS requests
- Brute force method works regardless of CORS settings

## 🐛 Troubleshooting

### Common Issues

**"Parameter 'Verbose' defined multiple times"**
- Use `-ShowDetails` instead of `-Verbose`
- PowerShell has a built-in `$Verbose` parameter

**"Connection timeout"**
- Increase timeout value: `-Timeout 10`
- Check network connectivity
- Verify the base URL is correct

**"No endpoints found"**
- Try the OPTIONS discovery method
- Check if authentication is required
- Verify the API is accessible

### Debug Mode
```powershell
# Enable detailed output
.\endpoint-discovery.ps1 -BaseUrl "https://api.example.com" -ShowDetails

# Test single endpoint manually
Invoke-WebRequest -Uri "https://api.example.com/health" -Method GET -Verbose
```

## 📝 Examples

### Example 1: Basic API Discovery
```powershell
.\endpoint-discovery.ps1 -BaseUrl "https://jsonplaceholder.typicode.com"
```

### Example 2: Internal API Testing
```powershell
.\options-discovery.ps1 -BaseUrl "http://localhost:3000"
```

### Example 3: Production API with Authentication
```powershell
# Note: These scripts test public endpoints only
# For authenticated endpoints, modify the scripts to include headers
.\endpoint-discovery.ps1 -BaseUrl "https://api.production.com" -Timeout 10
```

## 🤝 Contributing

Feel free to:
- Add more common endpoint patterns
- Improve error handling
- Add support for authentication headers
- Enhance output formatting

## 📄 License

These scripts are provided as-is for educational and testing purposes. Use responsibly and ensure you have permission to test target APIs.

---

**Created for API discovery and testing workflows**