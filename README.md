# Basic Contracts Pin (Base Learn)

Solution for the Base Learn **Basic Contracts** exercise on Base Sepolia, plus a script that deploys it
and claims the soulbound **Basic Contracts Pin** NFT.

- `src/BasicMath.sol`: `adder` and `subtractor` return `(0, true)` on overflow/underflow instead of reverting.
- Pin contract (Base Sepolia): `0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F`, `testContract(address)`.
  It tests the submitted contract and mints the pin to the caller.

## Claim

Needs [Foundry](https://getfoundry.sh) and a little Base Sepolia ETH in the wallet that should hold the pin.

```powershell
powershell -File scripts\deploy-and-claim.ps1
```

The script asks for the private key with a hidden prompt, deploys `BasicMath`, submits it and prints the pin balance.
