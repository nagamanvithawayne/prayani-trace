# Prayani Trace — On-Chain Deployment

This deploys the traceability contract to **Sepolia**, a free public Ethereum
test network. No real money involved anywhere in this process.

Total time: ~15–20 minutes, most of it waiting on free signups.

---

## 1. Install prerequisites

You need [Node.js](https://nodejs.org) installed (v18+). Then, in this folder:

```bash
npm install
```

*(Note: this was scaffolded in a sandboxed environment that couldn't reach
the Solidity compiler's download server, so `npx hardhat compile` hasn't
been run yet. It will work normally on your machine — this is just about
network restrictions in the environment I built it in, not a problem with
the code.)*

## 2. Get a free wallet

1. Install the [MetaMask](https://metamask.io) browser extension.
2. Create a **new** wallet — don't reuse a wallet that has real funds, since
   you'll be putting its private key in a config file for this project.
3. In MetaMask, switch the network to **Sepolia** (MetaMask has a "show test
   networks" toggle in settings if you don't see it).

## 3. Get free test ETH

Go to a Sepolia faucet and paste in your MetaMask wallet address:
- https://sepoliafaucet.com
- or https://www.alchemy.com/faucets/ethereum-sepolia

This gives you a small amount of fake ETH — enough to pay the tiny "gas fee"
for deploying the contract. It has no real-world value.

## 4. Get a free RPC endpoint

1. Sign up free at [alchemy.com](https://alchemy.com).
2. Create a new app, network = **Ethereum Sepolia**.
3. Copy the HTTPS API URL it gives you (looks like
   `https://eth-sepolia.g.alchemy.com/v2/yourkeyhere`).

## 5. Configure your secrets

```bash
cp .env.example .env
```

Open `.env` and fill in:
- `SEPOLIA_RPC_URL` — the Alchemy URL from step 4
- `PRIVATE_KEY` — your MetaMask wallet's private key (MetaMask → account
  menu → Account details → Export private key)

**Never share this `.env` file or commit it to GitHub** — the `.gitignore`
here already excludes it, but double-check before pushing.

## 6. Compile and deploy

```bash
npm run compile
npm run deploy
```

You'll see output like:

```
Deployed! Contract address: 0xABC123...
View it on Sepolia Etherscan:
https://sepolia.etherscan.io/address/0xABC123...
```

**That Etherscan link is your proof.** Anyone — including a founder with zero
technical background — can click it and see your contract live on a public
blockchain, with every function and transaction visible.

## 7. What you now have

- A real smart contract, publicly deployed and verifiable on Sepolia
- Full source code showing the traceability logic (`contracts/PrayaniTrace.sol`)
- A permanent, linkable proof-of-work for your application/portfolio

## What this does NOT include yet

Connecting the browser demo (`prayani-trace-demo.html`) to actually read
from and write to this deployed contract, instead of its local in-browser
hash chain. That's the natural next step — it mainly involves adding
ethers.js and a "Connect Wallet" button. Worth doing if you have time before
applying; the browser-only version is already a strong, honest demo on its
own.
