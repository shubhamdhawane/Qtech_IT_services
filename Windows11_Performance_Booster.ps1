
# ============================================
# Windows 11 Performance Booster
# Safe system cleanup and optimization
# ============================================

# Require Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "Please run PowerShell as Administrator." -ForegroundColor Red
    exit
}

$Log = "$env:USERPROFILE\Desktop\PC_Performance_Report.txt"

Start-Transcript -Path $Log -Append

Write-Host "`n===== WINDOWS 11 PERFORMANCE BOOSTER =====" -ForegroundColor Cyan

# 1. System information
Write-Host "`n[1] System Information" -ForegroundColor Yellow

Get-CimInstance Win32_OperatingSystem |
Select-Object Caption, Version,
@{N="RAM_GB";E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}}

# 2. Clean user temporary files
Write-Host "`n[2] Cleaning User Temporary Files" -ForegroundColor Yellow

$tempPaths = @(
    $env:TEMP,
    "$env:WINDIR\Temp"
)

foreach ($path in $tempPaths) {
    if (Test-Path $path) {
        Get-ChildItem $path -Force -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 3. Empty Recycle Bin
Write-Host "`n[3] Emptying Recycle Bin" -ForegroundColor Yellow

Clear-RecycleBin -Force -ErrorAction SilentlyContinue

# 4. Flush DNS
Write-Host "`n[4] Flushing DNS Cache" -ForegroundColor Yellow

ipconfig /flushdns

# 5. Optimize power plan
Write-Host "`n[5] Checking Power Plan" -ForegroundColor Yellow

powercfg /getactivescheme

# 6. Check disk health
Write-Host "`n[6] Checking Disk Health" -ForegroundColor Yellow

Get-PhysicalDisk |
Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus

# 7. Check CPU usage
Write-Host "`n[7] CPU Usage" -ForegroundColor Yellow

Get-CimInstance Win32_Processor |
Select-Object Name, LoadPercentage

# 8. Check RAM usage
Write-Host "`n[8] Memory Usage" -ForegroundColor Yellow

Get-CimInstance Win32_OperatingSystem |
Select-Object @{
    Name="FreeRAM_GB"
    Expression={[math]::Round($_.FreePhysicalMemory/1MB,2)}
}, @{
    Name="TotalRAM_GB"
    Expression={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}
}

# 9. Check startup applications
Write-Host "`n[9] Startup Applications" -ForegroundColor Yellow

Get-CimInstance Win32_StartupCommand |
Select-Object Name, Command, Location

# 10. Windows system file verification
Write-Host "`n[10] Running System File Checker" -ForegroundColor Yellow

sfc /scannow

# 11. Optimize component store
Write-Host "`n[11] Windows Component Cleanup" -ForegroundColor Yellow

DISM /Online /Cleanup-Image /StartComponentCleanup

# 12. Final message
Write-Host "`n===== OPTIMIZATION COMPLETED =====" -ForegroundColor Green
Write-Host "Report saved at: $Log" -ForegroundColor Cyan

Stop-Transcript

Write-Host "`nRestart your PC to complete maintenance." -ForegroundColor Green
