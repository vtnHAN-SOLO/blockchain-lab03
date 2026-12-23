// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract YourCollectible is ERC721, ERC721Enumerable, ERC721URIStorage, Ownable {
    // Bộ đếm tokenId, tăng 1 mỗi lần mint (token đầu tiên có id = 1)
    uint256 public tokenIdCounter;

    // Khởi tạo NFT tên "YourCollectible", ký hiệu "YCB"; deployer là owner
    constructor() ERC721("YourCollectible", "YCB") Ownable(msg.sender) {}

    // Tiền tố URI: tokenURI = gateway IPFS + CID lưu khi mint
    function _baseURI() internal pure override returns (string memory) {
        return "https://ipfs.io/ipfs/";
    }

    // Mint NFT mới cho địa chỉ `to` với metadata `uri` (CID IPFS); ai cũng mint được
    function mintItem(address to, string memory uri) public returns (uint256) {
        tokenIdCounter++;
        uint256 tokenId = tokenIdCounter;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }

    // Override functions from OpenZeppelin ERC721, ERC721Enumerable and ERC721URIStorage

    // Hook khi mint/transfer/burn: cập nhật cả dữ liệu Enumerable
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override(ERC721, ERC721Enumerable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    // Tăng số dư (giải quyết đa kế thừa ERC721 / ERC721Enumerable)
    function _increaseBalance(address account, uint128 value) internal override(ERC721, ERC721Enumerable) {
        super._increaseBalance(account, value);
    }

    // Trả về URI metadata đầy đủ của token (từ ERC721URIStorage)
    function tokenURI(uint256 tokenId) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    // ERC-165: khai báo các interface contract hỗ trợ
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, ERC721Enumerable, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
