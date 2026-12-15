# Claims Base Learn pins on Base Sepolia in one run: for each exercise in pins.csv it deploys the solution,
# submits it to that exercise's pin contract (which tests it and mints the soulbound pin to the sender),
# and checks the pin arrived. Pins the wallet already holds are skipped; a failure doesn't stop the rest.
# The private key comes from PRIVATE_KEY in .env (gitignored); without it, a hidden prompt asks for it.
# Usage:  powershell -File scripts\deploy-and-claim.ps1                 (all pins)
#         powershell -File scripts\deploy-and-claim.ps1 -Exercise erc20  (one pin; keys are in pins.csv)
#         -Rpc http://127.0.0.1:8545 runs it against a local fork instead
param([string]$Exercise = 'all', [string]$Rpc = 'https://sepolia.base.org')
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
if (-not (Get-Command cast -ErrorAction SilentlyContinue)) { $env:Path = "$env:USERPROFILE\.foundry\bin;$env:Path" }

$pins = Import-Csv pins.csv
if ($Exercise -ne 'all') {
    $pins = @($pins | Where-Object { $_.key -eq $Exercise })
    if (-not $pins) { throw "Unknown exercise '$Exercise'. Use one of: all, $((Import-Csv pins.csv).key -join ', ')" }
}

$key = $null
if (Test-Path .env) {
    foreach ($line in Get-Content .env) {
        if ($line -match '^\s*PRIVATE_KEY\s*=\s*"?([^"\s#]+)"?') { $key = $Matches[1] }
    }
}
if (-not $key) {
    Write-Host 'No PRIVATE_KEY in .env, asking instead.'
    $secure = Read-Host 'Private key of the wallet that should hold the pins (hidden)' -AsSecureString
    $key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
}
$key = $key.Trim()
if (-not $key.StartsWith('0x')) { $key = '0x' + $key }

$ErrorActionPreference = 'Continue'
$me = (cast wallet address --private-key $key 2>$null)
$ErrorActionPreference = 'Stop'
if (-not $me) { throw 'PRIVATE_KEY is not a valid private key (check .env: PRIVATE_KEY=0x followed by 64 hex characters).' }
$me = "$me".Trim()
Write-Host "Wallet: $me  (Base Sepolia ETH: $(cast balance $me --rpc-url $Rpc --ether))"

Write-Host 'Building contracts...'
$ErrorActionPreference = 'Continue'
forge build 2>&1 | Out-Null
$ErrorActionPreference = 'Stop'
if ($LASTEXITCODE -ne 0) { throw 'forge build failed; run "forge build" to see why.' }

function Get-PinBalance($pin) { "$(cast call $pin 'balanceOf(address)(uint256)' $me --rpc-url $Rpc)".Trim() }

$results = @()
foreach ($p in $pins) {
    Write-Host ''
    Write-Host "== $($p.name)"
    try {
        if ((Get-PinBalance $p.pin) -ne '0') {
            Write-Host 'Already held, skipping.'
            $results += [pscustomobject]@{ Pin = $p.name; Result = 'already held' }
            continue
        }
        $ErrorActionPreference = 'Continue'
        $out = forge create $p.contract --rpc-url $Rpc --private-key $key --broadcast 2>&1 | Out-String
        $ErrorActionPreference = 'Stop'
        $m = [regex]::Match($out, 'Deployed to:\s*(0x[0-9a-fA-F]{40})')
        if (-not $m.Success) { throw "deploy failed: $($out.Trim())" }
        $addr = $m.Groups[1].Value
        Write-Host "Deployed $($p.contract.Split(':')[1]) at $addr"

        $ErrorActionPreference = 'Continue'
        $tx = cast send $p.pin 'testContract(address)' $addr --rpc-url $Rpc --private-key $key --json 2>&1 | Out-String
        $ErrorActionPreference = 'Stop'
        try { $txj = $tx | ConvertFrom-Json } catch { throw "submit failed: $($tx.Trim())" }
        Write-Host "Submitted, tx $($txj.transactionHash) status $($txj.status)"

        if ((Get-PinBalance $p.pin) -ne '0') {
            Write-Host 'Pin received.'
            $results += [pscustomobject]@{ Pin = $p.name; Result = 'CLAIMED' }
        } else {
            Write-Host 'No pin: the tests did not all pass (see the TestSuiteResult event of that tx on the explorer).'
            $results += [pscustomobject]@{ Pin = $p.name; Result = 'FAILED (tests)' }
        }
    } catch {
        $ErrorActionPreference = 'Stop'
        Write-Host "Error: $($_.Exception.Message)"
        $results += [pscustomobject]@{ Pin = $p.name; Result = 'FAILED (error)' }
    }
}

Write-Host ''
Write-Host '== Summary'
$results | Format-Table -AutoSize | Out-String | Write-Host
Write-Host "ETH left: $(cast balance $me --rpc-url $Rpc --ether)"
Write-Host 'Done. Delete .env now if it holds your key.'
