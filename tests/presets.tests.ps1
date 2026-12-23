# Pester tests for the preset matrix of windows\firefox-debloat.ps1.
#
# They run against a throwaway APPDATA/LOCALAPPDATA and -PolicyDir, so the real
# profile, policies and registry are never touched.
#
# Usage: Invoke-Pester -Path tests\presets.tests.ps1

BeforeAll {
    $Root = Split-Path -Parent $PSScriptRoot
    $Script = Join-Path (Join-Path $Root 'windows') 'firefox-debloat.ps1'
    $HostExe = (Get-Process -Id $PID).Path

    $Work = Join-Path ([IO.Path]::GetTempPath()) ('pester-debloat-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $ProfileDir = Join-Path $Work 'AppData\Roaming\Mozilla\Firefox\Profiles\pester.default'
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Work 'AppData\Local\Mozilla') -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $ProfileDir 'prefs.js'), 'user_pref("browser.startup.page", 3);')
    $PolicyDir = Join-Path $Work 'policies'

    $SavedAppData = $env:APPDATA
    $SavedLocalAppData = $env:LOCALAPPDATA
    $env:APPDATA = Join-Path $Work 'AppData\Roaming'
    $env:LOCALAPPDATA = Join-Path $Work 'AppData\Local'

    # Runs the script in a separate process, as a user would, and returns the exit code.
    function Invoke-Debloat {
        param([string[]]$Arguments)
        $all = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-PolicyDir', $PolicyDir) + $Arguments
        & $HostExe @all *> $null
        return $LASTEXITCODE
    }

    function Read-UserJs {
        return [IO.File]::ReadAllText((Join-Path $ProfileDir 'user.js'))
    }

    function Read-Policies {
        return [IO.File]::ReadAllText((Join-Path $PolicyDir 'policies.json')) | ConvertFrom-Json
    }
}

AfterAll {
    $env:APPDATA = $SavedAppData
    $env:LOCALAPPDATA = $SavedLocalAppData
    Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction SilentlyContinue
}

Describe 'Preset matrix' {
    It 'quick keeps cookies and history across restarts (Convenience)' {
        Invoke-Debloat @('-UserOnly', '-Preset', 'quick') | Should -Be 0
        $block = Read-UserJs
        $block | Should -Match 'privacy\.clearOnShutdown_v2\.cookiesAndStorage'
        $block | Should -Match 'browser\.sessionstore\.resume_from_crash'
    }

    It 'strict excludes Convenience, so data is cleared on close' {
        Invoke-Debloat @('-UserOnly', '-Preset', 'strict') | Should -Be 0
        $block = Read-UserJs
        $block | Should -Not -Match 'privacy\.clearOnShutdown_v2\.cookiesAndStorage'
        $block | Should -Not -Match 'browser\.sessionstore\.resume_from_crash'
    }

    It 'recommended installs six extensions and no Privacy Badger' {
        Invoke-Debloat @('-SystemOnly', '-Preset', 'recommended') | Should -Be 0
        $extensions = (Read-Policies).policies.ExtensionSettings
        @($extensions.PSObject.Properties).Count | Should -Be 6
        $extensions.PSObject.Properties.Name | Should -Contain 'uBlock0@raymondhill.net'
        $extensions.PSObject.Properties.Name | Should -Not -Contain 'jid1-MnnxcxisBPnSXQ@jetpack'
    }

    It 'recommended disables Firefox accounts' {
        Invoke-Debloat @('-UserOnly', '-Preset', 'recommended') | Should -Be 0
        Read-UserJs | Should -Match 'identity\.fxaccounts\.enabled'
    }

    It 'keep-sync leaves Firefox accounts enabled' {
        Invoke-Debloat @('-UserOnly', '-Preset', 'keep-sync') | Should -Be 0
        Read-UserJs | Should -Not -Match 'identity\.fxaccounts\.enabled'
    }

    It 'rejects an unknown preset' {
        Invoke-Debloat @('-Preview', '-Preset', 'nope') | Should -Not -Be 0
    }
}
