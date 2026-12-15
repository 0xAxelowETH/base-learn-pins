# Deploys a Base Learn exercise solution to Base Sepolia, then submits it to that exercise's pin contract,
# which tests it and mints the (soulbound) pin NFT to the sender.
# The private key comes from PRIVATE_KEY in .env (gitignored); without it, a hidden prompt asks for it.
# Usage (from anywhere):  powershell -File scripts\deploy-and-claim.ps1 -Exercise basic|storage|control
param([Parameter(Mandatory = $true)][ValidateSet('basic', 'storage', 'control')][string]$Exercise)
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
if (-not (Get-Command cast -ErrorAction SilentlyContinue)) { $env:Path = "$env:USERPROFILE\.foundry\bin;$env:Path" }

$Exercises = @{
    basic   = @{ Contract = 'src/BasicMath.sol:BasicMath';             Pin = '0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F'; Name = 'Basic Contracts Pin' }
    storage = @{ Contract = 'src/EmployeeStorage.sol:EmployeeStorage'; Pin = '0x567452C6638c0D2D9778C20a3D59749FDCaa7aB3'; Name = 'Storage Pin' }
    control = @{ Contract = 'src/ControlStructures.sol:ControlStructures'; Pin = '0xF4D953A3976F392aA5509612DEfF395983f22a84'; Name = 'Control Structures Pin' }
}
$ex = $Exercises[$Exercise]
$Rpc = 'https://sepolia.base.org'
$Pin = $ex.Pin

$key = $null
if (Test-Path .env) {
    foreach ($line in Get-Content .env) {
        if ($line -match '^\s*PRIVATE_KEY\s*=\s*"?([^"\s#]+)"?') { $key = $Matches[1] }
    }
}
if (-not $key) {
    Write-Host 'No PRIVATE_KEY in .env, asking instead.'
    $secure = Read-Host 'Private key of the wallet that should hold the pin (hidden)' -AsSecureString
    $key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
}
$key = $key.Trim()
if (-not $key.StartsWith('0x')) { $key = '0x' + $key }

$me = (cast wallet address --private-key $key).Trim()
$bal = cast balance $me --rpc-url $Rpc --ether
Write-Host "Wallet: $me  (Base Sepolia ETH: $bal)"
$has = (cast call $Pin 'balanceOf(address)(uint256)' $me --rpc-url $Rpc).Trim()
if ($has -ne '0') { Write-Host "This wallet already holds the $($ex.Name). Nothing to do."; exit 0 }

forge build | Out-Null
$out = forge create $ex.Contract --rpc-url $Rpc --private-key $key --broadcast
$out | Write-Host
$addr = ($out | Select-String 'Deployed to:\s*(0x[0-9a-fA-F]{40})').Matches[0].Groups[1].Value
if (-not $addr) { throw 'Could not read the deployed address.' }

Write-Host "Submitting $addr to the $($ex.Name) contract..."
$tx = cast send $Pin 'testContract(address)' $addr --rpc-url $Rpc --private-key $key --json | ConvertFrom-Json
Write-Host "Tx $($tx.transactionHash) status $($tx.status)"
$has = (cast call $Pin 'balanceOf(address)(uint256)' $me --rpc-url $Rpc).Trim()
Write-Host "$($ex.Name) balance: $has"
