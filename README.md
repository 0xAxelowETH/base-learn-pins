# Base Learn pins

Solutions for the [Base Learn](https://docs.base.org/learn) Solidity exercises on Base Sepolia, plus one script that
deploys a solution and claims its soulbound pin NFT.

| Exercise | Solution | Pin contract (Base Sepolia) |
|---|---|---|
| Basic Contracts | `src/BasicMath.sol` | `0x075eB9Dc52177Aa3492E1D26f0fDE3d729625d2F` |
| Storage | `src/EmployeeStorage.sol` | `0x567452C6638c0D2D9778C20a3D59749FDCaa7aB3` |
| Control Structures | `src/ControlStructures.sol` | `0xF4D953A3976F392aA5509612DEfF395983f22a84` |

Each pin contract has `testContract(address)`: it runs its tests against the submitted contract and, when they all
pass, mints the pin to the caller.

## Notes

- **BasicMath**: `adder` and `subtractor` return `(0, true)` on overflow/underflow instead of reverting.
- **EmployeeStorage**: starts as Pat, id 112358132134, 1000 shares, salary 50000. `shares` and `salary` are private
  (read with `viewShares`/`viewSalary`) and share slot 0, so the tester's `checkForPacking(3)` reads an empty slot.
  `grantShares` reverts with `"Too many shares"` above 5000 new shares and with `TooManyShares(total)` when the total
  would pass 5000. `debugResetShares` puts shares back to 1000 for the tester.
- **ControlStructures**: `fizzBuzz` returns Fizz/Buzz/FizzBuzz, else "Splat". `doNotDisturb(time)` panics (assert) at
  2400 or later, reverts `AfterHours(time)` before 0800 or after 2200, reverts "At lunch!" from 1200 to 1259, else
  returns "Morning!", "Afternoon!" or "Evening!".

## Claim

Needs [Foundry](https://getfoundry.sh) and a little Base Sepolia ETH in the wallet that should hold the pin.
Copy `.env.example` to `.env` and set `PRIVATE_KEY` (`.env` is gitignored; delete it when done), then:

```powershell
powershell -File scripts\deploy-and-claim.ps1 -Exercise basic
powershell -File scripts\deploy-and-claim.ps1 -Exercise storage
powershell -File scripts\deploy-and-claim.ps1 -Exercise control
```

Without `.env` the script asks for the key with a hidden prompt. It skips the claim when the wallet already holds the pin.
