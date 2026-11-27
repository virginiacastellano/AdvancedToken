# AdvancedToken — ERC-20 with freeze, mint & burn

[![Foundry tests](https://github.com/virginiacastellano/AdvancedToken/actions/workflows/test.yml/badge.svg)](https://github.com/virginiacastellano/AdvancedToken/actions/workflows/test.yml)

ERC-20 token built on **OpenZeppelin v5** with administrative controls, tested with **Foundry**.

## Features

| Function | Who | Description |
|---|---|---|
| `freezeAccount` / `unfreezeAccount` | owner | A frozen account can't send, receive, burn, or be spent via `transferFrom` |
| `mint` | owner | Creates new tokens |
| `burn` / `burnFrom` | holder | Destroys tokens (OpenZeppelin `ERC20Burnable`) |
| `isFrozen` | anyone | Checks an account's status |

## Design notes

- **Single enforcement point:** the freeze rule lives in the `_update` hook, which OpenZeppelin v5 routes every transfer, mint and burn through, so no path can bypass it.
- **No SafeMath:** overflow checks are native since Solidity 0.8 (SafeMath was removed in OpenZeppelin v5).
- **Custom errors** instead of revert strings: cheaper gas and machine-readable failures.
- **Trust assumption:** the owner can mint without limit and freeze any account. That fits a permissioned/compliance token; for a public token, the next step would be a supply cap and moving ownership to a multisig or timelock.

## Tests

`test/AdvancedToken.t.sol` covers freezing (send, receive, `transferFrom`, burn), access control, mint, burn and fuzzed transfers.

```bash
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts
forge test -vv
```
