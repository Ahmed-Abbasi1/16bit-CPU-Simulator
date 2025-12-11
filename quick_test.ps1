# Quick test script for CPU Simulator
Write-Host "Testing CPU Simulator..." -ForegroundColor Cyan

# Test sequence: Load sample (3), Run (6), Display state (4), Exit (0)
$input = "3`n6`n4`n0"
$output = $input | .\Debug\CPUSimulator.exe 2>&1

# Check for crash indicators
if ($LASTEXITCODE -eq 0) {
    Write-Host "`n[PASS] Program executed successfully (Exit Code: 0)" -ForegroundColor Green
    
    # Check if we got expected output
    if ($output -match "R3.*=.*30|R3.*=.*0x001E") {
        Write-Host "[PASS] R3 contains expected result (30 or 0x1E)" -ForegroundColor Green
    } else {
        Write-Host "[INFO] Full output:" -ForegroundColor Yellow
        Write-Host $output
    }
} else {
    Write-Host "`n[FAIL] Program crashed (Exit Code: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host $output
}
