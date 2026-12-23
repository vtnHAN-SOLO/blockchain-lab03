# #4 DEX

## Ý chính
- **AMM constant product** `x * y = k`: pool giữ ETH (x) và BAL (y). Mỗi swap giữ cho tích k không giảm. Phí 0.3% làm k tăng dần, đó là phần thưởng cho LP.
- `price(xInput, xReserves, yReserves)`:
  `yOutput = xInput*997*yReserves / (xReserves*1000 + xInput*997)`. Phí 0.3% được trừ vào **đầu vào** trước khi tính.
- `ethToToken()`: reserve ETH = `balance - msg.value`, vì ETH gửi kèm đã vào contract trước khi hàm chạy.
- `tokenToEth(n)`: user phải `approve(DEX, n)` trước. DEX `transferFrom` để kéo BAL rồi `call` gửi ETH.
- **Liquidity (LP share)**:
  - `init` (chỉ 1 lần): `totalLiquidity` = ETH ban đầu.
  - `deposit`: gửi ETH, DEX kéo lượng BAL đúng tỉ lệ `msg.value * tokenReserve / ethReserve + 1`, rồi mint `msg.value * totalLiquidity / ethReserve` LP.
  - `withdraw(amount)`: đốt LP, nhận lại ETH và BAL theo tỉ lệ `amount / totalLiquidity`.
- **Slippage**: swap càng lớn so với pool thì giá càng tệ. Pool chỉ 0.05/0.05 nên phải test với số rất nhỏ.

## Sơ đồ

```mermaid
flowchart LR
    U((User)) -- "ethToToken + ETH" --> DEX
    DEX -- "BAL = price(ETH in)" --> U
    U -- "approve(DEX, n)" --> BAL[(Balloons ERC20)]
    U -- "tokenToEth(n)" --> DEX
    DEX -- "transferFrom(U → DEX, n)" --> BAL
    DEX -- "ETH = price(BAL in)" --> U
    LP((LP)) -- "deposit + ETH (+ BAL đúng tỉ lệ)" --> DEX
    DEX -- "mint liquidity" --> LP
    LP -- "withdraw(LP amount)" --> DEX
    DEX -- "ETH + BAL theo tỉ lệ" --> LP
    subgraph DEX[DEX: x·y = k, phí 0.3%]
    end
```
