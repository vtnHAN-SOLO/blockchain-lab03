# #5 Oracles

## Ý chính
Oracle đưa dữ liệu off-chain (giá, kết quả sự kiện) lên chain. Bài này có 3 mô hình tin cậy:

1. **Whitelist oracle**: owner chọn danh sách `SimpleOracle` được tin cậy.
   - `getPrice()` lấy **median** của các giá còn "tươi" (cập nhật trong `STALE_DATA_WINDOW` = 24s), bỏ qua dữ liệu cũ.
   - Median chống được một số ít node báo sai. Đổi lại phải tin owner chọn node đúng (tập trung).
2. **Staking oracle**: ai cũng có thể làm node bằng cách stake ≥ 100 ORA.
   - Giá được gom theo **bucket** (24 block). Mỗi node báo 1 lần mỗi bucket.
   - `recordBucketMedian` chốt median.
   - Node báo lệch > 10% so với median bị **slash** 100 ORA. Người slash nhận 10% số đó.
   - Bỏ lỡ bucket bị trừ `INACTIVITY_PENALTY` (1 ORA/bucket) trong stake hiệu dụng.
   - Báo đúng được thưởng 1 ORA mỗi report (`claimReward` mint ORA).
   - An toàn dựa trên kinh tế: gian lận thì mất tiền.
3. **Optimistic oracle**: giả định đề xuất là đúng, trừ khi có người phản đối.
   - `assertEvent` kèm reward. Bond = 2 × reward.
   - `proposeOutcome` đặt cọc bond, mở cửa sổ phản đối 3 phút.
   - Không ai phản đối: proposer nhận reward + bond (`claimUndisputedReward`).
   - Có `disputeOutcome` (cũng đặt cọc bond): `Decider` phân xử qua `settleAssertion`. Người thắng nhận reward + bond, Decider nhận 1 bond làm phí.
   - Không ai propose trước hạn: asserter `claimRefund`.
   - Rẻ và nhanh khi không có tranh chấp. Chỉ cần **một** người trung thực canh chừng.

## Sơ đồ (Optimistic Oracle state machine)

```mermaid
stateDiagram-v2
    [*] --> Asserted: assertEvent{value: reward}\nbond = 2 × reward
    Asserted --> Expired: hết hạn, không ai propose
    Expired --> [*]: claimRefund → asserter nhận lại reward
    Asserted --> Proposed: proposeOutcome{value: bond}\n(mở DISPUTE_WINDOW 3 phút)
    Proposed --> Settled: hết 3 phút, không ai dispute
    Settled --> [*]: claimUndisputedReward → proposer nhận reward + bond
    Proposed --> Disputed: disputeOutcome{value: bond}
    Disputed --> SettledByDecider: Decider.settleDispute(id, outcome)
    SettledByDecider --> [*]: claimDisputedReward → winner nhận reward + bond,\nDecider nhận 1 bond
```
