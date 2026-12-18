<#
.SYNOPSIS
PowerShell runner for standalone skill repository api-golang-concurrency-services.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/api-golang-concurrency-services'
)

$ErrorActionPreference = 'Stop'
$SkillId = '039'
$SkillSlug = 'api-golang-concurrency-services'
$RepoUrl = 'https://github.com/vbc-official/api-golang-concurrency-services.git'

$RequiredInputs = @(
    @{ Field = 'Service Workload'; Detail = 'HTTP/gRPC handlers, fan-out downstream calls, or background worker pipelines.' },
    @{ Field = 'Timeout Budgets'; Detail = 'ReadHeaderTimeout, ReadTimeout, WriteTimeout, IdleTimeout, and per-RPC context deadlines.' },
    @{ Field = 'Concurrency Limits'; Detail = 'Max concurrent workers (errgroup.SetLimit / semaphore) and channel buffer sizes.' },
    @{ Field = 'Go Toolchain'; Detail = 'Go 1.22+ (enhanced http.ServeMux routing, log/slog, errors.Is/As).' }
)
$Checklist = @(
    'Hardened http.Server and http.Client configurations with explicit timeouts.',
    'Bounded errgroup / worker-pool implementations respecting ctx.Done().',
    'Structured log/slog logging and %w error-wrapping conventions.',
    'go test -race and goleak verification passing.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Idiomatic Go Backend Services, Context Timeouts, and Channels'
            Category = 'Backend & API Architecture'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
