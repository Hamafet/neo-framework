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
