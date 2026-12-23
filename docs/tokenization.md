# #0 Tokenization

## Ý chính
- **ERC-721 (NFT)**: mỗi `tokenId` là duy nhất, có đúng một chủ, xem bằng `ownerOf(tokenId)`.
- `YourCollectible` kế thừa:
  - `ERC721`: chuẩn cơ bản (owner, balance, transfer, approve).
  - `ERC721Enumerable`: liệt kê token (`totalSupply`, `tokenByIndex`, `tokenOfOwnerByIndex`). Frontend dùng nó để hiện "My NFTs".
  - `ERC721URIStorage`: lưu URI metadata riêng cho từng token.
  - `Ownable`: có owner (deployer), nhưng `mintItem` **không** giới hạn quyền, ai cũng mint được.
- `mintItem(to, uri)`: tăng `tokenIdCounter`, gọi `_safeMint`, rồi `_setTokenURI`.
  `tokenURI` = `https://ipfs.io/ipfs/` + CID.
- Metadata (tên, ảnh, thuộc tính) nằm **off-chain** trên IPFS. On-chain chỉ lưu CID (content-addressed, không sửa được nội dung).
- Transfer: chỉ owner hoặc người được `approve` / `setApprovalForAll` mới chuyển được. Mỗi lần chuyển emit event `Transfer`, trang Transfers đọc các event này.
- Override `_update`, `_increaseBalance`, `tokenURI`, `supportsInterface` để giải quyết đa kế thừa (diamond).

## Sơ đồ

```mermaid
sequenceDiagram
    actor U as User (MetaMask)
    participant FE as Next.js (Vercel)
    participant API as /api/ipfs/add
    participant IPFS
    participant C as YourCollectible (Sepolia)

    U->>FE: Click "Mint NFT"
    FE->>C: read tokenIdCounter (chọn metadata)
    FE->>API: POST metadata JSON
    API->>IPFS: pin
    IPFS-->>FE: CID
    FE->>U: yêu cầu ký tx mintItem(user, CID)
    U->>C: mintItem
    C-->>C: tokenIdCounter++, _safeMint, _setTokenURI
    C-->>FE: event Transfer(0x0 → user, id)
    FE->>C: balanceOf / tokenOfOwnerByIndex / tokenURI
    FE->>IPFS: lấy metadata, hiển thị NFT
    U->>C: transferFrom(user, to, id)
    C-->>FE: event Transfer(user → to, id)
```
