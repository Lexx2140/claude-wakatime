# Claude Code hook: sends a WakaTime heartbeat on prompt, tool use and reply.
# Never blocks or fails Claude: wakatime-cli runs detached and all errors are swallowed.
try {
    $in = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $cwd = [string]$in.cwd
    if (-not $cwd) { exit 0 }

    if ($cwd -match 'scratch-workspaces') {
        $project = 'Claude (no folder)'
    } else {
        $dir = $cwd
        while ($dir -and -not (Test-Path (Join-Path $dir '.git'))) { $dir = Split-Path $dir -Parent }
        $project = Split-Path ($(if ($dir) { $dir } else { $cwd })) -Leaf
    }

    $file = [string]$in.tool_input.file_path
    $cliArgs = if ($file) { @('--entity', $file, '--write') } else { @('--entity', 'Claude Code', '--entity-type', 'app') }
    $cliArgs += @('--project', $project, '--category', 'ai coding', '--plugin', 'claude-wakatime/0.1.0')

    if ($env:WAKA_HOOK_DRYRUN) { $cliArgs -join ' | '; exit 0 }
    if ($env:WAKA_HOOK_LOG) { "$(Get-Date -Format o) $($in.hook_event_name) $($cliArgs -join ' | ')" | Add-Content $env:WAKA_HOOK_LOG }

    $quoted = $cliArgs | ForEach-Object { '"' + ($_ -replace '"', '\"') + '"' }
    if ($IsWindows) {
        $cli = Get-ChildItem (Join-Path $HOME '.wakatime') -Filter 'wakatime-cli-windows-*.exe' | Select-Object -First 1
        Start-Process -FilePath $cli.FullName -ArgumentList $quoted -WindowStyle Hidden
    } else {
        Start-Process -FilePath (Join-Path $HOME '.wakatime/wakatime-cli') -ArgumentList $quoted
    }
} catch { }
exit 0
