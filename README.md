# Base Learn pins

Solutions for all 13 [Base Learn](https://docs.base.org/learn) Solidity exercises on Base Sepolia, plus one script that
deploys each solution and claims its soulbound pin NFT, all in one run.

| Key | Exercise | Solution | Pin contract (Base Sepolia) |
|---|---|---|---|
| basic | Basic Contracts | `src/BasicMath.sol` | `0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F` |
| storage | Storage | `src/EmployeeStorage.sol` | `0x567452C6638c0D2D9778C20a3D59749FDCaa7aB3` |
| control | Control Structures | `src/ControlStructures.sol` | `0xF4D953A3976F392aA5509612DEfF395983f22a84` |
| arrays | Arrays | `src/ArraysExercise.sol` | `0x5B0F80cA6f5bD60Cc3b64F0377f336B2B2A56CdF` |
| mappings | Mappings | `src/FavoriteRecords.sol` | `0xD32E3ACe3272e2037003Ca54CA7E5676f9b8D06C` |
| structs | Structs | `src/GarageManager.sol` | `0x9eB1Fa4cD9bd29ca2C8e72217a642811c1F6176d` |
| inheritance | Inheritance | `src/Inheritance.sol` (`InheritanceSubmission`) | `0xF90dA05e77a33Fe6D64bc2Df84e7dd0069A2111C` |
| imports | Imports | `src/ImportsExercise.sol` + `src/SillyStringUtils.sol` | `0x8dD188Ec36084D59948F90213AFCd04429e33c0c` |
| errors | Error Triage | `src/ErrorTriageExercise.sol` | `0xC1BD0d9A8863f2318001BC5024c7f5F58a2236F7` |
| newkeyword | New Keyword | `src/AddressBookFactory.sol` | `0x4f21e69d0CDE8C21cF82a6b37Dda5444716AFA46` |
| minimaltoken | Minimal Tokens | `src/UnburnableToken.sol` | `0x10Ce928030E136EcC74d4a4416Db9b533e3c694D` |
| erc20 | ERC20 | `src/WeightedVoting.sol` | `0x4F333c49B820013e5E6Fe86634DC4Da88039CE50` |
| erc721 | ERC721 | `src/HaikuNFT.sol` | `0x15534ED3d1dBA55148695B2Ba4164F147E47a10c` |

All pin contracts are Base Learn's own (deployer `0x0919C594E549545374772246B0D433a4988A0eC9`, verified on
Blockscout). Each has `testContract(address)`: it runs its tests against the submitted contract and, when they all
pass, mints the pin to the caller. The list lives in `pins.csv`.

## Claim

Needs [Foundry](https://getfoundry.sh) and a little Base Sepolia ETH (all 13 cost about 0.0002 ETH).

```powershell
git clone --recurse-submodules https://github.com/0xAxelowETH/base-learn-pins
cd base-learn-pins
copy .env.example .env      # then set PRIVATE_KEY=0x... (.env is gitignored)
powershell -File scripts\deploy-and-claim.ps1
```

The script skips pins the wallet already holds, keeps going if one fails, and prints a summary. Use
`-Exercise <key>` for a single pin. Without `.env` it asks for the key with a hidden prompt. Delete `.env` when done.

## Testing without sending anything

`bash scripts/fork-test.sh` runs every exercise against its pin contract on a local anvil fork of Base Sepolia
(impersonated accounts, no key). The claim script also takes `-Rpc http://127.0.0.1:<port>` to run against a fork.

## Notes

- **Inheritance** and **New Keyword** deploy helper contracts themselves (the employees, the address books), so every
  exercise is one deploy plus one submit.
- **New Keyword** expects OpenZeppelin v4's `"Ownable: caller is not the owner"` revert string, so `AddressBook` has a
  small Ownable of its own. ERC20 and ERC721 use OpenZeppelin v5 (`lib/`, a git submodule).
- **Minimal Tokens**' `safeTransfer` refuses the zero address and addresses with no ETH.
