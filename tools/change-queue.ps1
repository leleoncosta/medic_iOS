# Fila de alterações: testa antes de commitar.
# Fluxo: ajuste feito -> `add` roda as verificações; se passar, o conjunto entra na fila (com a impressão digital dos
# arquivos). Nada é commitado até alguém rodar `flush`. Se um arquivo mudar depois de entrar na fila, o `flush` recusa
# e pede `recheck` (nova verificação). Não há Swift no Windows: as verificações abaixo são as que dá para rodar aqui;
# a compilação e os testes de imagem continuam no GitHub Actions (use -WatchCI no flush).
#
# Uso (na raiz do repositório):
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 check
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 add -Message "Descrição do ajuste"
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 status
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 recheck
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 flush [-Push] [-WatchCI]
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 drop -Id 2
#   powershell -ExecutionPolicy Bypass -File tools/change-queue.ps1 baseline   (aceita os valores soltos de hoje)
[CmdletBinding()]
param(
    [Parameter(Position = 0)][ValidateSet('check', 'add', 'status', 'recheck', 'flush', 'drop', 'baseline')][string]$Command = 'status',
    [string]$Message,
    [string[]]$Files,
    [int]$Id,
    [switch]$Push,
    [switch]$WatchCI
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$utf8 = New-Object System.Text.UTF8Encoding($false)
$queueDir = Join-Path $root '.change-queue'
$queueFile = Join-Path $queueDir 'queue.json'
$baselineFile = Join-Path $PSScriptRoot 'check-baseline.txt'
$trailer = 'Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>'

# ---------- git ----------
function Git { param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $out = & git.exe @GitArgs 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE; $ErrorActionPreference = $old
    return [pscustomobject]@{ Code = $code; Out = ($out -join "`n") }
}
function ChangedFiles {
    $r = Git 'status' '--porcelain' '-uall'
    $list = @()
    foreach ($l in ($r.Out -split "`n")) {
        if ($l.Length -lt 4) { continue }
        $p = $l.Substring(3).Trim('"')
        if ($p.Contains(' -> ')) { $parts = $p -split ' -> '; $list += $parts[0].Trim('"'); $list += $parts[1].Trim('"') } else { $list += $p }
    }
    return @($list | Where-Object { $_ -and $_ -notlike '.change-queue/*' } | Select-Object -Unique)
}
function FileHash([string]$rel) {
    $full = Join-Path $root $rel
    if (-not (Test-Path $full)) { return 'DELETED' }
    return (Get-FileHash $full -Algorithm SHA256).Hash
}

# ---------- fila ----------
function ReadQueue {
    if (-not (Test-Path $queueFile)) { return @() }
    $raw = [IO.File]::ReadAllText($queueFile, $utf8)
    if (-not $raw.Trim()) { return @() }
    $items = @(); foreach ($x in (ConvertFrom-Json -InputObject $raw)) { $items += $x }
    return $items
}
function WriteQueue($q) {
    New-Item -ItemType Directory -Force $queueDir | Out-Null
    $json = '[' + ((@($q) | ForEach-Object { ConvertTo-Json -InputObject $_ -Depth 6 }) -join ',') + ']'
    [IO.File]::WriteAllText($queueFile, $json, $utf8)
}

# ---------- verificações ----------
$script:results = @()
function Result([string]$name, [string]$status, [string]$detail) { $script:results += [pscustomobject]@{ Name = $name; Status = $status; Detail = $detail } }
function Norm([string]$s) { return ($s.ToLower() -replace '[-/]', '') }

function CheckTokenData {
    $path = Join-Path $PSScriptRoot 'tokens-data.txt'
    $lines = Get-Content $path -Encoding UTF8 | Where-Object { $_ -and -not $_.StartsWith('#') }
    $need = @{ P = 3; C = 4; N = 3; S = 4; E = 4 }
    $names = @{ P = @{}; C = @{}; N = @{}; S = @{}; E = @{} }
    $errs = @(); $rows = @()
    foreach ($l in $lines) {
        $f = $l.Split('|')
        if (-not $need.ContainsKey($f[0])) { $errs += "tipo desconhecido: $l"; continue }
        if ($f.Count -ne $need[$f[0]]) { $errs += "campos errados (esperado $($need[$f[0]])): $l"; continue }
        if ($names[$f[0]].ContainsKey($f[1])) { $errs += "nome repetido ($($f[0])): $($f[1])" }
        $names[$f[0]][$f[1]] = $true; $rows += , $f
    }
    $pal = @{}; foreach ($n in $names['P'].Keys) { $pal[(Norm $n)] = $true }
    foreach ($f in $rows) {
        switch ($f[0]) {
            'P' { if ($f[2] -notmatch '^#[0-9A-Fa-f]{6}$') { $errs += "P com cor inválida: $($f[1])" } }
            'C' { foreach ($v in @($f[2], $f[3])) {
                    if ($v -match '^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$') { continue }
                    if (-not $pal.ContainsKey((Norm $v))) { $errs += "C usa primitiva que não existe: $($f[1]) -> $v" } } }
            'N' { if ($f[2] -notmatch '^-?[0-9.]+$') { $errs += "N com valor inválido: $($f[1])" } }
            'S' { foreach ($v in @($f[2], $f[3])) {
                    if ($v -match '^-?[0-9.]+$') { continue }
                    if (-not $names['N'].ContainsKey($v)) { $errs += "S usa número que não existe: $($f[1]) -> $v" } } }
            'E' { foreach ($side in @($f[2], $f[3])) {
                    if ($side -eq '-') { continue }
                    foreach ($ly in ($side -split ';')) { if ($ly -notmatch '^(d|i),-?[0-9.]+,-?[0-9.]+,[0-9.]+,[0-9.]+,(000000|FFFFFF),[0-9.]+$') { $errs += "E com camada inválida: $($f[1]) -> $ly" } } } }
        }
    }
    if ($errs.Count) { Result 'tokens-data.txt: formato e referências' 'FAIL' ($errs[0..([Math]::Min(4, $errs.Count - 1))] -join '; ') }
    else { Result 'tokens-data.txt: formato e referências' 'OK' "$($rows.Count) linhas" }
}

function CheckGeneratedDrift {
    $targets = @(Get-ChildItem (Join-Path $root 'Sources/MedicDesignSystem/Tokens') -Filter 'Medic*.swift') + @(Get-Item (Join-Path $root 'tokens/tokens.json'))
    $before = @{}; foreach ($t in $targets) { $before[$t.FullName] = (Get-FileHash $t.FullName).Hash }
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'generate-tokens.ps1') 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { Result 'Geradores de tokens' 'FAIL' ($out -join ' '); return }
    $changed = @()
    foreach ($t in (@(Get-ChildItem (Join-Path $root 'Sources/MedicDesignSystem/Tokens') -Filter 'Medic*.swift') + @(Get-Item (Join-Path $root 'tokens/tokens.json')))) {
        if ((-not $before.ContainsKey($t.FullName)) -or ($before[$t.FullName] -ne (Get-FileHash $t.FullName).Hash)) { $changed += $t.Name }
    }
    if ($changed.Count) { Result 'Arquivos gerados em dia' 'WARN' "estavam fora de sincronia e foram regenerados: $($changed -join ', ') (revise o diff)" }
    else { Result 'Arquivos gerados em dia' 'OK' ($out -join ' ') }
}

