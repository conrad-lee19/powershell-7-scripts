<#
.SYNOPSIS
    Interactive Microsoft Defender Antivirus scanning utility.

.DESCRIPTION
    Provies a menu-driven interface for running Quick, Full, Custom, and Offline scans using Microsoft Defender Antivirus.

    Also allows users to review threat detection history and threat details.

.NOTES
    Author: Conrad Lee
    Platform: Windows 11
    PowerShell: 7
#>

do {
    Clear-Host

    Write-Host ("=" * 20)
    Write-Host "WINDOWS DEFENDER SECURITY"
    Write-Host ("=" * 20)

    Write-Host ""
    Write-Host "SCAN OPTIONS"
    Write-Host ""

    Write-Host "[1] Quick Scan"
    Write-Host "[2] Full Scan"
    Write-Host "[3] Custom Scan"
    Write-Host "[4] Offline Scan"

    Write-Host ""
    Write-Host "THREAT INFORMATION"
    Write-Host ""

    Write-Host "[5] View Threat Detection History"
    Write-Host "[6] View Threat Details"
    Write-Host "[7] Exit"

    Write-Host ""

    $selection = Read-Host "Enter your selection"

    switch ($selection) {
        "1" {
            Write-Host "Starting Microsoft Defender Quick Scan..."

            try {
                Start-MpScan -ScanType QuickScan -ErrorAction Stop

                Write-Host "Quick Scan command completed successfully." -ForegroundColor Green
            }
            catch {
                Write-Host "Quick Scan failed: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "2" {
            Write-Host "Starting Microsoft Defender Full Scan..."

            try {
                Start-MpScan -ScanType FullScan -ErrorAction Stop

                Write-Host "Full Scan command completed successfully." -ForegroundColor Green
            }
            catch {
                Write-Host "Full Scan failed: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "3" {
            $scanPath = Read-Host "Enter the full path of the folder you want to scan"

            if (Test-Path -LiteralPath $scanPath -PathType Container) {
                Write-Host "Starting Custom Scan on: $scanPath"

                try {
                    Start-MpScan -ScanType CustomScan -ScanPath $scanPath -ErrorAction Stop

                    Write-Host "Custom Scan command completed successfully." -ForegroundColor Green
                }
                catch {
                    Write-Host "Custom Scan failed: $($_.Exception.Message)" -ForegroundColor Red
                }
            }
            else {
                Write-Host "Error: The specified directory does not exist." -ForegroundColor Red
            }
        }
        "4" {
            Write-Host ""
            Write-Host "WARNING: Microsoft Defender Offline Scan" -ForegroundColor Yellow
            Write-Host ("-" * 20)
            Write-Host "This operation will restart your computer."
            Write-Host "Save all open files before continuing."
            Write-Host "Check BitLocker protection and recovery-key availability."
            Write-Host ""

            $confirmation = Read-Host "Have you completed these checks and want to continue? (Y/N)"

            if ($confirmation -eq "Y") {
                try {
                    Write-Host "Starting Microsoft Defender Offline Scan..."

                    Start-MpWDOScan -ErrorAction Stop
                }
                catch {
                    Write-Host "Offline Scan failed: $($_.Exception.Message)" -ForegroundColor Red
                }
            }
            else {
                Write-Host "Offline Scan cancelled." -ForegroundColor Yellow
            }
        }
        "5" {
            Write-Host "Microsoft Defender Threat Detection History"
            Write-Host ("-" * 20)

            try {
                $detections = @(Get-MpThreatDetection -ErrorAction Stop)

                if ($detections.Count -gt 0) {
                    $detections | Select-Object InitialDetectionTime, ThreatID, Resources | Format-List
                }
                else {
                    Write-Host "No threat detection records were returned." -ForegroundColor Yellow
                }
            }
            catch {
                Write-Host "Failed to retrieve detection history: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "6" {
            Write-Host "Microsoft Defender Threat Details"
            Write-Host ("-" * 20)

            try {
                $threats = @(Get-MpThreat -ErrorAction Stop)

                if ($threats.Count -gt 0) {
                    $threats | Select-Object ThreatID, ThreatName, SeverityID, IsActive | Format-List
                }
                else {
                    Write-Host "No threat records were returned." -ForegroundColor Yellow
                }
            }
            catch {
                Write-Host "Failed to retrieve threat details: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        "7" {
            Write-Host "Exiting..."
        }
        default {
            Write-Host "Invalid selection. Please enter a number between 1 and 7."
        }
    }

    if ($selection -ne "7") {
        Read-Host "Press Enter to return to the main menu"
    }
} while ($selection -ne "7")