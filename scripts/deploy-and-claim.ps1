# Deploys BasicMath to Base Sepolia, then submits it to the Base Learn
# "Basic Contracts Pin" contract, which mints the pin NFT to the sender.
# The private key comes from PRIVATE_KEY in .env (gitignored); without it, a hidden prompt asks for it.
# Run from the project folder:  powershell -File scripts\deploy-and-claim.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
if (-not (Get-Command cast -ErrorAction SilentlyContinue)) { $env:Path = "$env:USERPROFILE\.foundry\bin;$env:Path" }
$Rpc = 'https://sepolia.base.org'
$Pin = '0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F'

$key = $null
$envFile = Join-Path $PSScriptRoot '..\.env'
if (Test-Path $envFile) {
    foreach ($line in Get-Content $envFile) {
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
if ($has -ne '0') { Write-Host "This wallet already holds $has pin(s). Nothing to do."; exit 0 }

forge build | Out-Null
$out = forge create src/BasicMath.sol:BasicMath --rpc-url $Rpc --private-key $key --broadcast
$out | Write-Host
$addr = ($out | Select-String 'Deployed to:\s*(0x[0-9a-fA-F]{40})').Matches[0].Groups[1].Value
if (-not $addr) { throw 'Could not read the deployed address.' }

Write-Host "Submitting $addr to the pin contract..."
cast send $Pin 'testContract(address)' $addr --rpc-url $Rpc --private-key $key | Write-Host
$has = (cast call $Pin 'balanceOf(address)(uint256)' $me --rpc-url $Rpc).Trim()
Write-Host "Basic Contracts Pin balance: $has"
