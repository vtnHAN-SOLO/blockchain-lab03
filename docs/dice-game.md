# #3 Dice Game

## Ý chính
- `DiceGame` tạo số ngẫu nhiên bằng `keccak256(blockhash(block.number - 1), address(this), nonce) % 16`. Kết quả từ 0 đến 5 là thắng và nhận `prize`.
- Mọi biến đầu vào đều **công khai và xác định trước** khi transaction chạy: `blockhash` của block trước, địa chỉ contract, `nonce` (public). Vì vậy đây **không phải** ngẫu nhiên thật.
- `RiggedRoll.riggedRoll()` chạy **trong cùng transaction, cùng block** với `rollTheDice()`, nên tính ra đúng con số mà DiceGame sẽ tính:
  - roll > 5: revert `NotWinningRoll`, không mất 0.002 ETH, chỉ tốn gas.
  - roll ≤ 5: gọi `diceGame.rollTheDice{value: 0.002 ether}()`, lần nào cũng thắng.
- Tiền thưởng được gửi về `msg.sender` của DiceGame, tức contract RiggedRoll. Vì vậy cần `receive()` để nhận, và `withdraw(addr, amount)` có `onlyOwner` để owner rút ra.
- Bài học: không dùng dữ liệu on-chain làm nguồn ngẫu nhiên. Nên dùng **Chainlink VRF**, commit-reveal, hoặc RANDAO kèm độ trễ.

## Sơ đồ

```mermaid
sequenceDiagram
    actor O as Owner (ví frontend)
    participant R as RiggedRoll
    participant D as DiceGame

    O->>R: gửi ETH (receive) để nạp vốn ≥ 0.002
    O->>R: riggedRoll()
    R->>R: hash = keccak256(blockhash(n-1), D, D.nonce())
    alt roll = hash % 16 > 5
        R-->>O: revert NotWinningRoll(roll) (không mất ETH)
    else roll ≤ 5
        R->>D: rollTheDice{value: 0.002 ETH}()
        D->>D: tính cùng hash → roll ≤ 5 → thắng
        D->>R: gửi prize (receive)
    end
    O->>R: withdraw(ví, amount) (onlyOwner)
    R->>O: ETH
```
