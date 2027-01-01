# NB Below should be idempotent

function mklink {
	# enable permission before running mklink (or win developer mode)
    cmd /c mklink $args
}

function Install-When-Unavailable {
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$CommandName,

        [Parameter(Mandatory = $true, Position = 1)]
        [ScriptBlock]$InstallScript
    )

    if (-not (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
        Write-Host "'$CommandName' not found. Running install command..." -ForegroundColor Yellow
        
        # Execute the passed script block
        & $InstallScript
    }
    else {
        Write-Host "'$CommandName' is already installed." -ForegroundColor Green
    }
}


# vi mode
Install-Module -Name PSReadLine -Scope CurrentUser -AllowClobber -Force

# install x-cmd
Install-When-Unavailable "x" { [System.Text.Encoding]::GetEncoding("utf-8").GetString($(Invoke-WebRequest -Uri "https://get.x-cmd.com/x-cmd.ps1").RawContentStream.ToArray()) | Invoke-Expression }

# install scoop (`x scoop` is just a wrapper over scoop)
Install-When-Unavailable "scoop" {
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
}

# setup pkgs in scoop
$scoopUrl = "https://raw.githubusercontent.com/zfwf/dotfiles/refs/heads/main/scoop.json"

try {
    $tempFile = "$env:TEMP\scoopfile.json"
    Invoke-RestMethod -Uri $scoopUrl -OutFile $tempFile -ErrorAction Stop
    scoop import $tempFile
    Remove-Item $tempFile -ErrorAction SilentlyContinue
}
catch {
    Write-Warning "Scoop import file unavailable at $scoopUrl. Continuing..."
}

# update path for scoop shims
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")

# setup dotfiles
if (-not (Test-Path "$HOME/.cfg")) {
    [System.Text.Encoding]::GetEncoding("utf-8").GetString($(Invoke-WebRequest -Uri "https://raw.githubusercontent.com/zfwf/dotfiles/refs/heads/main/install/setup-dotfiles.sh").RawContentStream.ToArray()) | Invoke-Expression
}

# setup git config
if (-not (Test-Path "$HOME/.gitconfig")) {
    mklink "$env:USERPROFILE\.gitconfig" "$env:USERPROFILE\.gitconfig_win"
}

# setup profile for PS5+
if (-not (Test-Path "$env:USERPROFILE/Documents/PowerShell")) {
    # create Documents\PowerShell directory
    New-Item -Path "$env:USERPROFILE/Documents/PowerShell" -ItemType Directory -Force | Out-Null
    # create a symlink to the PowerShell profile
    mklink "$env:USERPROFILE\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" "$env:USERPROFILE\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
    mklink "$env:APPDATA\zed\settings.json" "$env:USERPROFILE\.config\zed\settings.json"
}

# setup profile for zed
if (-not (Test-Path "$env:APPDATA/zed")) {
    # create zed config directory
    New-Item -Path "$env:APPDATA/zed" -ItemType Directory -Force | Out-Null
    # create a symlink to the PowerShell profile
    mklink "$env:APPDATA\zed\settings.json" "$env:USERPROFILE\.config\zed\settings.json"
    mklink "$env:APPDATA\zed\keymap.json" "$env:USERPROFILE\.config\zed\keymap.json"
}
