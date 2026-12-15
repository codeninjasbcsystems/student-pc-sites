# CODE NINJAS BC  |  SCRIPT 1: CREATE ACCOUNT APP CLEANUP  |  version 2026.12.11b
# Run while signed in to the CREATE account, in a normal Windows PowerShell window (NOT as administrator).
# Removes the Microsoft Store, games and extra apps from the CREATE account only. The Staff account keeps them.
& {
    $apps = @(
        '*WindowsStore*', '*StorePurchaseApp*', '*DesktopAppInstaller*', '*WindowsTerminal*', '*QuickAssist*',
        '*Xbox*', '*GamingApp*', '*Solitaire*', '*GameAssist*', '*Minecraft*', '*Roblox*', '*king.com*',
        '*Copilot*', '*BingNews*', '*BingWeather*', '*BingSearch*', '*WebExperience*', '*MicrosoftOfficeHub*',
        '*MicrosoftTeams*', '*MSTeams*', '*OutlookForWindows*', '*windowscommunicationsapps*', '*YourPhone*',
        '*People*', '*SkypeApp*', '*Clipchamp*', '*ZuneMusic*', '*ZuneVideo*', '*Paint*', '*Microsoft3DViewer*',
        '*MixedReality*', '*Photos*', '*WindowsSoundRecorder*', '*WindowsCamera*', '*WindowsNotepad*',
        '*WindowsCalculator*', '*ScreenSketch*', '*MicrosoftStickyNotes*', '*Todos*', '*WindowsAlarms*',
        '*WindowsMaps*', '*WindowsFeedbackHub*', '*GetHelp*', '*Getstarted*', '*PowerAutomateDesktop*',
        '*DevHome*', '*Spotify*', '*Disney*', '*Facebook*', '*Instagram*', '*TikTok*', '*Netflix*',
        '*PrimeVideo*', '*AmazonVideo*', '*LinkedIn*', '*WhatsApp*'
    )

    Write-Host ''
    Write-Host 'Removing the Store, games and extra apps from this account only. This takes 1 to 3 minutes...' -ForegroundColor Cyan

    foreach ($a in $apps) {
        Get-AppxPackage -Name $a | ForEach-Object {
            $pkg = $_
            try {
                Remove-AppxPackage -Package $pkg.PackageFullName -ErrorAction Stop
                Write-Host "Removed: $($pkg.Name)" -ForegroundColor Green
            } catch {
                Write-Host "Skipped: $($pkg.Name) (Windows needs this one, that is OK)" -ForegroundColor DarkGray
            }
        }
    }

    Write-Host ''
    Write-Host 'Apps removed. Opening Settings so you can make Chrome the default browser:' -ForegroundColor Cyan
    Write-Host '   Windows 11: click Google Chrome, then Set default.   Windows 10: click Web browser, choose Google Chrome.' -ForegroundColor Cyan
    try { Start-Process 'ms-settings:defaultapps' } catch { }
    Write-Host ''
    Write-Host 'DONE. After setting Chrome as default, close this window and sign out of the CREATE account.' -ForegroundColor Green
}