function CheckLooseValues {
    $patterns = @(
        '\.font\(\.system\(size: [0-9]',
        'Color\(hex:',
        'Color\.(black|white)',
        '\.(black|white)\.opacity',
        'cornerRadius: [0-9]',
        '\.padding\((\.[a-z]+, )?[0-9]',
        '(HStack|VStack|ZStack|LazyVStack|LazyHStack)\([^)]*spacing: [0-9]'
    )
    $found = @()
    foreach ($f in (Get-ChildItem (Join-Path $root 'Sources/MedicDesignSystem/Components') -Filter '*.swift')) {
        $n = 0
        foreach ($line in (Get-Content $f.FullName -Encoding UTF8)) {
            $n++
            foreach ($p in $patterns) { if ($line -match $p) { $found += "$($f.Name)|$($line.Trim())"; break } }
        }
    }
    if ($Command -eq 'baseline') {
        [IO.File]::WriteAllLines($baselineFile, [string[]]($found | Sort-Object), $utf8)
        Result 'Linha de base de valores soltos' 'OK' "$($found.Count) linhas gravadas em tools/check-baseline.txt"; return
    }
    $base = @{}
    if (Test-Path $baselineFile) { foreach ($b in (Get-Content $baselineFile -Encoding UTF8)) { if ($b) { $base[$b] = 1 + [int]$base[$b] } } }
    $new = @()
    foreach ($x in $found) { if ($base.ContainsKey($x) -and $base[$x] -gt 0) { $base[$x]-- } else { $new += $x } }
    if ($new.Count) { Result 'Sem valores soltos novos nos componentes' 'FAIL' ("$($new.Count) novo(s): " + ($new[0..([Math]::Min(2, $new.Count - 1))] -join ' || ') + ' (use tokens; se for exceção decidida, rode baseline)') }
    else { Result 'Sem valores soltos novos nos componentes' 'OK' "$($found.Count) conhecidos na linha de base" }
}

