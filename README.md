# Speedrun Ethereum

- Sinh viên: **Võ Thành Nhân**, MSSV **23127533**
- Môn: Blockchain và ứng dụng, lớp 23MMT

6 challenge của [Speedrun Ethereum](https://speedrunethereum.com), dựng bằng Scaffold-ETH 2 (Hardhat + Next.js). Contract đã deploy và verify trên Sepolia.

## Danh sách challenge

| # | Thư mục | Frontend (Vercel) | Contract (Sepolia Etherscan) | Ghi chú |
|---|---------|-------------------|------------------------------|---------|
| 0 | [challenge-tokenization](challenge-tokenization) | [sre-tokenization-zeta](https://sre-tokenization-zeta.vercel.app) | [YourCollectible](https://sepolia.etherscan.io/address/0x7fd655c932b120c9ccf7e87a7b14e104c8251231#code) | [docs](docs/tokenization.md) |
| 1 | [challenge-crowdfunding](challenge-crowdfunding) | [sre-crowdfunding-one](https://sre-crowdfunding-one.vercel.app) | [CrowdFund](https://sepolia.etherscan.io/address/0x1f1d71af280367a4fa60d2dfa30e51167eb4e5b5#code) | [docs](docs/crowdfunding.md) |
| 2 | [challenge-token-vendor](challenge-token-vendor) | [sre-token-vendor-tawny](https://sre-token-vendor-tawny.vercel.app) | [Vendor](https://sepolia.etherscan.io/address/0x6990bc7b2098aeb645e7e20a239832e1f75f08bf#code) | [docs](docs/token-vendor.md) |
| 3 | [challenge-dice-game](challenge-dice-game) | [sre-dice-game-pied](https://sre-dice-game-pied.vercel.app) | [RiggedRoll](https://sepolia.etherscan.io/address/0x7d5a873fddc5d9908442a199068fc454796cb49b#code) | [docs](docs/dice-game.md) |
| 4 | [challenge-dex](challenge-dex) | [sre-dex-kohl](https://sre-dex-kohl.vercel.app) | [DEX](https://sepolia.etherscan.io/address/0x28fd46d5922575b3505be95dfb8fffad53445ce3#code) | [docs](docs/dex.md) |
| 5 | [challenge-oracles](challenge-oracles) | [sre-oracles-livid](https://sre-oracles-livid.vercel.app) | [OptimisticOracle](https://sepolia.etherscan.io/address/0x80f17ce0ccb0482006ee5f0f311a9133ad1cf39b#code) | [docs](docs/oracles.md) |

Contract phụ trên Sepolia:
- #1: [FundingRecipient](https://sepolia.etherscan.io/address/0x9f1d830b31e4bbb7a85cda3f54ee1142982a0ce3#code)
- #2: [YourToken](https://sepolia.etherscan.io/address/0xc3347763865d9107f83ba60ceef499ef6d2a6b35#code)
- #3: [DiceGame](https://sepolia.etherscan.io/address/0xbcfc84860c31f375dd1329b9f51fc1a3742aa086#code)
- #4: [Balloons](https://sepolia.etherscan.io/address/0x57efdf2b343313f6e0467c95c6b4687d72eb2af3#code)
- #5: [Decider](https://sepolia.etherscan.io/address/0x54db21d78d8c7efbff790c556ecf67e6bf28568e#code), [StakingOracle](https://sepolia.etherscan.io/address/0x3483455118e88d2839c2b11e69eeb31206e070c6#code), [ORA](https://sepolia.etherscan.io/address/0xe1c67ecf977e8713a051751d9bac74ecd6dc5dc7#code), [WhitelistOracle](https://sepolia.etherscan.io/address/0xab5d4314693b608996c1a559df93d15c0cd77ea3#code)

## Chạy local

Yêu cầu: Node.js >= 22.13.0, Yarn 4 (bật bằng `corepack enable`).

Mỗi challenge là một project độc lập. Ví dụ với `challenge-dex`, mở 3 terminal:

```sh
cd challenge-dex
yarn install

yarn chain     # terminal 1: chạy blockchain local
yarn deploy    # terminal 2: deploy contract lên chain local
yarn start     # terminal 3: frontend tại http://localhost:3000
```

Frontend hiện trỏ tới Sepolia. Muốn dùng chain local thì sửa `packages/nextjs/scaffold.config.ts` thành `targetNetworks: [chains.hardhat]`.

## Chạy test

```sh
cd challenge-<tên>
yarn install
yarn test
```
