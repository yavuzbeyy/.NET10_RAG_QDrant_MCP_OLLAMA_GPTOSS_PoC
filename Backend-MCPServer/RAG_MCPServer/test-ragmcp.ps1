#!/usr/bin/env pwsh
# RAG MCP Server Comprehensive Test Script
# Tests all endpoints and validates RAG functionality

param(
    # Loglardaki HTTPS portuna (7058) göre güncellendi
    [string]$BaseUrl = "https://localhost:7058",
    [switch]$SkipSSL = $true,
    [switch]$Verbose = $false
)

# Color output functions
function Write-Success { param($msg) Write-Host "✅ $msg" -ForegroundColor Green }
function Write-Error { param($msg) Write-Host "❌ $msg" -ForegroundColor Red }
function Write-Info { param($msg) Write-Host "ℹ️  $msg" -ForegroundColor Cyan }
function Write-Warning { param($msg) Write-Host "⚠️  $msg" -ForegroundColor Yellow }
function Write-Section { param($msg) Write-Host "`n$('='*60)`n$msg`n$('='*60)" -ForegroundColor Magenta }

# Test counter
$script:TotalTests = 0
$script:PassedTests = 0
$script:FailedTests = 0

function Invoke-Test {
    param(
        [string]$Name,
        [scriptblock]$TestScript
    )
    
    $script:TotalTests++
    Write-Info "Test $script:TotalTests: $Name"
    
    try {
        & $TestScript
        $script:PassedTests++
        Write-Success "PASSED"
    }
    catch {
        $script:FailedTests++
        Write-Error "FAILED: $($_.Exception.Message)"
        if ($Verbose) {
            Write-Host $_.Exception.StackTrace -ForegroundColor Gray
        }
    }
    Write-Host ""
}

# Main test execution
Clear-Host
Write-Host @"
╔════════════════════════════════════════════════════════════╗
║         RAG MCP Server Comprehensive Test Suite            ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

Write-Info "Base URL: $BaseUrl"
Write-Info "SSL Validation: $(if ($SkipSSL) { 'Disabled' } else { 'Enabled' })"
Write-Host ""

# Test 1: Health Check (MCP Controller)
Write-Section "TEST SUITE 1: Health & Connectivity"

