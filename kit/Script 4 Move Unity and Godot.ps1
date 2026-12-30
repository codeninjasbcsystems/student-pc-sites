# CODE NINJAS BC  |  SCRIPT 4: INSTALL AND MOVE UNITY AND GODOT INTO CREATE  |  version 2026.12.30c
# Run while signed in to the ADMIN account, in Windows PowerShell opened with "Run as administrator".
# 0. Installs Unity Hub and Godot if they are missing: from the kit's Installers folder if it
#    has them, otherwise downloaded from Unity and Godot and checked before they run.
# 1. Checks Unity Hub and the Unity editors are installed for every account.
# 2. Copies Godot into C:\Program Files\Godot if it only lives in another account's folders.
# 3. Moves every Unity and Godot project saved in the other accounts into the CREATE account's Documents.
# 4. Copies the Unity Hub and Godot project lists into CREATE so the moved projects show up there.
# Nothing is overwritten. Safe to run again; it only moves projects that are still in the other accounts.
& {
    $StudentUser = 'CREATE'

    # ==================== SETTINGS ====================
    # The versions every centre uses. Missing ones are downloaded from the official sites below, unless an
    # Installers folder next to these scripts already has the file (handy with slow internet: copy them there once).
    $GodotVersion   = '4.7.2'
    $GodotZipSha512 = '83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993'   # from Godot's SHA512-SUMS.txt
    # ==================================================
    $hubUrl    = 'https://public-cdn.cloud.unity3d.com/hub/prod/UnityHubSetup.exe'
    $godotZipName = "Godot_v$GodotVersion-stable_win64.exe.zip"
    $godotUrl  = "https://github.com/godotengine/godot/releases/download/$GodotVersion-stable/$godotZipName"
    $kitFolder = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
    $installerFolder = Join-Path $kitFolder 'Installers'
    $downloadFolder = Join-Path $env:ProgramData 'CodeNinjasBC\Downloads'

    # Finds an installer in the Installers folder, or downloads it. Returns its path, or nothing if it fails.
    function Get-Installer($pattern, $url, $fileName) {
        $local = Get-ChildItem -Path $installerFolder -Filter $pattern -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($local) { return $local.FullName }
        New-Item -ItemType Directory -Path $downloadFolder -Force | Out-Null
        $dest = Join-Path $downloadFolder $fileName
        Say "   Downloading $fileName (this can take a while)..."
        $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
        if (Test-Path $curl) {
            & $curl -L --fail --retry 3 --silent --show-error -o $dest $url
        } else {
            $oldProgress = $ProgressPreference
            $ProgressPreference = 'SilentlyContinue'
            try { Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing } catch { Say "   $($_.Exception.Message)" Yellow }
            $ProgressPreference = $oldProgress
        }
        if (Test-Path $dest) { return $dest }
        Say "   Could not download $fileName. Check the internet, or put the file in the Installers folder." Yellow
        return $null
    }
    # True only if the file has a valid digital signature from Unity
    function Test-UnitySigned($path) {
        $sig = Get-AuthenticodeSignature -FilePath $path
        return ($sig.Status -eq 'Valid' -and $sig.SignerCertificate.Subject -match 'Unity Technologies')
    }

    function Say($text, $color) {
        if (-not $color) { $color = 'White' }
        Write-Host $text -ForegroundColor $color
    }
    function Write-NoBom($path, $text) {
        New-Item -ItemType Directory -Path (Split-Path $path) -Force | Out-Null
        [IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding $false))
    }
    function Replace-Text($text, $old, $new) {
        return [regex]::Replace($text, [regex]::Escape($old), $new.Replace('$', '$$'), 'IgnoreCase')
    }

    Say ''
    Say '=== Code Ninjas BC: installing and moving Unity and Godot into the CREATE account ===' Cyan

    $me = [Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Say 'STOPPED: not running as administrator. Right click 2 Admin setup.cmd and choose Run as administrator.' Red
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
        Say "STOPPED: $StudentUser has never signed in on this PC. Sign in to $StudentUser once first." Red
        return
    }
    if (Get-Process -Name 'Unity', 'Unity Hub', 'Godot*' -ErrorAction SilentlyContinue) {
        Say 'STOPPED: Unity, Unity Hub or Godot is open. Close them, then run this again.' Red
        return
    }

    $createHome = $studentProfile.LocalPath
    $usersRoot = Join-Path $env:SystemDrive 'Users'
    $otherProfiles = @(Get-CimInstance -ClassName Win32_UserProfile | Where-Object { -not $_.Special -and $_.SID -ne $sid -and $_.LocalPath -like "$usersRoot\*" })

    # Folders inside each other account to search (everything except the hidden AppData folder)
    $searchFolders = @()
    foreach ($p in $otherProfiles) {
        $searchFolders += Get-ChildItem -Path $p.LocalPath -Directory -Force -ErrorAction SilentlyContinue | Where-Object {
            ($_.Name -notin @('AppData', 'Application Data', 'Local Settings')) -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
        } | ForEach-Object { [pscustomobject]@{ Folder = $_.FullName; Owner = (Split-Path $p.LocalPath -Leaf); Home = $p.LocalPath } }
    }

    # ---------- 0. Install anything missing ----------
    Say ''
    Say "0. Installing what is missing (Unity Hub, Godot $GodotVersion)" Cyan

    # Unity Hub (for every account)
    if (Test-Path "$env:ProgramFiles\Unity Hub\Unity Hub.exe") {
        Say '   Unity Hub is already installed.' Green
    } else {
        $hubSetup = Get-Installer 'UnityHubSetup*.exe' $hubUrl 'UnityHubSetup.exe'
        if ($hubSetup -and -not (Test-UnitySigned $hubSetup)) {
            Say '   STOPPED installing Unity Hub: the installer is not signed by Unity, so it was not run.' Red
        } elseif ($hubSetup) {
            Say '   Installing Unity Hub (about 1 minute)...'
            Start-Process -FilePath $hubSetup -ArgumentList '/S' -Wait
            if (Test-Path "$env:ProgramFiles\Unity Hub\Unity Hub.exe") { Say '   Unity Hub installed.' Green } else { Say '   Unity Hub did not install. Run UnityHubSetup.exe by hand and choose all users.' Yellow }
        }
    }

    # Godot, in C:\Program Files\Godot
    $godotTarget = Join-Path $env:ProgramFiles 'Godot'
    if (Get-ChildItem -Path $godotTarget -Filter "Godot_v$GodotVersion*.exe" -File -ErrorAction SilentlyContinue) {
        Say "   Godot $GodotVersion is already installed." Green
    } else {
        $godotExes = @(Get-ChildItem -Path $installerFolder -Filter "Godot_v$GodotVersion*.exe" -File -ErrorAction SilentlyContinue)
        New-Item -ItemType Directory -Path $godotTarget -Force | Out-Null
        if ($godotExes.Count -gt 0) {
            # the program, plus its _console file if it is there
            $godotExes | Copy-Item -Destination $godotTarget -Force
        } else {
            $godotZip = Get-Installer $godotZipName $godotUrl $godotZipName
            if ($godotZip -and (Get-FileHash -Path $godotZip -Algorithm SHA512).Hash -ne $GodotZipSha512.ToUpper()) {
                Say "   STOPPED installing Godot: the download does not match Godot's published checksum, so it was not used." Red
            } elseif ($godotZip) {
                $unzip = Join-Path $env:TEMP ('CodeNinjasGodot' + [guid]::NewGuid().ToString('N'))
                Expand-Archive -Path $godotZip -DestinationPath $unzip -Force
                Get-ChildItem -Path $unzip -Recurse -Filter '*.exe' -File | Copy-Item -Destination $godotTarget -Force
                Remove-Item -Path $unzip -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
        if (Get-ChildItem -Path $godotTarget -Filter "Godot_v$GodotVersion*.exe" -File -ErrorAction SilentlyContinue) { Say "   Godot $GodotVersion installed in C:\Program Files\Godot." Green } else { Say "   Godot $GodotVersion did not install." Yellow }
    }
    # Remove the downloads once used
    Remove-Item -Path $downloadFolder -Recurse -Force -ErrorAction SilentlyContinue

    # ---------- 1. Unity Hub and editors ----------
    Say ''
    Say '1. Unity' Cyan
    $hubForAll = Test-Path "$env:ProgramFiles\Unity Hub\Unity Hub.exe"
    $hubForOne = $otherProfiles | ForEach-Object { Join-Path $_.LocalPath 'AppData\Local\Programs\Unity Hub\Unity Hub.exe' } | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($hubForAll) {
        Say '   Unity Hub is installed for every account.' Green
    } elseif ($hubForOne) {
        Say '   ACTION NEEDED: Unity Hub is installed for the admin account only. Reinstall it from unity.com/download and choose all users.' Yellow
    } else {
        Say '   Unity Hub is not installed on this PC.' Yellow
    }
    $editors = @(Get-ChildItem -Path "$env:ProgramFiles\Unity\Hub\Editor" -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'Editor\Unity.exe') })
    if ($editors.Count -gt 0) {
        Say ('   Unity editors for every account: ' + (($editors | ForEach-Object { $_.Name }) -join ', ')) Green
    } elseif ($hubForAll -or $hubForOne) {
        Say '   ACTION NEEDED: no Unity editor found in C:\Program Files\Unity\Hub\Editor. Install one from Unity Hub (Installs, Install Editor).' Yellow
    }

    # ---------- 2. Godot program ----------
    Say ''
    Say '2. Godot' Cyan
    $godotDir = Join-Path $env:ProgramFiles 'Godot'
    $godotHere = @(Get-ChildItem -Path $godotDir -Recurse -Filter 'Godot*.exe' -File -ErrorAction SilentlyContinue)
    if ($godotHere.Count -gt 0) {
        Say ('   Godot is already in C:\Program Files\Godot: ' + (($godotHere | ForEach-Object { $_.Name }) -join ', ')) Green
    } else {
        $found = @()
        foreach ($s in $searchFolders) {
            $found += @(Get-ChildItem -Path $s.Folder -Recurse -Filter 'Godot*.exe' -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*console*' })
        }
        $copied = @()
        foreach ($exe in $found) {
            if ($copied -contains $exe.Name) { continue }
            New-Item -ItemType Directory -Path $godotDir -Force | Out-Null
            if (Test-Path (Join-Path $exe.DirectoryName 'GodotSharp')) {
                # .NET version: copy its whole folder
                & robocopy.exe $exe.DirectoryName (Join-Path $godotDir $exe.Directory.Name) /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
            } else {
                Copy-Item -Path $exe.FullName -Destination $godotDir -Force
                $console = Join-Path $exe.DirectoryName ($exe.BaseName + '_console.exe')
                if (Test-Path $console) { Copy-Item -Path $console -Destination $godotDir -Force }
            }
            $copied += $exe.Name
            Say ('   Copied ' + $exe.FullName + ' to C:\Program Files\Godot') Green
        }
        if ($copied.Count -eq 0) { Say '   Godot was not found on this PC.' Yellow }
    }

    # ---------- 3. Move Unity and Godot projects ----------
    Say ''
    Say '3. Projects' Cyan
    $moves = @()
    $problems = 0
    function Move-Project($source, $destinationRoot, $owner, $kind) {
        New-Item -ItemType Directory -Path $destinationRoot -Force | Out-Null
        $name = Split-Path $source -Leaf
        $target = Join-Path $destinationRoot $name
        $n = 2
        while (Test-Path $target) {
            $target = Join-Path $destinationRoot ($name + ' (from ' + $owner + $(if ($n -gt 2) { ' ' + ($n - 1) } else { '' }) + ')')
            $n++
        }
        Say ('   Moving ' + $kind + ' project ' + $source) White
        & robocopy.exe $source $target /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
        return [pscustomobject]@{ Old = $source; New = $target; Kind = $kind; Ok = ($LASTEXITCODE -lt 8) }
    }

    $unityDest = Join-Path $createHome 'Documents\Unity Projects'
    $godotDest = Join-Path $createHome 'Documents\Godot Projects'
    foreach ($s in $searchFolders) {
        $unityFound = @(Get-ChildItem -Path $s.Folder -Recurse -Filter 'ProjectVersion.txt' -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Directory.Name -eq 'ProjectSettings' -and $_.FullName -notlike '*\Library\*' } |
            ForEach-Object { $_.Directory.Parent.FullName } | Where-Object { Test-Path (Join-Path $_ 'Assets') } | Sort-Object -Unique)
        $godotFound = @(Get-ChildItem -Path $s.Folder -Recurse -Filter 'project.godot' -File -ErrorAction SilentlyContinue |
            ForEach-Object { $_.DirectoryName } | Sort-Object -Unique)
        foreach ($proj in $unityFound) {
            if (-not (Test-Path $proj)) { continue }
            $m = Move-Project $proj $unityDest $s.Owner 'Unity'
            $m | Add-Member -NotePropertyName Home -NotePropertyValue $s.Home
            $moves += $m
        }
        foreach ($proj in $godotFound) {
            if (-not (Test-Path $proj)) { continue }
            if ($moves | Where-Object { $proj -like ($_.Old + '\*') }) { continue }
            $m = Move-Project $proj $godotDest $s.Owner 'Godot'
            $m | Add-Member -NotePropertyName Home -NotePropertyValue $s.Home
            $moves += $m
        }
    }
    foreach ($m in $moves) {
        if ($m.Ok) { Say ('   ' + $m.Kind + ': now in ' + $m.New) Green }
        else { $problems++; Say ('   Some files of ' + $m.Old + ' could not be moved. The rest is in ' + $m.New) Yellow }
    }
    if ($moves.Count -eq 0) { Say '   No Unity or Godot projects found in the other accounts.' Green }

    # ---------- 4. Project lists for Unity Hub and Godot ----------
    Say ''
    Say '4. Project lists' Cyan
    $lists = @(
        @{ Kind = 'Unity'; File = 'AppData\Roaming\UnityHub\projects-v1.json'; Label = 'Unity Hub' }
        @{ Kind = 'Godot'; File = 'AppData\Roaming\Godot\projects.cfg'; Label = 'Godot' }
    )
    foreach ($l in $lists) {
        $kindMoves = @($moves | Where-Object { $_.Kind -eq $l.Kind } | Sort-Object { $_.Old.Length } -Descending)
        if ($kindMoves.Count -eq 0) { continue }
        $createList = Join-Path $createHome $l.File
        $sourceList = $kindMoves | ForEach-Object { Join-Path $_.Home $l.File } | Where-Object { Test-Path $_ } | Select-Object -First 1
        if (Test-Path $createList) {
            Say ('   CREATE already has its own ' + $l.Label + ' list, so it was left alone. Add the moved projects in ' + $l.Label + '.') Yellow
        } elseif (-not $sourceList) {
            Say ('   No ' + $l.Label + ' list found in the old account. In CREATE, add the projects from Documents in ' + $l.Label + '.') Yellow
        } else {
            try {
                $text = [IO.File]::ReadAllText($sourceList)
                foreach ($m in $kindMoves) {
                    $text = Replace-Text $text ($m.Old.Replace('\', '\\')) ($m.New.Replace('\', '\\'))
                    $text = Replace-Text $text ($m.Old.Replace('\', '/')) ($m.New.Replace('\', '/'))
                }
                Write-NoBom $createList $text
                Say ('   ' + $l.Label + ' project list copied into CREATE.') Green
            } catch {
                Say ('   Could not copy the ' + $l.Label + ' list: ' + $_.Exception.Message) Yellow
            }
        }
    }

    Say ''
    if ($problems -gt 0) {
        Say "Script 4 finished with $problems problem(s). Take a photo of this window and send it to ownership." Yellow
    } else {
        Say 'Script 4 DONE.' Green
    }
}
