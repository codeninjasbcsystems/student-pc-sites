# CODE NINJAS BC  |  SCRIPT 2: CREATE ACCOUNT LOCKDOWN  |  version 2026.12.30c
# Run while signed in to the STAFF account, in Windows PowerShell opened with "Run as administrator".
# Only changes the CREATE account. Safe to run again any time, for example after the allowed sites list changes.
& {
    $KitVersion = '2026.12.30c'

    # ==================== SETTINGS (ownership keeps these the same at every centre) ====================

    # Name of the restricted Windows account
    $StudentUser = 'CREATE'

    # Online sites list. Every PC downloads this file about every 15 minutes and uses it in place of $AllowedSites below.
    # To change the sites at every centre, edit allowed-sites.txt on GitHub. Leave this empty ('') to use only $AllowedSites.
    $SiteListUrl = 'https://raw.githubusercontent.com/codeninjasbcsystems/student-pc-sites/main/allowed-sites.txt'

    # Backup list of websites students can open, used only until the online list downloads (or if $SiteListUrl is empty).
    # 'example.com' also allows every address that ends in .example.com
    # 'example.com/some/page' allows only that part of the site
    $AllowedSites = @(
        # Code Ninjas
        'codeninjas.com'                           # Ninja Hub (ninjahub.codeninjas.com), IMPACT and every Code Ninjas page
        'ninjaloginb2c.b2clogin.com'               # Ninja Hub sign in page
        # Typing
        'edclub.com'                               # every centre's EdClub, for example codeninjasvancouvereast.edclub.com
        'edclub.dev'                               # EdClub lesson activities (videos and games)
        'edclub.app'                               # EdClub lesson activities (videos and games)
        'typingclub.com'
        'monkeytype.com'
        # Class games
        'kahoot.it'
        'kahoot.com'
        'blooket.com'
        'gimkit.com'
        'gimkitconnect.com'                        # Gimkit game servers
        'pixoguess.com'
        'garticphone.com'
        'chess.com'
        'jynxed.party'
        # Coding and making
        'arcade.makecode.com'
        'trg-arcade.userpxt.io'                    # MakeCode Arcade game preview
        'tinkercad.com'
        'cdn.jsdelivr.net'                         # code libraries some coding activities load
        'file:///C:/'                              # files on the C drive open in Chrome
        'file:///c:/'
        'code.org'
        'turbowarp.org'                            # TurboWarp editor and extensions.turbowarp.org
        'unity.com'                                # Unity Learn, docs and sign in (includes login.unity.com and api.unity.com)
        'unity3d.com'                              # Unity scripting reference
        'github.com'
        'raw.githubusercontent.com'
        'github.io'                                # opens EVERY site hosted on GitHub Pages, including unblocked games sites
        # Research and AI
        'wikipedia.org'
        'gemini.google.com'
        'chatgpt.com'
        'claude.ai'
        'accounts.google.com'                      # Google sign in (Gemini and sign in with Google buttons)
        'accounts.youtube.com'                     # one step of Google sign in only; YouTube itself stays blocked
        # JR curriculum (SOP 4.0)
        'arcademics.com'
        'sheppardsoftware.com'
        'teachyourmonstertoread.com'
        'starfall.com'
        'codespark.com'
        'beginlearning.com'                        # codeSpark Academy sign in (Begin)
        'archive.org/details/light-bot_20201221'   # LightBot only, not the rest of the Internet Archive
        'archive.org/embed/light-bot_20201221'
        'tangramonline.com'
        'logiclike.com'
        'mathsisfun.com'                           # all of Maths is Fun, including Sokoban
        'sokoban.com'
    )

    # Bookmarks in the "Code Ninjas" folder on the Chrome bookmarks bar, in subfolders (each one must be an allowed site)
    $Bookmarks = @(
        @{ name = 'Typing'; children = @(
            @{ name = 'EdClub';     url = 'https://codeninjasvancouvereast.edclub.com' }
            @{ name = 'Monkeytype'; url = 'https://monkeytype.com' }
        ) }
        @{ name = 'IMPACT'; children = @(
            @{ name = 'Ninja Hub'; url = 'https://ninjahub.codeninjas.com' }
        ) }
        @{ name = 'Exploration'; children = @(
            @{ name = 'Kahoot';    url = 'https://kahoot.it' }
            @{ name = 'Blooket';   url = 'https://play.blooket.com' }
            @{ name = 'Gimkit';    url = 'https://www.gimkit.com/join' }
            @{ name = 'Tinkercad'; url = 'https://www.tinkercad.com' }
            @{ name = 'PixoGuess'; url = 'https://pixoguess.com' }
        ) }
        @{ name = 'Resources'; children = @(
            @{ name = 'Gemini';    url = 'https://gemini.google.com' }
            @{ name = 'Wikipedia'; url = 'https://en.wikipedia.org' }
        ) }
        @{ name = 'JR Core Skills'; children = @(
            @{ name = 'Arcademics';                 url = 'https://www.arcademics.com' }
            @{ name = 'Sheppard Software';          url = 'https://www.sheppardsoftware.com/math.htm' }
            @{ name = 'Teach Your Monster to Read'; url = 'https://www.teachyourmonstertoread.com' }
            @{ name = 'Starfall';                   url = 'https://www.starfall.com' }
        ) }
        @{ name = 'JR Sequencing and Logic'; children = @(
            @{ name = 'Ninja Hub';         url = 'https://ninjahub.codeninjas.com' }
            @{ name = 'codeSpark Academy'; url = 'https://codespark.com' }
            @{ name = 'LightBot';          url = 'https://archive.org/details/light-bot_20201221' }
            @{ name = 'Tangram Online';    url = 'http://www.tangramonline.com' }
            @{ name = 'LogicLike';         url = 'https://logiclike.com/en/v3/cabinet/dashboard/logic' }
            @{ name = 'Code.org';          url = 'https://code.org' }
            @{ name = 'Sokoban';           url = 'https://www.mathsisfun.com/games/sokoban.html' }
        ) }
    )

    # Pages Chrome opens by itself when a student signs in to CREATE
    $StartPages = @(
        'https://codeninjasvancouvereast.edclub.com'   # Typing (EdClub)
        'https://ninjahub.codeninjas.com'              # IMPACT (Ninja Hub)
    )

    # Programs the CREATE account can open, by file name.
    # Every Godot file in C:\Program Files\Godot is added automatically, whatever its version number.
    $AllowedPrograms = @(
        'chrome.exe'
        'Unity Hub.exe'     # Unity Hub
        'Unity.exe'         # Unity editor
        'Taskmgr.exe'       # Task Manager
        # Helpers Unity starts in the background (students cannot do anything with these on their own)
        'UnityPackageManager.exe'
        'Unity.Licensing.Client.exe'
        'UnityShaderCompiler.exe'
        'UnityCrashHandler64.exe'
        'bee_backend.exe'
        'dotnet.exe'
    )

    # $true installs the uBlock Origin Lite ad blocker in Chrome for the CREATE account, $false does not
    $InstallAdBlocker = $true

    # Network drives the CREATE account gets. Empty by default: staff open the curriculum drive by hand
    # in File Explorer so students cannot change its files.
    # To give CREATE a drive anyway, add a line such as  'Z' = ''  (empty copies it from the staff account
    # running this script) or  'Z' = '\\SERVER\Curriculum'
    $NetworkDrives = [ordered]@{
    }
    # Drive letters taken away from CREATE (earlier kits mapped Z for CREATE)
    $RemoveNetworkDrives = @('Z')

    # ==================== END OF SETTINGS ====================

    function Say($text, $color) {
        if (-not $color) { $color = 'White' }
        Write-Host $text -ForegroundColor $color
    }
    function Stop-Setup($text) {
        Write-Host ''
        Write-Host "STOPPED: $text" -ForegroundColor Red
        Write-Host 'The lockdown was NOT applied. Fix the problem above, then paste the script again.' -ForegroundColor Red
    }

    Say ''
    Say '=== Code Ninjas BC: locking down the CREATE account ===' Cyan

    # ---------- Check 1: PowerShell must be running as administrator ----------
    $me = [Security.Principal.WindowsIdentity]::GetCurrent()
    $isAdmin = ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Stop-Setup 'PowerShell is not running as administrator. Close this window, right click Windows PowerShell and choose Run as administrator.'
        return
    }
    if ($env:USERNAME -ieq $StudentUser) {
        Stop-Setup "You are signed in as $StudentUser. Sign out, sign in to the Staff account, and try again."
        return
    }

    # ---------- Check 2: the CREATE account must exist ----------
    try {
        $sid = (New-Object System.Security.Principal.NTAccount("$env:COMPUTERNAME\$StudentUser")).Translate([System.Security.Principal.SecurityIdentifier]).Value
    } catch {
        Stop-Setup "There is no Windows account called $StudentUser on this PC. Do Part 2 of the guide first."
        return
    }
    Say "Found the $StudentUser account." Green

    # ---------- Check 3: the CREATE account must have signed in once ----------
    $studentProfile = Get-CimInstance -ClassName Win32_UserProfile -Filter "SID='$sid'" -ErrorAction SilentlyContinue
    if (-not $studentProfile) {
        Stop-Setup "$StudentUser has never signed in on this PC. Do Part 3 of the guide (sign in to $StudentUser once), then try again."
        return
    }

    # ---------- Check 4: Chrome should be installed for every account ----------
    $chromeFound = (Test-Path "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") -or (Test-Path "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe")
    if (-not $chromeFound) {
        Say 'WARNING: Chrome is not installed for all accounts on this PC. Do Part 1, step 4 of the guide after this finishes.' Yellow
    }

    # ---------- Check 5: Unity and Godot should be installed for every account ----------
    if (-not (Test-Path "$env:ProgramFiles\Unity Hub\Unity Hub.exe")) {
        Say 'Note: Unity Hub is not installed for all accounts. If students use Unity on this PC, do Part 1, step 5 of the guide.' Yellow
    }
    $godotExes = @(Get-ChildItem -Path (Join-Path $env:ProgramFiles 'Godot') -Filter 'Godot*.exe' -Recurse -ErrorAction SilentlyContinue)
    foreach ($g in $godotExes) {
        if ($AllowedPrograms -notcontains $g.Name) { $AllowedPrograms += $g.Name }
    }
    if ($godotExes.Count -eq 0) {
        Say 'Note: Godot was not found in C:\Program Files\Godot. If students use Godot on this PC, do Part 1, step 5 of the guide.' Yellow
    }

    # ---------- Make sure CREATE is a Standard user (not an administrator) ----------
    try {
        $adminGroupName = (New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544')).Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
        $usersGroupName = (New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-545')).Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
        $adminGroup = [ADSI]"WinNT://$env:COMPUTERNAME/$adminGroupName,group"
        $usersGroup = [ADSI]"WinNT://$env:COMPUTERNAME/$usersGroupName,group"
        $adminMembers = @($adminGroup.psbase.Invoke('Members') | ForEach-Object { $_.GetType().InvokeMember('Name', 'GetProperty', $null, $_, $null) })
        $userMembers = @($usersGroup.psbase.Invoke('Members') | ForEach-Object { $_.GetType().InvokeMember('Name', 'GetProperty', $null, $_, $null) })
        if ($userMembers -notcontains $StudentUser) {
            $usersGroup.Add("WinNT://$env:COMPUTERNAME/$StudentUser,user")
        }
        if ($adminMembers -contains $StudentUser) {
            $adminGroup.Remove("WinNT://$env:COMPUTERNAME/$StudentUser,user")
            Say "$StudentUser was an administrator. It is now a Standard user." Yellow
        } else {
            Say "$StudentUser is a Standard user." Green
        }
    } catch {
        Say "Could not check the account type. When this finishes, check in Settings that $StudentUser is a Standard User." Yellow
    }

    # Students cannot change or add a password, and the account never expires
    & net.exe user $StudentUser /passwordchg:no 2>&1 | Out-Null
    try { Set-LocalUser -Name $StudentUser -PasswordNeverExpires $true -ErrorAction Stop } catch { }

    # ---------- Ownership folder (SYSTEM and administrators only) ----------
    $cnFolder = Join-Path $env:ProgramData 'CodeNinjasBC'
    New-Item -ItemType Directory -Path $cnFolder -Force | Out-Null
    & icacls.exe $cnFolder /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' 2>&1 | Out-Null

    # ---------- Files on the network drives can open in Chrome (file:///Z:/ and so on) ----------
    $driveFileUrls = @()
    foreach ($letter in $NetworkDrives.Keys) {
        $L = ([string]$letter).Trim().TrimEnd(':').ToUpper()
        if ($L -match '^[A-Z]$') { $driveFileUrls += @("file:///${L}:/", "file:///$($L.ToLower()):/") }
    }

    # ---------- Online sites list ----------
    # Update-Sites.ps1 downloads the list, checks every line is a website address, saves it as allowed-sites-current.txt,
    # and gives it to CREATE's Chrome while CREATE is signed in. It only ever reads text; it never runs anything it downloads.
    $updaterFile = Join-Path $cnFolder 'Update-Sites.ps1'
    $siteSource = 'the backup list in this script'
    if ($SiteListUrl) {
        $updaterCode = @'
# Code Ninjas BC: download the allowed sites list and give it to the CREATE account's Chrome. Runs as SYSTEM.
# Written by Script 2. To change the sites, edit allowed-sites.txt on GitHub, not this file.
param([switch]$DownloadOnly)
$StudentUser = '__STUDENT__'
$ListUrl = '__URL__'
$cnFolder = Join-Path $env:ProgramData 'CodeNinjasBC'
$savedList = Join-Path $cnFolder 'allowed-sites-current.txt'
$logFile = Join-Path $cnFolder 'Update-Sites.log'
$chromePages = @('chrome://settings', 'chrome://policy', 'chrome://newtab', 'chrome://new-tab-page', 'chrome-untrusted://*', 'unityhub://*'__DRIVES__)

function Write-Log($text) {
    try {
        if ((Test-Path $logFile) -and ((Get-Item $logFile).Length -gt 200KB)) { Move-Item $logFile "$logFile.old" -Force }
        Add-Content -Path $logFile -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $text)
    } catch { }
}

# Turns the downloaded text into a clean list of sites. Lines that are not website addresses go into $script:skipped.
function Get-Sites($text) {
    $script:skipped = @()
    $sites = New-Object System.Collections.Generic.List[string]
    foreach ($raw in ($text -split "`r?`n")) {
        $line = ($raw -replace '#.*$', '') -replace '^[\s,''"]+|[\s,''"]+$', ''
        if (-not $line) { continue }
        # Files on one drive, such as file:///C:/ or file:///Z:/ (lets Chrome open files there). All of file:// is never allowed.
        if ($line -match '^file:///([A-Za-z]):/([A-Za-z0-9._~%/-]*)$') {
            foreach ($entry in @(('file:///' + $Matches[1].ToUpper() + ':/' + $Matches[2]), ('file:///' + $Matches[1].ToLower() + ':/' + $Matches[2]))) {
                if (-not $sites.Contains($entry)) { $sites.Add($entry) }
            }
            continue
        }
        # An app link such as unityhub://* (lets a website hand back to an app). Web and system schemes are refused.
        if ($line -match '^([a-z][a-z0-9+.-]*):(//)?\*$') {
            $scheme = $Matches[1].ToLowerInvariant()
            $refused = @('http', 'https', 'ftp', 'file', 'javascript', 'data', 'blob', 'filesystem', 'chrome', 'chrome-untrusted', 'chrome-extension', 'about', 'content', 'cid', 'gopher', 'mailto', 'ws', 'wss', 'ms-settings', 'search-ms', 'shell')
            if ($refused -notcontains $scheme) {
                $entry = $scheme + '://*'
                if (-not $sites.Contains($entry)) { $sites.Add($entry) }
            } else {
                $script:skipped += $raw.Trim()
            }
            continue
        }
        $line = ($line -replace '^(?i)https?://', '').TrimEnd('/')
        $slash = $line.IndexOf('/')
        if ($slash -ge 0) {
            $hostPart = $line.Substring(0, $slash).ToLowerInvariant()
            $pathPart = $line.Substring($slash)
        } else {
            $hostPart = $line.ToLowerInvariant()
            $pathPart = ''
        }
        $entry = $hostPart + $pathPart
        $goodHost = $hostPart -match '^\.?([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$'
        $goodPath = $pathPart -match '^(/[A-Za-z0-9._~%-]+)*$'
        if ($goodHost -and $goodPath -and $entry.Length -le 200) {
            if (-not $sites.Contains($entry)) { $sites.Add($entry) }
        } else {
            $script:skipped += $raw.Trim()
        }
    }
    return ,$sites.ToArray()
}

# 1. Download and check the list
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$fresh = $null
try {
    $response = Invoke-WebRequest -Uri $ListUrl -UseBasicParsing -TimeoutSec 30 -Headers @{ 'Cache-Control' = 'no-cache' }
    if ($response.Content -is [byte[]]) { $text = [Text.Encoding]::UTF8.GetString($response.Content) } else { $text = [string]$response.Content }
    $sites = Get-Sites $text
    if ($sites.Count -lt 5) {
        Write-Log "The online list has only $($sites.Count) good lines. Keeping the last good list."
    } elseif ($sites.Count -gt 500) {
        Write-Log "The online list has more than 500 lines. Keeping the last good list."
    } else {
        $fresh = $sites
    }
} catch {
    Write-Log "Could not download the online list: $($_.Exception.Message)"
}

# 2. Save it if it changed
if ($fresh) {
    $old = @()
    if (Test-Path $savedList) { $old = @(Get-Content -Path $savedList | Where-Object { $_ }) }
    if (($old -join "`n") -cne ($fresh -join "`n")) {
        Set-Content -Path $savedList -Value $fresh -Encoding UTF8
        $added = @($fresh | Where-Object { $old -notcontains $_ })
        $removed = @($old | Where-Object { $fresh -notcontains $_ })
        Write-Log ("New list saved: $($fresh.Count) sites. Added: " + ($added -join ', ') + ". Removed: " + ($removed -join ', ') + '.')
        foreach ($s in $script:skipped) { Write-Log "Skipped a line that is not a website address: $s" }
    }
}
if ($DownloadOnly) {
    if ($fresh) { $fresh }
    return
}

# 3. Give the saved list to CREATE's Chrome (only while CREATE is signed in, so its settings file is never opened twice)
if (-not (Test-Path $savedList)) { return }
$sites = @(Get-Content -Path $savedList | Where-Object { $_ })
if ($sites.Count -lt 5) { return }
try {
    $sid = (New-Object System.Security.Principal.NTAccount("$env:COMPUTERNAME\$StudentUser")).Translate([System.Security.Principal.SecurityIdentifier]).Value
} catch {
    Write-Log "There is no $StudentUser account on this PC."
    return
}
if (-not (Test-Path "Registry::HKEY_USERS\$sid")) { return }
$hku = [Microsoft.Win32.Registry]::Users
$chromeKey = "$sid\Software\Policies\Google\Chrome"
$block = $hku.OpenSubKey("$chromeKey\URLBlocklist")
if (-not $block) { return }   # the lockdown is not on for this account, so leave it alone
$block.Close()
$wanted = @($chromePages + $sites | Select-Object -Unique)
$current = @()
$k = $hku.OpenSubKey("$chromeKey\URLAllowlist")
if ($k) {
    $names = @($k.GetValueNames() | Sort-Object { $n = 0; [void][int]::TryParse($_, [ref]$n); $n })
    $current = @($names | ForEach-Object { $k.GetValue($_) })
    $k.Close()
}
if (($current -join "`n") -ceq ($wanted -join "`n")) { return }
try {
    $hku.DeleteSubKeyTree("$chromeKey\URLAllowlist", $false)
    $k = $hku.CreateSubKey("$chromeKey\URLAllowlist")
    $i = 1
    foreach ($item in $wanted) {
        $k.SetValue([string]$i, [string]$item, [Microsoft.Win32.RegistryValueKind]::String)
        $i++
    }
    $k.Close()
    Write-Log "Gave $($sites.Count) sites to $StudentUser's Chrome."
} catch {
    Write-Log "Could not update $StudentUser's Chrome: $($_.Exception.Message)"
}
'@
        $driveText = ($driveFileUrls | ForEach-Object { ", '" + $_ + "'" }) -join ''
        $updaterCode = $updaterCode.Replace('__STUDENT__', $StudentUser).Replace('__URL__', $SiteListUrl).Replace('__DRIVES__', $driveText)
        Set-Content -Path $updaterFile -Value $updaterCode -Encoding UTF8
        $online = @()
        try { $online = @(& $updaterFile -DownloadOnly) } catch { }
        if ($online.Count -gt 0) {
            $AllowedSites = $online
            $siteSource = "the online list ($($online.Count) sites)"
            Say "Downloaded the online sites list: $($online.Count) sites." Green
        } else {
            Say 'WARNING: could not download the online sites list. Using the backup list in this script for now.' Yellow
            Say '         The PC keeps trying by itself. Details: C:\ProgramData\CodeNinjasBC\Update-Sites.log' Yellow
        }
    }

    # ---------- Open the CREATE account's settings file ----------
    $hku = [Microsoft.Win32.Registry]::Users
    $loadedHere = $false
    if (Test-Path "Registry::HKEY_USERS\$sid") {
        $root = $sid
        Say "$StudentUser is still signed in somewhere. That is OK; changes apply the next time $StudentUser signs in." Yellow
    } elseif (Test-Path 'Registry::HKEY_USERS\CN_StudentHive') {
        $root = 'CN_StudentHive'
        $loadedHere = $true
    } else {
        $root = 'CN_StudentHive'
        $hiveFile = Join-Path $studentProfile.LocalPath 'NTUSER.DAT'
        & reg.exe load "HKU\$root" "$hiveFile" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Stop-Setup "Could not open the $StudentUser settings file. Restart the PC, sign in to the Staff account only, and try again."
            return
        }
        $loadedHere = $true
    }

    function Set-Dword($path, $name, $value) {
        $k = $hku.CreateSubKey("$root\$path")
        $k.SetValue($name, [int]$value, [Microsoft.Win32.RegistryValueKind]::DWord)
        $k.Close()
    }
    function Set-Text($path, $name, $value) {
        $k = $hku.CreateSubKey("$root\$path")
        $k.SetValue($name, [string]$value, [Microsoft.Win32.RegistryValueKind]::String)
        $k.Close()
    }
    function Set-List($path, $items) {
        $hku.DeleteSubKeyTree("$root\$path", $false)
        $k = $hku.CreateSubKey("$root\$path")
        $i = 1
        foreach ($item in $items) {
            $k.SetValue([string]$i, [string]$item, [Microsoft.Win32.RegistryValueKind]::String)
            $i++
        }
        $k.Close()
    }

    $ok = $true
    try {
        # ---------- Chrome ----------
        $chrome = 'Software\Policies\Google\Chrome'
        Set-List "$chrome\URLBlocklist" @('*')
        $chromePages = @('chrome://settings', 'chrome://policy', 'chrome://newtab', 'chrome://new-tab-page', 'chrome-untrusted://*', 'unityhub://*') + $driveFileUrls
        Set-List "$chrome\URLAllowlist" @($chromePages + $AllowedSites | Select-Object -Unique)
        Set-Dword $chrome 'DownloadRestrictions' 3
        Set-Dword $chrome 'IncognitoModeAvailability' 1
        Set-Dword $chrome 'BrowserGuestModeEnabled' 0
        Set-Dword $chrome 'BrowserAddPersonEnabled' 0
        Set-Dword $chrome 'BrowserSignin' 0
        Set-Dword $chrome 'SyncDisabled' 1
        Set-Dword $chrome 'DeveloperToolsAvailability' 2
        Set-Dword $chrome 'PasswordManagerEnabled' 0
        Set-Dword $chrome 'SavingBrowserHistoryDisabled' 1
        Set-Dword $chrome 'EditBookmarksEnabled' 0
        Set-Dword $chrome 'BookmarkBarEnabled' 1
        $bookmarkList = @(@{ toplevel_name = 'Code Ninjas' })
        foreach ($b in $Bookmarks) {
            if ($b.children) {
                $folder = @()
                foreach ($c in $b.children) { $folder += @{ name = $c.name; url = $c.url } }
                $bookmarkList += @{ name = $b.name; children = $folder }
            } else {
                $bookmarkList += @{ name = $b.name; url = $b.url }
            }
        }
        Set-Text $chrome 'ManagedBookmarks' (ConvertTo-Json -InputObject $bookmarkList -Depth 5 -Compress)
        Set-List "$chrome\ExtensionInstallBlocklist" @('*')
        if ($InstallAdBlocker) {
            Set-List "$chrome\ExtensionInstallForcelist" @('ddkjiahejlhfcafbddmgiahcphecmpfh;https://clients2.google.com/service/update2/crx')
        } else {
            $hku.DeleteSubKeyTree("$root\$chrome\ExtensionInstallForcelist", $false)
        }
        Say "Chrome: approved sites only (from $siteSource), no downloads, no Incognito, Guest, sign in, extensions or developer tools." Green

        # ---------- Microsoft Edge (blocked completely) ----------
        $edge = 'Software\Policies\Microsoft\Edge'
        Set-List "$edge\URLBlocklist" @('*')
        Set-Dword $edge 'DownloadRestrictions' 3
        Set-Dword $edge 'InPrivateModeAvailability' 1
        Set-Dword $edge 'BrowserGuestModeEnabled' 0
        Say 'Edge: every website blocked, no downloads.' Green

        # ---------- Windows ----------
        $explorer = 'Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
        Set-Dword $explorer 'RestrictRun' 1
        Set-List "$explorer\RestrictRun" $AllowedPrograms
        Set-Dword $explorer 'NoRun' 1
        Set-Dword $explorer 'NoControlPanel' 1
        $system = 'Software\Microsoft\Windows\CurrentVersion\Policies\System'
        $k = $hku.OpenSubKey("$root\$system", $true)
        if ($k) { $k.DeleteValue('DisableTaskMgr', $false); $k.Close() }
        Set-Dword $system 'DisableRegistryTools' 1
        Set-Dword $system 'DisableChangePassword' 1
        # 2 = no Command Prompt window, but programs such as Unity can still run commands in the background
        Set-Dword 'Software\Policies\Microsoft\Windows\System' 'DisableCMD' 2
        Set-Dword 'Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1
        Set-Dword 'Software\Policies\Microsoft\Windows\Explorer' 'NoUseStoreOpenWith' 1
        Set-Dword 'Software\Policies\Microsoft\WindowsStore' 'RemoveWindowsStore' 1
        Say ('Windows: only ' + ($AllowedPrograms -join ', ') + ' can open. Settings, Run box, Command Prompt and Registry Editor blocked. Task Manager allowed.') Green

        # ---------- Network drives ----------
        foreach ($letter in $RemoveNetworkDrives) {
            $L = ([string]$letter).Trim().TrimEnd(':').ToUpper()
            if ($NetworkDrives.Contains($L)) { continue }
            $nk = $hku.OpenSubKey("$root\Network\$L")
            if ($nk) {
                $nk.Close()
                $hku.DeleteSubKeyTree("$root\Network\$L", $false)
                Say "Drive ${L}: removed from $StudentUser. Staff open the curriculum drive by hand when it is needed." Green
            }
        }
        foreach ($letter in $NetworkDrives.Keys) {
            $L = ([string]$letter).Trim().TrimEnd(':').ToUpper()
            $target = [string]$NetworkDrives[$letter]
            $staffDrive = Get-Item -Path "Registry::HKEY_CURRENT_USER\Network\$L" -ErrorAction SilentlyContinue
            if (-not $target -and $staffDrive) { $target = [string]$staffDrive.GetValue('RemotePath') }
            if (-not $target) {
                Say "Drive ${L}: is not mapped on this staff account, so $StudentUser does not get it. Map ${L}: here first (or type its path in the settings), then run this again." Yellow
                continue
            }
            $driveKey = "Network\$L"
            $hku.DeleteSubKeyTree("$root\$driveKey", $false)
            Set-Text $driveKey 'RemotePath' $target
            Set-Text $driveKey 'ProviderName' 'Microsoft Windows Network'
            Set-Dword $driveKey 'ProviderType' 0x20000
            Set-Dword $driveKey 'ConnectionType' 1
            Set-Dword $driveKey 'DeferFlags' 4
            if ($staffDrive -and ([string]$staffDrive.GetValue('RemotePath') -eq $target)) {
                $driveUser = $staffDrive.GetValue('UserName')
                if ($driveUser -is [string] -and $driveUser) { Set-Text $driveKey 'UserName' $driveUser }
            }
            Say "Drive ${L}: ($target) added to $StudentUser. If it asks for a user name and password the first time, enter them and tick Remember my credentials." Green
        }

        # ---------- Stop the CREATE account's own startup programs (OneDrive, Edge, Teams) ----------
        $hku.DeleteSubKeyTree("$root\Software\Microsoft\Windows\CurrentVersion\Run", $false)
        $runKey = $hku.CreateSubKey("$root\Software\Microsoft\Windows\CurrentVersion\Run")
        $runKey.Close()
        Say 'Startup programs for the CREATE account turned off.' Green
    } catch {
        $ok = $false
        Say "Something went wrong while saving settings: $($_.Exception.Message)" Red
    } finally {
        if ($loadedHere) {
            [GC]::Collect()
            [GC]::WaitForPendingFinalizers()
            Start-Sleep -Seconds 2
            & reg.exe unload "HKU\$root" 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0) {
                Say 'Note: Windows is still holding the CREATE settings file. This is fine; restarting the PC closes it.' Yellow
            }
        }
    }

    # ---------- Open Chrome with the class pages when a student signs in ----------
    try {
        $chromeExe = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
        $startupFolder = Join-Path $studentProfile.LocalPath 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup'
        $startupLink = Join-Path $startupFolder 'Code Ninjas class pages.lnk'
        if ($chromeExe -and $StartPages.Count -gt 0) {
            New-Item -ItemType Directory -Path $startupFolder -Force | Out-Null
            $shell = New-Object -ComObject WScript.Shell
            $link = $shell.CreateShortcut($startupLink)
            $link.TargetPath = $chromeExe
            $link.Arguments = ($StartPages | ForEach-Object { '"' + $_ + '"' }) -join ' '
            $link.Save()
            Say 'Chrome opens the class pages by itself when a student signs in.' Green
        } elseif (Test-Path $startupLink) {
            Remove-Item $startupLink -Force
        }
    } catch {
        Say "Could not set Chrome to open the class pages at sign in: $($_.Exception.Message)" Yellow
    }

    # ---------- Godot in the Start menu for every account ----------
    try {
        $godotMain = $godotExes | Where-Object { $_.Name -notlike '*console*' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($godotMain) {
            $shell = New-Object -ComObject WScript.Shell
            $godotLink = $shell.CreateShortcut((Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Godot.lnk'))
            $godotLink.TargetPath = $godotMain.FullName
            $godotLink.WorkingDirectory = $godotMain.DirectoryName
            $godotLink.Save()
            Say ('Godot (' + $godotMain.Name + ') is in the Start menu for every account.') Green
        }
    } catch {
        Say "Could not add Godot to the Start menu: $($_.Exception.Message)" Yellow
    }

    # ---------- Firewall: let Unity and Godot accept connections without asking ----------
    # A standard user cannot answer the Windows Firewall question, and closing it can add block rules, so allow them here.
    try {
        $fwGroup = 'Code Ninjas BC'
        Get-NetFirewallRule -Group $fwGroup -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
        $fwPrograms = @()
        $fwPrograms += @(Get-ChildItem -Path "$env:ProgramFiles\Unity\Hub\Editor\*\Editor\Unity.exe" -ErrorAction SilentlyContinue)
        $fwPrograms += @(Get-ChildItem -Path "$env:ProgramFiles\Unity\Hub\Editor\*\Editor\Data\Resources\PackageManager\Server\UnityPackageManager.exe" -ErrorAction SilentlyContinue)
        $fwPrograms += @(Get-ChildItem -Path "$env:ProgramFiles\Unity Hub\Unity Hub.exe" -ErrorAction SilentlyContinue)
        $fwPrograms += @(Get-ChildItem -Path "$env:ProgramFiles\Godot\*.exe" -ErrorAction SilentlyContinue)
        $fwPaths = @($fwPrograms | ForEach-Object { $_.FullName })
        # Remove block rules Windows added for these programs when the question was closed or answered no
        $removed = 0
        foreach ($rule in @(Get-NetFirewallRule -Direction Inbound -Action Block -ErrorAction SilentlyContinue)) {
            $app = ($rule | Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue).Program
            if ($app -and $app -ne 'Any') {
                $appPath = [Environment]::ExpandEnvironmentVariables($app)
                if ($fwPaths | Where-Object { $_ -ieq $appPath }) {
                    $rule | Remove-NetFirewallRule -ErrorAction SilentlyContinue
                    $removed++
                }
            }
        }
        foreach ($exe in $fwPrograms) {
            New-NetFirewallRule -DisplayName ("Code Ninjas allow " + $exe.Name + " (" + $exe.Directory.FullName + ")") -Group $fwGroup -Direction Inbound -Program $exe.FullName -Action Allow -Profile Any | Out-Null
        }
        Say "Firewall: $($fwPrograms.Count) Unity and Godot programs allowed ($removed old block rules removed), so the Windows Firewall question no longer appears." Green
    } catch {
        Say "Could not set the firewall rules: $($_.Exception.Message)" Yellow
    }

    # ---------- Protect Unity and Godot projects (folder lock plus hourly backup) ----------
    # Students cannot delete, rename or move a project folder in Documents\Unity Projects or Documents\Godot Projects.
    # A task running as SYSTEM backs every project up to C:\ProgramData\CodeNinjasBC\Project Backups (Admin only),
    # at start up, when CREATE signs in, and every hour from 8am to 10pm. Deleted files stay in the backup.
    try {
        $protectFile = Join-Path $cnFolder 'Protect-Projects.ps1'
        $protectCode = @'
# Code Ninjas BC: lock CREATE's project folders against deletion and back them up. Runs as SYSTEM.
$StudentUser = '__STUDENT__'
$sid = (New-Object System.Security.Principal.NTAccount("$env:COMPUTERNAME\$StudentUser")).Translate([System.Security.Principal.SecurityIdentifier]).Value
$profileHome = (Get-CimInstance -ClassName Win32_UserProfile -Filter "SID='$sid'").LocalPath
$backupRoot = Join-Path $env:ProgramData 'CodeNinjasBC\Project Backups'
foreach ($kind in @('Unity', 'Godot')) {
    $root = Join-Path $profileHome "Documents\$kind Projects"
    if (-not (Test-Path $root)) { continue }
    & icacls.exe $root /deny "*${sid}:(DC)" 2>&1 | Out-Null
    foreach ($proj in @(Get-ChildItem -Path $root -Directory -Force -ErrorAction SilentlyContinue)) {
        & icacls.exe $proj.FullName /deny "*${sid}:(D)" 2>&1 | Out-Null
        & robocopy.exe $proj.FullName (Join-Path $backupRoot "$kind\$($proj.Name)") /E /XD Library Temp Logs obj .godot /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    }
}
'@
        $protectCode = $protectCode.Replace('__STUDENT__', $StudentUser)
        Set-Content -Path $protectFile -Value $protectCode -Encoding UTF8

        $taskName = 'Code Ninjas Protect Projects'
        $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy Bypass -File "' + $protectFile + '"')
        $hourly = New-ScheduledTaskTrigger -Daily -At '8:00'
        $hourly.Repetition = (New-ScheduledTaskTrigger -Once -At '8:00' -RepetitionInterval (New-TimeSpan -Hours 1) -RepetitionDuration (New-TimeSpan -Hours 14)).Repetition
        $triggers = @(
            (New-ScheduledTaskTrigger -AtStartup)
            (New-ScheduledTaskTrigger -AtLogOn -User "$env:COMPUTERNAME\$StudentUser")
            $hourly
        )
        $principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 1)
        Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $triggers -Principal $principal -Settings $settings -Force | Out-Null
        Start-ScheduledTask -TaskName $taskName
        Say 'Projects: folders locked against deletion, hourly backup to C:\ProgramData\CodeNinjasBC\Project Backups.' Green
    } catch {
        Say "Could not set up project protection: $($_.Exception.Message)" Yellow
    }

    # ---------- Keep the sites list up to date from the online list ----------
    # A task running as SYSTEM runs Update-Sites.ps1 at start up, when CREATE signs in, and every 15 minutes from 7am to 11pm.
    $siteTask = 'Code Ninjas Update Sites'
    try {
        if ($SiteListUrl) {
            $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy Bypass -File "' + $updaterFile + '"')
            $often = New-ScheduledTaskTrigger -Daily -At '7:00'
            $often.Repetition = (New-ScheduledTaskTrigger -Once -At '7:00' -RepetitionInterval (New-TimeSpan -Minutes 15) -RepetitionDuration (New-TimeSpan -Hours 16)).Repetition
            $startup = New-ScheduledTaskTrigger -AtStartup
            $startup.Delay = 'PT1M'
            $triggers = @(
                $startup
                (New-ScheduledTaskTrigger -AtLogOn -User "$env:COMPUTERNAME\$StudentUser")
                $often
            )
            $principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
            $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
            Register-ScheduledTask -TaskName $siteTask -Action $action -Trigger $triggers -Principal $principal -Settings $settings -Force | Out-Null
            Say 'Sites list: this PC checks the online list at start up, when CREATE signs in, and every 15 minutes from 7am to 11pm.' Green
        } else {
            if (Get-ScheduledTask -TaskName $siteTask -ErrorAction SilentlyContinue) {
                Unregister-ScheduledTask -TaskName $siteTask -Confirm:$false
            }
            Remove-Item -Path $updaterFile -Force -ErrorAction SilentlyContinue
            Say 'Sites list: no online list is set, so this PC uses only the backup list in this script.' Green
        }
    } catch {
        Say "Could not set up the online sites list check: $($_.Exception.Message)" Yellow
    }

    try {
        Set-Content -Path (Join-Path $cnFolder 'kit-version.txt') -Value "CREATE Lockdown Kit $KitVersion, run $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -Encoding UTF8
    } catch { }

    Say ''
    if ($ok) {
        Say "DONE. The CREATE account is locked down (kit version $KitVersion)." Green
        Say 'Next: restart the PC, sign in to CREATE, and do the tests in Part 5 of the guide.' Green
    } else {
        Say 'NOT FINISHED. Take a photo of this window and send it to ownership.' Red
    }
}