function CheckComponentCoverage {
    $tests = [IO.File]::ReadAllText((Join-Path $root 'Tests/MedicDesignSystemTests/ComponentSnapshotTests.swift'))
    $readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'))
    $agents = [IO.File]::ReadAllText((Join-Path $root 'AGENTS.md'))
    $noTemplate = @('MedicIcon', 'MedicCard'); $noTest = @('MedicIcon')
    $miss = @(); $count = 0
    foreach ($f in (Get-ChildItem (Join-Path $root 'Sources/MedicDesignSystem/Components') -Filter '*.swift')) {
        $src = [IO.File]::ReadAllText($f.FullName)
        foreach ($m in [regex]::Matches($src, 'public struct (Medic\w+)(<[^>]*>)?\s*:\s*View')) {
            $name = $m.Groups[1].Value; $count++
            if (($noTest -notcontains $name) -and ($tests -notmatch "\b$name\b")) { $miss += "$name sem teste" }
            if ($readme -notmatch "``$name``") { $miss += "$name fora da tabela do README" }
            if ($agents -notmatch "$name\(") { if ($agents -notmatch "``$name") { $miss += "$name fora do AGENTS.md" } }
            if (($noTemplate -notcontains $name) -and -not (Test-Path (Join-Path $root "figma/components/$name.figma.ts"))) { $miss += "$name sem template Code Connect" }
        }
    }
    if ($miss.Count) { Result 'Componentes: teste, README, AGENTS e Code Connect' 'FAIL' ($miss[0..([Math]::Min(4, $miss.Count - 1))] -join '; ') }
    else { Result 'Componentes: teste, README, AGENTS e Code Connect' 'OK' "$count componentes" }
}

function CheckSwiftBraces {
    $bad = @()
    foreach ($f in (Get-ChildItem (Join-Path $root 'Sources'), (Join-Path $root 'Tests') -Recurse -Filter '*.swift')) {
        $t = [IO.File]::ReadAllText($f.FullName)
        $t = [regex]::Replace($t, '//[^\n]*', '')
        $o = ([regex]::Matches($t, '\{')).Count; $c = ([regex]::Matches($t, '\}')).Count
        $p1 = ([regex]::Matches($t, '\(')).Count; $p2 = ([regex]::Matches($t, '\)')).Count
        if ($o -ne $c -or $p1 -ne $p2) { $bad += "$($f.Name) {$o/$c} ($p1/$p2)" }
    }
    if ($bad.Count) { Result 'Swift: chaves e parênteses balanceados' 'FAIL' ($bad -join '; ') }
    else { Result 'Swift: chaves e parênteses balanceados' 'OK' 'todos os arquivos' }
}

