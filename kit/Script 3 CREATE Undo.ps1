# CODE NINJAS BC  |  SCRIPT 3: UNDO THE CREATE ACCOUNT LOCKDOWN  |  version 2026.12.29
# Run while signed in to the STAFF account, in Windows PowerShell opened with "Run as administrator".
# Removes every restriction that Script 2 added to the CREATE account. The CREATE account itself is kept.
& {
    $StudentUser = 'CREATE'

    function Say($text, $color) {
        if (-not $color) { $color = 'White' }
        Write-Host $text -ForegroundColor $color
    }

    Say ''
    Say '=== Code Ninjas BC: removing the CREATE account lockdown ===' Cyan

    $me = [Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Say 'STOPPED: PowerShell is not running as administrator. Close this window, right click Windows PowerShell and choose Run as administrator.' Red
        return
    }
    try {
        $sid = (New-Object System.Security.Principal.NTAccount("$env:COMPUTERNAME\$StudentUser")).Translate([System.Security.Principal.SecurityIdentifier]).Value
    } catch {
        Say "STOPPED: There is no Windows account called $StudentUser on this PC." Red
        return
    }
    $studentProfile = Get-CimInstance -ClassName Win32_UserProfile -Filter "SID='$sid'" -ErrorAction SilentlyContinue
    if (-not $studentProfile) {
        Say "STOPPED: $StudentUser has never signed in on this PC, so there is nothing to undo." Red
        return
    }

    $hku = [Microsoft.Win32.Registry]::Users
    $loadedHere = $false
    if (Test-Path "Registry::HKEY_USERS\$sid") {
        $root = $sid
    } elseif (Test-Path 'Registry::HKEY_USERS\CN_StudentHive') {
        $root = 'CN_StudentHive'
        $loadedHere = $true
    } else {
        $root = 'CN_StudentHive'
        & reg.exe load "HKU\$root" "$(Join-Path $studentProfile.LocalPath 'NTUSER.DAT')" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Say "STOPPED: Could not open the $StudentUser settings file. Restart the PC, sign in to the Staff account only, and try again." Red
            return
        }
        $loadedHere = $true
    }

    function Remove-Values($path, $names) {
        $k = $hku.OpenSubKey("$root\$path", $true)
        if ($k) {
            foreach ($n in $names) { $k.DeleteValue($n, $false) }
            $k.Close()
        }
    }

    $ok = $true
    try {
        $hku.DeleteSubKeyTree("$root\Software\Policies\Google\Chrome", $false)
        $hku.DeleteSubKeyTree("$root\Software\Policies\Microsoft\Edge", $false)
        $hku.DeleteSubKeyTree("$root\Software\Policies\Microsoft\WindowsStore", $false)
        $explorer = 'Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
        $hku.DeleteSubKeyTree("$root\$explorer\RestrictRun", $false)
        Remove-Values $explorer @('RestrictRun', 'NoRun', 'NoControlPanel')
        Remove-Values 'Software\Microsoft\Windows\CurrentVersion\Policies\System' @('DisableTaskMgr', 'DisableRegistryTools', 'DisableChangePassword')
        Remove-Values 'Software\Policies\Microsoft\Windows\System' @('DisableCMD')
        Remove-Values 'Software\Policies\Microsoft\Windows\Explorer' @('DisableSearchBoxSuggestions', 'NoUseStoreOpenWith')
        & net.exe user $StudentUser /passwordchg:yes 2>&1 | Out-Null
        $startupLink = Join-Path $studentProfile.LocalPath 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\Code Ninjas class pages.lnk'
        if (Test-Path $startupLink) { Remove-Item $startupLink -Force }
        Unregister-ScheduledTask -TaskName 'Code Ninjas Protect Projects' -Confirm:$false -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName 'Code Ninjas Update Sites' -Confirm:$false -ErrorAction SilentlyContinue
        Get-NetFirewallRule -Group 'Code Ninjas BC' -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
        foreach ($f in @('Update-Sites.ps1', 'allowed-sites-current.txt')) {
            Remove-Item -Path (Join-Path $env:ProgramData "CodeNinjasBC\$f") -Force -ErrorAction SilentlyContinue
        }
        foreach ($kind in @('Unity', 'Godot')) {
            $projRoot = Join-Path $studentProfile.LocalPath "Documents\$kind Projects"
            if (-not (Test-Path $projRoot)) { continue }
            & icacls.exe $projRoot /remove:d "*$sid" 2>&1 | Out-Null
            foreach ($proj in @(Get-ChildItem -Path $projRoot -Directory -Force -ErrorAction SilentlyContinue)) {
                & icacls.exe $proj.FullName /remove:d "*$sid" 2>&1 | Out-Null
            }
        }
        Say 'All lockdown settings removed from the CREATE account.' Green
    } catch {
        $ok = $false
        Say "Something went wrong: $($_.Exception.Message)" Red
    } finally {
        if ($loadedHere) {
            [GC]::Collect()
            [GC]::WaitForPendingFinalizers()
            Start-Sleep -Seconds 2
            & reg.exe unload "HKU\$root" 2>&1 | Out-Null
        }
    }

    Say ''
    if ($ok) {
        Say 'DONE. Restart the PC. The apps removed by Script 1 stay removed. Project backups stay in C:\ProgramData\CodeNinjasBC.' Green
    } else {
        Say 'NOT FINISHED. Take a photo of this window and send it to ownership.' Red
    }
}
