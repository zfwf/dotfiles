# x-cmd
if (Test-Path "$HOME\.x-cmd.root\local\data\pwsh\_index.ps1") { Set-ExecutionPolicy Bypass -Scope Process; . "$HOME\.x-cmd.root\local\data\pwsh\_index.ps1" };  # boot up x-cmd.

# enable vi mode
Set-PSReadLineOption -EditMode Vi

# jk esc in vi mode start
Set-PSReadLineKeyHandler -Chord 'j' -ScriptBlock {
    if ([Microsoft.PowerShell.PSConsoleReadLine]::InViInsertMode()) {
        $next = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        if ($next.Character -eq 'k') { [Microsoft.PowerShell.PSConsoleReadLine]::ViCommandMode() }
        else { [Microsoft.PowerShell.PSConsoleReadLine]::Insert('j' + $next.Character) }
    }
}
# jk esc in vi mode end

# set vi mode indicator
Set-PSReadLineOption -ViModeIndicator Cursor


# override git so when using git in home directory, set --git-dir as $HOME/.cfg and --work-tree as $HOME
function git {
    $updatedArgs = $args

    # if current directory is home directory, set git config to use $HOME\.cfg as git directory
    if ($PWD.Path -eq $HOME) {
        $gitDir = "$HOME\.cfg"
        $workTree = $HOME
        # add --git-dir and --work-tree to the args
        $updatedArgs = @("--git-dir=$gitDir", "--work-tree=$workTree") + $updatedArgs
    }

    if (($updatedArgs -contains "push") -and ($updatedArgs -notcontains "--help")) {
        $updatedArgs = $updatedArgs + @("-u")
    }

    & git.exe @updatedArgs
}


function gst { git status @args }
function ga { git add @args }
function gaa { git add --all }
function gcm { git commit -m @args }
function gcam { git commit -avm @args }
function gcn { git commit -v --no-edit --amend @args }
function gcan { git commit -av --no-edit --amend @args }
function gco { git checkout @args }
Remove-Item Alias:gp -Force -ErrorAction SilentlyContinue
function gp { git push @args }
function gpf { git push --force-with-lease @args }
function gl { git pull @args }
function gd { git diff @args }
function glog { git log --oneline --graph --decorate @args }
function grb { git rebase @args }
function gsta { git stash @args }
function gchp { git cherry-pick @args }


# starship
if (Get-Command "starship.exe" -ErrorAction SilentlyContinue) {
    $ENV:STARSHIP_CONFIG = "$HOME\.config\starship.toml"
    Invoke-Expression (&starship init powershell)
}