function RunChecks {
    $script:results = @()
    CheckTokenData
    CheckGeneratedDrift
    CheckLooseValues
    if ($Command -ne 'baseline') { CheckComponentCoverage; CheckSwiftBraces }
    foreach ($r in $script:results) {
        $color = switch ($r.Status) { 'OK' { 'Green' } 'WARN' { 'Yellow' } default { 'Red' } }
        Write-Host ("[{0,-4}] {1}: {2}" -f $r.Status, $r.Name, $r.Detail) -ForegroundColor $color
    }
    return (@($script:results | Where-Object { $_.Status -eq 'FAIL' }).Count -eq 0)
}

# ---------- comandos ----------
switch ($Command) {
    'check' { if (RunChecks) { Write-Host 'Verificações passaram.' -ForegroundColor Green } else { Write-Host 'Verificações falharam: nada entra na fila.' -ForegroundColor Red; exit 1 } }
    'baseline' { [void](RunChecks) }
    'add' {
        if (-not $Message) { Write-Host 'Informe -Message "descrição do ajuste".' -ForegroundColor Red; exit 1 }
        if (-not (RunChecks)) { Write-Host 'Verificações falharam: nada entrou na fila.' -ForegroundColor Red; exit 1 }
        $q = @(ReadQueue)
        $queued = @{}; foreach ($e in $q) { foreach ($f in @($e.files)) { $queued[$f.path] = $e.id } }
        $list = if ($Files) { @($Files | ForEach-Object { $_.Replace('\', '/') }) } else { ChangedFiles }
        $new = @(); $refreshed = @()
        foreach ($p in $list) { if ($queued.ContainsKey($p)) { $refreshed += $p } else { $new += $p } }
        foreach ($e in $q) { foreach ($f in @($e.files)) { if ($refreshed -contains $f.path) { $f.hash = FileHash $f.path } } }
        if ($new.Count -eq 0 -and $refreshed.Count -eq 0) { Write-Host 'Nenhum arquivo alterado para enfileirar.' -ForegroundColor Yellow; WriteQueue $q; exit 0 }
        if ($new.Count) {
            $nextId = if ($q.Count) { ([int](($q | Measure-Object -Property id -Maximum).Maximum)) + 1 } else { 1 }
            $entry = [pscustomobject]@{
                id = $nextId; message = $Message; added = (Get-Date).ToString('s')
                checks = @($script:results | ForEach-Object { "$($_.Status) $($_.Name)" })
                files = @($new | ForEach-Object { [pscustomobject]@{ path = $_; hash = (FileHash $_) } })
            }
            $q += $entry
            Write-Host "Entrou na fila: #$nextId com $($new.Count) arquivo(s)." -ForegroundColor Green
        }
        if ($refreshed.Count) { Write-Host "Já estavam na fila (impressão digital atualizada): $($refreshed -join ', ')" -ForegroundColor Yellow }
        WriteQueue $q
    }
    'status' {
        $q = @(ReadQueue)
        if ($q.Count -eq 0) { Write-Host 'Fila vazia.' }
        foreach ($e in $q) {
            $stale = @($e.files | Where-Object { (FileHash $_.path) -ne $_.hash })
            $flag = if ($stale.Count) { "MUDOU depois do teste: $($stale.path -join ', ')" } else { 'testado e em dia' }
            Write-Host "#$($e.id) $($e.message)  [$flag]"
            foreach ($f in @($e.files)) { Write-Host "    $($f.path)" }
        }
        $queued = @{}; foreach ($e in $q) { foreach ($f in @($e.files)) { $queued[$f.path] = 1 } }
        $loose = @(ChangedFiles | Where-Object { -not $queued.ContainsKey($_) })
        if ($loose.Count) { Write-Host "Fora da fila ($($loose.Count)): $($loose -join ', ')" -ForegroundColor Yellow }
    }
    'recheck' {
        $q = @(ReadQueue)
        if (-not (RunChecks)) { Write-Host 'Verificações falharam: a fila não foi atualizada.' -ForegroundColor Red; exit 1 }
        foreach ($e in $q) { foreach ($f in @($e.files)) { $f.hash = FileHash $f.path } }
        WriteQueue $q
        Write-Host 'Fila retestada e impressões digitais atualizadas.' -ForegroundColor Green
    }
    'drop' {
        $q = @(ReadQueue)
        if (-not ($q | Where-Object { $_.id -eq $Id })) { Write-Host "Não há #$Id na fila." -ForegroundColor Red; exit 1 }
        WriteQueue @($q | Where-Object { $_.id -ne $Id })
        Write-Host "Removido #$Id da fila (os arquivos continuam alterados, sem commit)." -ForegroundColor Yellow
    }
    'flush' {
        $q = @(ReadQueue)
        if ($q.Count -eq 0) { Write-Host 'Fila vazia: nada a commitar.'; exit 0 }
        foreach ($e in $q) {
            $stale = @($e.files | Where-Object { (FileHash $_.path) -ne $_.hash })
            if ($stale.Count) { Write-Host "#$($e.id) mudou depois do teste ($($stale.path -join ', ')). Rode recheck antes do flush." -ForegroundColor Red; exit 1 }
        }
        foreach ($e in $q) {
            $paths = @($e.files | ForEach-Object { $_.path })
            $r = Git 'add' '--' @paths
            if ($r.Code -ne 0) { Write-Host "git add falhou em #$($e.id): $($r.Out)" -ForegroundColor Red; exit 1 }
            $msgFile = Join-Path $queueDir "msg-$($e.id).txt"
            [IO.File]::WriteAllText($msgFile, "$($e.message)`n`n$trailer`n", $utf8)
            $r = Git 'commit' '-F' $msgFile
            Remove-Item $msgFile -Force
            if ($r.Code -ne 0) { Write-Host "git commit falhou em #$($e.id): $($r.Out)" -ForegroundColor Red; exit 1 }
            Write-Host "Commit de #$($e.id): $($e.message)" -ForegroundColor Green
        }
        WriteQueue @()
        if ($Push) {
            $r = Git 'push'
            if ($r.Code -ne 0) { Write-Host "git push falhou: $($r.Out)" -ForegroundColor Red; exit 1 }
            $sha = (Git 'rev-parse' 'HEAD').Out.Trim()
            Write-Host "Enviado: $($sha.Substring(0, 7))" -ForegroundColor Green
            if ($WatchCI) {
                $url = (Git 'remote' 'get-url' 'origin').Out.Trim()
                if ($url -match 'github\.com[:/](.+?)(\.git)?$') {
                    $slug = $Matches[1]; $deadline = (Get-Date).AddMinutes(20); $run = $null
                    while ((Get-Date) -lt $deadline) {
                        Start-Sleep -Seconds 20
                        $runs = (Invoke-RestMethod "https://api.github.com/repos/$slug/actions/runs?head_sha=$sha" -Headers @{ 'User-Agent' = 'change-queue' }).workflow_runs
                        if ($runs) { $run = $runs[0]; Write-Host "CI #$($run.run_number): $($run.status) $($run.conclusion)"; if ($run.status -eq 'completed') { break } }
                    }
                    if ($run -and $run.conclusion -eq 'success') { Write-Host 'CI verde.' -ForegroundColor Green }
                    elseif ($run) { Write-Host "CI terminou como '$($run.conclusion)': $($run.html_url)" -ForegroundColor Red; exit 1 }
                    else { Write-Host 'Nenhuma execução do CI encontrada para este commit.' -ForegroundColor Yellow }
                } else { Write-Host 'Remoto origin não é do GitHub: CI não consultado.' -ForegroundColor Yellow }
            }
        } else { Write-Host 'Commits criados localmente; nada foi enviado (use -Push).' -ForegroundColor Yellow }
    }
}
