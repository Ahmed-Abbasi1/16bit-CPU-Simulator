# CPU Simulator Comprehensive Test Script

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CPU SIMULATOR - COMPREHENSIVE TEST" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Build verification
Write-Host "[TEST 1] Checking executable..." -ForegroundColor Yellow
if (Test-Path ".\Debug\CPUSimulator.exe") {
    Write-Host "  [PASS] Executable exists" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] Executable not found!" -ForegroundColor Red
    exit 1
}

# Test 2: Check test files
Write-Host "`n[TEST 2] Checking test files..." -ForegroundColor Yellow
if (Test-Path "test_program.asm") {
    Write-Host "  [PASS] test_program.asm exists" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] test_program.asm not found!" -ForegroundColor Red
}

if (Test-Path "simple_test.asm") {
    Write-Host "  [PASS] simple_test.asm exists" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] simple_test.asm not found!" -ForegroundColor Red
}

# Test 3: Check assembly modules
Write-Host "`n[TEST 3] Checking assembly modules..." -ForegroundColor Yellow
$asmFiles = @(
    "src\asm\cpu_core.asm",
    "src\asm\menu.asm",
    "src\asm\registers_display.asm",
    "src\asm\flags_display.asm",
    "src\asm\memory_display.asm"
)

foreach ($file in $asmFiles) {
    if (Test-Path $file) {
        Write-Host "  [PASS] $file" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] $file missing!" -ForegroundColor Red
    }
}

# Test 4: Check C++ modules
Write-Host "`n[TEST 4] Checking C++ modules..." -ForegroundColor Yellow
$cppFiles = @(
    "src\main_asm.cpp",
    "src\parser\parser.cpp",
    "src\parser\encoder.cpp"
)

foreach ($file in $cppFiles) {
    if (Test-Path $file) {
        Write-Host "  [PASS] $file" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] $file missing!" -ForegroundColor Red
    }
}

# Test 5: Line count verification
Write-Host "`n[TEST 5] Code metrics..." -ForegroundColor Yellow
$asmLines = 0
foreach ($file in $asmFiles) {
    if (Test-Path $file) {
        $lines = (Get-Content $file).Count
        $asmLines += $lines
        Write-Host "  $file : $lines lines" -ForegroundColor Cyan
    }
}

$cppLines = 0
foreach ($file in $cppFiles) {
    if (Test-Path $file) {
        $lines = (Get-Content $file).Count
        $cppLines += $lines
        Write-Host "  $file : $lines lines" -ForegroundColor Cyan
    }
}

$totalLines = $asmLines + $cppLines
$asmPercent = [math]::Round(($asmLines / $totalLines) * 100, 1)
$cppPercent = [math]::Round(($cppLines / $totalLines) * 100, 1)

Write-Host "`n  TOTALS:" -ForegroundColor White
Write-Host "    Assembly: $asmLines lines ($asmPercent%)" -ForegroundColor Yellow
Write-Host "    C++:      $cppLines lines ($cppPercent%)" -ForegroundColor Yellow
Write-Host "    Total:    $totalLines lines" -ForegroundColor Yellow

if ($asmPercent -ge 80) {
    Write-Host "  [PASS] Assembly is $asmPercent% of codebase (target: >= 80%)" -ForegroundColor Green
} else {
    Write-Host "  [WARN] Assembly is only $asmPercent% (target: >= 80%)" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "INTERACTIVE TEST INSTRUCTIONS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Run the simulator and test each option:" -ForegroundColor White
Write-Host ""
Write-Host "  .\Debug\CPUSimulator.exe" -ForegroundColor Green
Write-Host ""
Write-Host "Test sequence:" -ForegroundColor White
Write-Host "  1. Option 9: Reset CPU" -ForegroundColor Yellow
Write-Host "  2. Option 3: Load Sample Program" -ForegroundColor Yellow
Write-Host "  3. Option 4: Display Current State (should show initial state)" -ForegroundColor Yellow
Write-Host "  4. Option 5: Step through instructions one by one" -ForegroundColor Yellow
Write-Host "  5. Option 4: Display State after each step" -ForegroundColor Yellow
Write-Host "  6. Option 9: Reset CPU again" -ForegroundColor Yellow
Write-Host "  7. Option 3: Load Sample Program again" -ForegroundColor Yellow
Write-Host "  8. Option 6: Run complete program" -ForegroundColor Yellow
Write-Host "  9. Option 4: Display final state (R3 should = 15)" -ForegroundColor Yellow
Write-Host "  10. Option 7: Display Memory (addresses 0-31)" -ForegroundColor Yellow
Write-Host "  11. Option 8: Display Machine Code" -ForegroundColor Yellow
Write-Host "  12. Option 1: Load from file 'simple_test.asm'" -ForegroundColor Yellow
Write-Host "  13. Option 6: Run the loaded program" -ForegroundColor Yellow
Write-Host "  14. Option 4: Display state (R3 should = 30)" -ForegroundColor Yellow
Write-Host "  15. Option 0: Exit" -ForegroundColor Yellow
Write-Host ""
Write-Host "Press any key to launch simulator for manual testing..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

.\Debug\CPUSimulator.exe