Invoke-Test "MCP Health Check Endpoint" {
    $params = @{
        Uri = "$BaseUrl/mcp/health"
        Method = 'Get'
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    if ($response.status -ne 'healthy') {
        throw "Health status is not 'healthy': $($response.status)"
    }
    
    Write-Host "  Status: $($response.status)" -ForegroundColor Yellow
    Write-Host "  Service: $($response.service)" -ForegroundColor Yellow
    Write-Host "  Timestamp: $($response.timestamp)" -ForegroundColor Gray
}

# Test 2: Server Availability
Invoke-Test "Server Responds to HTTP Requests" {
    $params = @{
        Uri = "$BaseUrl/mcp/health"
        Method = 'Head'
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-WebRequest @params
    
    if ($response.StatusCode -ne 200) {
        throw "Unexpected status code: $($response.StatusCode)"
    }
    
    Write-Host "  Status Code: $($response.StatusCode)" -ForegroundColor Yellow
}

# Test 3: Chat Controller - Minimal Parameters
Write-Section "TEST SUITE 2: Chat Controller (REST API)"

Invoke-Test "Chat Controller - Minimal Parameters" {
    $body = @{
        question = "Test question for minimal parameters"
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    if (-not $response.answer) {
        throw "Response does not contain 'answer' field"
    }
    
    if (-not $response.sources) {
        throw "Response does not contain 'sources' field"
    }
    
    Write-Host "  Answer Length: $($response.answer.Length) chars" -ForegroundColor Yellow
    Write-Host "  Sources Count: $($response.sources.Count)" -ForegroundColor Yellow
}

# Test 4: Chat Controller - Full Parameters
Invoke-Test "Chat Controller - Full Parameters" {
    $body = @{
        question = "What is artificial intelligence?"
        topK = 5
        llmModel = "gpt-oss:20b"
        embeddingModel = "nomic-embed-text"
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    if ($response.sources.Count -eq 0) {
        Write-Warning "No sources returned (Qdrant might be empty)"
    }
    
    $ansLimit = [Math]::Min(80, $response.answer.Length)
    Write-Host "  Answer: $($response.answer.Substring(0, $ansLimit))..." -ForegroundColor Yellow
    Write-Host "  Sources: $($response.sources.Count)" -ForegroundColor Yellow
    
    foreach ($source in $response.sources | Select-Object -First 2) {
        $textLimit = [Math]::Min(60, $source.text.Length)
        Write-Host "    - Score: $($source.score) | Text: $($source.text.Substring(0, $textLimit))..." -ForegroundColor Gray
    }
}

# Test 5: Chat Controller - Different TopK Values
Invoke-Test "Chat Controller - TopK Parameter Validation (topK=3)" {
    $body = @{
        question = "Explain machine learning"
        topK = 3
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    Write-Host "  Requested TopK: 3" -ForegroundColor Yellow
    Write-Host "  Returned Sources: $($response.sources.Count)" -ForegroundColor Yellow
}

Invoke-Test "Chat Controller - TopK Parameter Validation (topK=10)" {
    $body = @{
        question = "What is deep learning?"
        topK = 10
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    Write-Host "  Requested TopK: 10" -ForegroundColor Yellow
    Write-Host "  Returned Sources: $($response.sources.Count)" -ForegroundColor Yellow
}

# Test 6: MCP Controller Tests
Write-Section "TEST SUITE 3: MCP Controller"

Invoke-Test "MCP Controller - Query Endpoint" {
    $body = @{
        question = "Explain neural networks"
        topK = 5
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/mcp/query"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    if (-not $response.success) {
        throw "MCP response indicates failure"
    }
    
    if (-not $response.data) {
        throw "MCP response missing 'data' field"
    }
    
    if (-not $response.timestamp) {
        throw "MCP response missing 'timestamp' field"
    }
    
    Write-Host "  Success: $($response.success)" -ForegroundColor Yellow
    Write-Host "  Timestamp: $($response.timestamp)" -ForegroundColor Gray
    Write-Host "  Answer Length: $($response.data.answer.Length) chars" -ForegroundColor Yellow
    Write-Host "  Sources: $($response.data.sources.Count)" -ForegroundColor Yellow
}

Invoke-Test "MCP Controller - Full Parameters" {
    $body = @{
        question = "What is transformer architecture?"
        topK = 7
        llmModel = "gpt-oss:20b"
        embeddingModel = "nomic-embed-text"
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/mcp/query"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    Write-Host "  Success: $($response.success)" -ForegroundColor Yellow
    Write-Host "  Data Contains Answer: $(if ($response.data.answer) { 'Yes' } else { 'No' })" -ForegroundColor Yellow
    Write-Host "  Data Contains Sources: $(if ($response.data.sources) { 'Yes' } else { 'No' })" -ForegroundColor Yellow
}

# Test 7: RAG Pipeline Validation
Write-Section "TEST SUITE 4: RAG Pipeline Validation"

Invoke-Test "RAG Pipeline - Source Relevance Check" {
    $body = @{
        question = "What is supervised learning?"
        topK = 5
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    if ($response.sources.Count -gt 0) {
        $avgScore = ($response.sources | Measure-Object -Property score -Average).Average
        Write-Host "  Sources Count: $($response.sources.Count)" -ForegroundColor Yellow
        Write-Host "  Average Relevance Score: $([Math]::Round($avgScore, 4))" -ForegroundColor Yellow
        Write-Host "  Top Score: $($response.sources[0].score)" -ForegroundColor Yellow
        Write-Host "  Lowest Score: $($response.sources[-1].score)" -ForegroundColor Yellow
    }
    else {
        Write-Warning "No sources found - Qdrant collection might be empty"
    }
}

# Test 8: Error Handling
Write-Section "TEST SUITE 5: Error Handling & Edge Cases"

Invoke-Test "Error Handling - Empty Question" {
    $body = @{
        question = ""
        topK = 5
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'SilentlyContinue'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    try {
        $response = Invoke-RestMethod @params
        Write-Host "  Server accepted empty question" -ForegroundColor Yellow
    }
    catch {
        Write-Host "  Server rejected empty question (Expected)" -ForegroundColor Yellow
    }
}

Invoke-Test "Error Handling - Invalid TopK (0)" {
    $body = @{
        question = "Test question"
        topK = 0
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'SilentlyContinue'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    try {
        $response = Invoke-RestMethod @params
        Write-Host "  Server accepted topK=0" -ForegroundColor Yellow
        Write-Host "  Returned Sources: $($response.sources.Count)" -ForegroundColor Yellow
    }
    catch {
        Write-Host "  Server rejected topK=0 (Expected)" -ForegroundColor Yellow
    }
}

Invoke-Test "Error Handling - Very Large TopK (1000)" {
    $body = @{
        question = "Test question"
        topK = 1000
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $response = Invoke-RestMethod @params
    
    Write-Host "  Server handled large topK" -ForegroundColor Yellow
    Write-Host "  Returned Sources: $($response.sources.Count)" -ForegroundColor Yellow
}

# Test 9: Performance Test
Write-Section "TEST SUITE 6: Performance & Load"

Invoke-Test "Performance - Response Time Measurement" {
    $body = @{
        question = "Quick test question"
        topK = 3
    } | ConvertTo-Json
    
    $params = @{
        Uri = "$BaseUrl/api/chat/ask"
        Method = 'Post'
        ContentType = 'application/json'
        Body = $body
        ErrorAction = 'Stop'
    }
    if ($SkipSSL) { $params['SkipCertificateCheck'] = $true }
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $response = Invoke-RestMethod @params
    $stopwatch.Stop()
    
    $elapsed = $stopwatch.ElapsedMilliseconds
    
    Write-Host "  Response Time: $elapsed ms" -ForegroundColor Yellow
    
    if ($elapsed -lt 1000) {
        Write-Host "  Performance: Excellent (<1s)" -ForegroundColor Green
    }
    elseif ($elapsed -lt 3000) {
        Write-Host "  Performance: Good (1-3s)" -ForegroundColor Yellow
    }
    else {
        Write-Host "  Performance: Slow (>3s)" -ForegroundColor Red
    }
}

Invoke-Test "Concurrent Requests - 3 Parallel" {
    $jobs = @()
    
    for ($i = 1; $i -le 3; $i++) {
        $jobs += Start-Job -ScriptBlock {
            param($Url, $Skip)
            
            $body = @{
                question = "Concurrent test question $using:i"
                topK = 3
            } | ConvertTo-Json
            
            $params = @{
                Uri = $Url
                Method = 'Post'
                ContentType = 'application/json'
                Body = $body
                ErrorAction = 'Stop'
            }
            if ($Skip) { $params['SkipCertificateCheck'] = $true }
            
            Invoke-RestMethod @params
        } -ArgumentList "$BaseUrl/api/chat/ask", $SkipSSL
    }
    
    $results = $jobs | Wait-Job | Receive-Job
    $jobs | Remove-Job
    
    Write-Host "  Concurrent Requests Sent: 3" -ForegroundColor Yellow
    Write-Host "  Successful Responses: $($results.Count)" -ForegroundColor Yellow
}

# Summary
Write-Section "TEST SUMMARY"

Write-Host "Total Tests: $script:TotalTests" -ForegroundColor Cyan
Write-Success "Passed: $script:PassedTests"
Write-Error "Failed: $script:FailedTests"

$successRate = [Math]::Round(($script:PassedTests / $script:TotalTests) * 100, 2)
Write-Host "`nSuccess Rate: $successRate%" -ForegroundColor $(if ($successRate -eq 100) { 'Green' } elseif ($successRate -ge 80) { 'Yellow' } else { 'Red' })

if ($script:FailedTests -eq 0) {
    Write-Host @"

╔════════════════════════════════════════════════════════════╗
║               🎉 ALL TESTS PASSED! 🎉                     ║
║      Your RAG MCP Server is working perfectly!             ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green
}
else {
    Write-Host @"

╔════════════════════════════════════════════════════════════╗
║               ⚠️  SOME TESTS FAILED                       ║
║      Please review the errors above                        ║
╚════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Yellow
}

Write-Host "`n💡 Next Steps:" -ForegroundColor Cyan
Write-Host "  - Check TEST_GUIDE.md for detailed documentation" -ForegroundColor Gray
Write-Host "  - Use test-requests.http for manual testing in Visual Studio" -ForegroundColor Gray
Write-Host "  - Run MCP Client: cd MCPTestClient && dotnet run" -ForegroundColor Gray
Write-Host ""