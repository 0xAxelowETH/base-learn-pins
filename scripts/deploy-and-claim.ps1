# Deploys BasicMath to Base Sepolia, then submits it to the Base Learn
# "Basic Contracts Pin" contract, which mints the pin NFT to the sender.
# The private key is asked for with a hidden prompt and never written to disk.
# Run from the project folder:  powershell -File scripts\deploy-and-claim.ps1
$ErrorActionPreference = 'Stop'
$Rpc = 'https://sepolia.base.org'
$Pin = '0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F'

$secure = Read-Host 'Private key of the wallet that should hold the pin (hidden)' -AsSecureString
$key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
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
