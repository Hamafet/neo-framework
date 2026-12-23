# Neo Framework 0.4.0 • Linux broadband

Đo trên CPU Intel Core i7-10700, WSL2 Ubuntu 24.04, Ollama 0.40.24, chỉ loopback, một model trong bộ nhớ. [Kết quả thô](./benchmark04.jsonl). Mỗi phép đo là một lượt, gồm thời gian khởi động CLI và nạp hoặc đổi model nếu có.

| Tác vụ | Model | Token vào / ra | Giây |
|---|---|---:|---:|
| [OpenWrt #8295](https://github.com/openwrt/openwrt/issues/8295) | Không | 0 / 0 | 0,128 |
| [OpenWrt #17320](https://github.com/openwrt/openwrt/issues/17320) | Không | 0 / 0 | 0,133 |
| [OpenWrt #18405](https://github.com/openwrt/openwrt/issues/18405) | Phi-3, nhãn LINK | 70 / 5 | 5,224 |
| Trace một dòng lỗi sang driver | Không | 0 / 0 | 0,103 |
| RAG trên cùng dòng | Phi-3 | 349 / 27 | 9,761 |
| DHCP mô phỏng | Phi-3 → Qwen 4B | 135 / 12 | 7,397 |

Bốn lượt sinh nội bộ cho sáu bài. Tổng 554 token vào và 44 token ra. Không gọi API cloud, không đo điện. Không suy ra tỷ lệ tiết kiệm so với Copilot.

Dùng dòng thứ 184 sau khi lọc các dòng có dấu thời gian kernel của #18405. Đối chiếu với [mt7530.c Linux v6.6](https://github.com/torvalds/linux/blob/v6.6/drivers/net/dsa/mt7530.c). Tìm được mt7530_fdb_cmd dòng 303, mt7530_setup dòng 2260, mt7531_setup dòng 2466. Tra cứu offline giới hạn trong thư mục chỉ chứa driver này. Kết quả không dự báo độ trễ toàn SDK. Bản kernel tham chiếu có thể khác kernel thiết bị. Không chạy trên router thật.

Bản đầu gán nhầm vai trò các hàm. Bản cuối chỉ giữ câu hỏi chẩn đoán tham chiếu tới ký hiệu đã tra được. Lượt RAG này hỏi liệu có bằng chứng liên quan MT7530_HWTRAP, chưa xác nhận nguyên nhân lỗi. Kiểm thử hồi quy trên log đã dùng để phát triển.

Đã kiểm tra 6 lệnh VS Code 1.143.1 trong hồ sơ riêng tắt AI tích hợp, gồm mở đúng dòng source, chạy YAML và đọc log từ Windows qua WSL. Đã kiểm tra 5 công cụ với MCP SDK 1.32.3 và các ca từ chối vượt quyền. Đã đọc và kiểm tra metadata 8 SKILL.md. Chưa chạy phiên Copilot Chat có tài khoản hoặc Claude Code thật.

## Kết quả lưu từ các phiên bản trước

# Neo Framework 0.3.0 Preview 1 • Turn Skill và MO

Bản thử trên WSL2 Ubuntu 24.04 CPU i7-10700, Ollama 0.40.24 cục bộ, chỉ loopback, một model trong bộ nhớ. Chạy skill YAML đã turn trước, có bật --assist. Thời gian một lượt gồm khởi động CLI và nạp hoặc đổi model nếu cần. [Bằng chứng từng lượt](./routing.jsonl) ghi metadata và kết quả, không chứa log nguồn.

| Đầu vào | Kết quả | Model | Token vào / ra | Giây |
|---|---|---|---:|---:|
| Demo 4 bước | 9 phát hiện | Không | 0 / 0 | 0,095 |
| [OpenWrt #8295](https://github.com/openwrt/openwrt/issues/8295) | PCIe DT, BAR, phụ thuộc kmod | Không | 0 / 0 | 0,128 |
| [OpenWrt #17320](https://github.com/openwrt/openwrt/issues/17320) | PCI BAR, link lên lại | Không | 0 / 0 | 0,120 |
| [OpenWrt #18405](https://github.com/openwrt/openwrt/issues/18405) | PCI BAR, MDIO timeout và probe, nhãn LINK | Phi-3 | 70 / 5 | 6,331 |
| DHCP giả lập | DHCP | Phi-3 → Qwen | 135 / 12 | 8,214 |
| PPPoE giả lập | PPPOE | Phi-3 → Qwen | 139 / 13 | 11,976 |
| Lỗi thiếu ngữ cảnh | NEEDS_INPUT | Không | 0 / 0 | 0,142 |

Đã lấy lần lượt 415, 284 và 281 dòng có dấu thời gian kernel từ phần mô tả ba issue. Không đóng gói log của bên thứ ba. Đây là phát lại dữ liệu công khai, chưa chạy trên board. Chỉ kiểm tra phát hiện và đường điều phối, không chứng nhận nguyên nhân gốc hay xác nhận lỗi đã hết. Phi-3 không đưa ra nhãn đủ căn cứ cho hai ca giả lập nên Qwen được gọi.

Tổng 5 lượt sinh khớp log máy chủ, 344 token vào và 30 token ra. Bốn ca không gọi AI, gồm một ca yêu cầu bổ sung thông tin. Phí API cloud bằng 0. Chưa đo điện năng. Các log công khai đã được dùng để cải tiến quy tắc, nên kết quả là hồi quy. Bài thử không đo độ chính xác tổng quát.

Kiểm thử mã gồm 270 bài MO Rust, 12 bài Turn Skill Rust, 36 bài framework cùng kiểm tra plugin và bản giải nén. Chưa kiểm chứng kết nối OpenCode bên ngoài, mọi biến thể YAML hay mọi workflow nhà cung cấp.

## Dữ liệu tham khảo từ 0.2.1 Preview 2

Các số dưới đây và benchmark.csv thuộc phiên bản trước, không phải số đo định tuyến 0.3.

# Neo BSP • Phi-3 vs Qwen3.5 4B

Đo trong WSL2 Ubuntu 24.04 trên Core i7-10700, CPU, Ollama 0.40.24. Mỗi lần chỉ nạp một model, một yêu cầu tại một thời điểm, chỉ có mạng loopback. Cả hai dùng Neo local worker từ binary phát hành, ngữ cảnh 4096, nhiệt độ 0, seed 42 và tối đa 12 token cho đáp án JSON. Chạy Phi-3 trước rồi Qwen. Thời gian bao gồm kiểm tra digest và yêu cầu HTTP nội bộ. Cache của Ollama có thể ảnh hưởng đến kết quả.

Mười bài tình huống tiếng Anh do dự án tự tạo gồm PHY, MDIO, TX timeout, firmware Wi-Fi, UBI, rootfs, VLAN, NAPI, deferred probe và chọn DTB. Mỗi câu hỏi đổi thứ tự ba đáp án qua ba lượt. Có 10 tình huống độc lập. Mỗi lượt chấm khớp đáp án định trước. Không tính lượt làm nóng vào trung vị. Tệp benchmark.csv chứa kết quả thô, digest và thời gian Ollama theo ns. Cột seconds dùng giây.

Ở lần thăm dò không giới hạn định dạng, Phi-3 sinh cả diễn giải dài thay vì một chữ cái. Đã dừng lượt thăm dò, giới hạn đầu ra bằng JSON và đo lại cả hai từ đầu. Điểm dưới đây giữ nguyên lỗi của model, không cộng điểm kiểm tra bằng quy tắc.

| Chỉ số | Phi-3 latest 3.8B Q4_0 | Qwen3.5 4B Q4_K_M |
|---|---:|---:|
| Kích thước theo Ollama | 2,18 GB | 3,32 GB |
| Đúng | 26/30 | 27/30 |
| Đúng cả 3 vị trí | 8/10 | 8/10 |
| Lượt làm nóng | 4,41 s | 5,42 s |
| Trung vị | 1,31 s | 2,53 s |
| P95 | 2,73 s | 2,86 s |
| Tổng thời gian 30 câu | 48,18 s | 76,47 s |
| Token vào / ra | 3333 / 120 | 2982 / 90 |
| Phí API cloud | 0 | 0 |

Phi-3 giảm 37% tổng thời gian hỏi đáp và dùng ít hơn khoảng 1,15 GB dung lượng lưu trữ. Hai model có tokenizer khác nhau. Không đo điện năng, không quy thời gian hoặc token thành tiền. Cả hai sai ở MDIO một lần. Với rootfs, Phi-3 sai ba lần và Qwen sai hai lần. Dùng plugins/board_check.py để kiểm tra phép chia MDC, địa chỉ PHY và driver mount rootfs trước khi hỏi model.

## Review tự do qua CLI

Cả hai review cùng một file board.dts mới với chú thích PHY ở địa chỉ 3 và cấu hình ethernet-phy@1, reg = <1>. Trong thử nghiệm đầu với prompt ngắn, Phi-3 nhắc địa chỉ 3 nhưng không chỉ ra đầy đủ lỗi. Qwen bỏ sót lỗi. Đã điều chỉnh prompt để so sánh yêu cầu với giá trị thực tế rồi thử lại trên cùng ví dụ. Đây là kiểm thử hồi quy, chưa phải đánh giá độc lập.

Ở lượt cuối tính cả nạp model, Phi-3 mất 14,41 giây và Qwen mất 16,63 giây. Cả hai phát hiện 3 khác 1 và đề nghị sửa reg thành 3. Cả hai bỏ sót cập nhật tên node. Ví dụ test của Phi-3 không phải kiểm thử thực thi. Hãy kiểm tra thêm bằng bước phy trong Orchestrator. Với strap=3, reg=1 và unit_addr=1, bước này đề xuất ethernet-phy@3 và reg 3. Xác nhận lại địa chỉ thực và kiểm thử trên board trước khi dùng.

## Giới hạn
Dữ liệu mô phỏng chạy bằng Ollama thật, không có router, SDK nhà cung cấp hoặc hoạt động flash. Không suy rộng ra năng lực bring-up tự động. Bản BSP hỗ trợ Turn Skill và Orchestrator theo tập bước cố định. Workflow mẫu trả 9 phát hiện từ 4 bước, không gọi model. Chỉ dùng AI khi cần thêm ý kiến.
