# #2 Token Vendor

## Ý chính
- **ERC-20** `YourToken` ("Gold"/"GLD", 18 decimals): constructor `_mint(msg.sender, 1000 ether)`, tức 1000 × 10^18 đơn vị nhỏ nhất.
- **Vendor** là máy bán token với tỉ giá cố định `tokensPerEth = 100`:
  - `buyTokens()`: nhận `msg.value * 100` token. Ví dụ 0.1 ETH được 10 GLD.
  - `sellTokens(amount)`: trả `amount / 100` ETH. Vendor **kéo** token bằng `transferFrom`, nên user phải `approve` trước.
  - `withdraw()`: `onlyOwner` rút toàn bộ ETH về owner.
- **Approve pattern**: 2 transaction. (1) `token.approve(vendor, amount)` ghi `allowance`. (2) `vendor.sellTokens(amount)` gọi `transferFrom(user, vendor, amount)`, token contract kiểm tra allowance rồi mới cho chuyển.
- Vendor bán token bằng `transfer` (token của chính nó) và mua lại bằng `transferFrom` (token của user).
- Gửi ETH bằng `call` và kiểm tra `success`. Dùng custom errors: `InvalidEthAmount`, `InsufficientVendorTokenBalance`, `InvalidTokenAmount`, `InsufficientVendorEthBalance`, `EthTransferFailed`.
- Deploy script: `SEND_TOKENS_TO_VENDOR = true` chuyển 1000 GLD cho Vendor, sau đó `transferOwnership(FRONTEND_ADDRESS)`.

## Sơ đồ

```mermaid
sequenceDiagram
    actor U as User
    participant T as YourToken (GLD)
    participant V as Vendor

    Note over V: giữ 1000 GLD, owner = ví frontend
    U->>V: buyTokens() + 0.1 ETH
    V->>T: transfer(U, 0.1 × 100 = 10 GLD)
    V-->>U: emit BuyTokens(U, 0.1 ETH, 10 GLD)

    U->>T: approve(V, 5 GLD)
    U->>V: sellTokens(5 GLD)
    V->>T: transferFrom(U, V, 5 GLD)
    V->>U: call{value: 5/100 = 0.05 ETH}
    V-->>U: emit SellTokens(U, 5 GLD, 0.05 ETH)

    actor O as Owner
    O->>V: withdraw() (onlyOwner)
    V->>O: toàn bộ ETH
```
