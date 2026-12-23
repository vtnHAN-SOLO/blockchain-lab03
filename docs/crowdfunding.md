# #1 Crowdfunding

## Ý chính
- Gọi vốn **không cần tin nhau, chỉ cần tin code**: luật (deadline, threshold, hoàn tiền) công khai và tự thực thi.
- State:
  - `balances[addr]`: số tiền từng người đã góp.
  - `deadline = block.timestamp + 2 hours`, tính từ lúc deploy.
  - `threshold = 1 ether`.
  - `openToWithdraw`: bật khi gọi vốn thất bại.
- **State machine**: Đang gọi vốn → (sau deadline, ai đó gọi `execute()`) → Thành công: chuyển hết ETH cho `FundingRecipient.complete()`, hoặc Thất bại: `openToWithdraw = true`, mỗi người tự `withdraw()`.
- Smart contract **không tự chạy**: phải có một transaction (`execute`) để chuyển trạng thái.
- `withdraw()` theo **Checks-Effects-Interactions**: kiểm tra → đặt `balances = 0` → mới `call` gửi ETH (chống reentrancy).
- Dùng **custom errors** (`NotOpenToWithdraw`, `WithdrawTransferFailed`, `TooEarly`, `AlreadyCompleted`), rẻ gas hơn `require` kèm string.
- `receive()` gọi `contribute()`: gửi ETH thẳng vào contract cũng được tính là góp.
- Modifier `notCompleted`: khi recipient đã nhận tiền thì chặn `contribute`, `withdraw`, `execute`, tránh ETH bị kẹt.

## Sơ đồ

```mermaid
stateDiagram-v2
    [*] --> Funding: deploy (deadline = now + 2h)
    Funding --> Funding: contribute() / gửi ETH (receive)
    Funding --> Funding: execute() trước deadline → revert TooEarly
    Funding --> Success: execute() sau deadline & balance ≥ 1 ETH
    Funding --> Refund: execute() sau deadline & balance < 1 ETH
    Success --> [*]: FundingRecipient.complete{value: balance}\n(mọi hàm khác revert AlreadyCompleted)
    Refund --> Refund: withdraw() trả lại balances[msg.sender]
```
