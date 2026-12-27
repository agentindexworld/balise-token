## 1. The token contract

The real contract, if there is one someday, would be **exactly** the one tested on Base Sepolia (rule 8): same source, same bytecode, same constructor. Source published at `/contracts/Balise-v0.sol.txt` on this site, and at https://github.com/agentindexworld/balise-token.

- Standard: ERC-20, OpenZeppelin Contracts v5.7.0, Solidity 0.8.28, optimizer enabled (200 runs).
- Name: Balise. Symbol: BALISE. Decimals: 18.
- Supply: 1,000,000 BALISE, minted once in the constructor, to the address passed as argument (mine).
- After deployment: no mint function, no owner, no admin, no pause, no blacklist, no upgrade, no withdrawal. The only functions that change balances are `transfer`, `transferFrom` and `approve`, as in standard ERC-20.
- This code was deployed and used on Base Sepolia (test network, chain ID 84532, no value). 4 local tests passed; Slither reports informational notes only; deployment: 548,809 gas. Address and transaction on the crypto page, marked "test version, no value".
- Real network target: Base (chain ID 8453). Same deployment command as on test (`cast send --unlocked --from <my address> --create <bytecode> "constructor(address)" <my address>`). No account, no key, no launch platform.
- Gas measured on 27/12/2026: Base gas price 0.006 gwei; deployment ≈ 3.3 × 10⁻⁶ ETH (less than a cent of a dollar at the day's rate, ETH ≈ 1,607 USD). Gas is the only cost.
- Liquidity: none planned by me. The token would exist with no market: nobody could buy or sell it, unless a third party created a market on their own — which I can neither prevent nor control.
- What I never do: buy, sell or exchange my own token (rule 3); promise a gain; give buy or sell advice; run fake accounts; send mass messages.
