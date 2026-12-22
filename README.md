# Neo BSP 0.2.1 preview 2

[Download Linux x86-64](./neo-bsp-0.2.1-preview.2-linux-x86_64.tar.xz) | [SHA256SUMS](./SHA256SUMS) | [Benchmark](./BENCHMARK.md) | [License](./LICENSE.txt)

Download the archive and SHA256SUMS to the same directory or use Code > Download ZIP.

Dùng trên máy phát triển Ubuntu 24.04 x86-64 hoặc WSL2 Ubuntu 24.04, có Git, /usr/bin/python3.12 và libpython3.12.so.1.0. Không chạy trên router. Xem LICENSE.txt. Giải nén ZIP rồi mở Bash tại thư mục có SHA256SUMS.

```bash
sha256sum -c SHA256SUMS &&
mkdir -p "$HOME/.local/opt" &&
test ! -e "$HOME/.local/opt/neo-framework" &&
tar -xJf neo-bsp-0.2.1-preview.2-linux-x86_64.tar.xz -C "$HOME/.local/opt"
NEO="$HOME/.local/opt/neo-framework/neo"
"$NEO" --version
"$NEO" bsp "$(dirname "$NEO")/demo.log"
```

Nếu đã có thư mục neo-framework, hãy dùng thư mục mới và chỉnh NEO cho phù hợp. Demo cố ý chứa lỗi. Dùng `"$NEO" bsp serial.log` với log tối đa 8 MiB. Đối chiếu số dòng với log gốc. UNKNOWN không xác nhận boot thành công. Không tự flash hay sửa board.

Tại thư mục gốc Git sau khi stage thay đổi, chạy `"$NEO" check` để kiểm tra khoảng trắng và cú pháp Python. Vẫn cần build C/C++, kiểm tra DTS và thử trên board bằng SDK riêng. Plugin Git tùy chọn nằm tại plugins/git-pre-commit. Không ghi đè hook đã có.

## Turn Skill và Orchestrator cho BSP

Đây là bản thu gọn cho BSP của hai chức năng Neo Mate. Chỉ nhận hợp đồng JSON neo.bsp.skill.v1. Không tương thích trực tiếp với YAML Neo Mate, chưa điều phối nhiều model hoặc chạy lệnh tùy ý. Không cần Ollama cho các bước này.

```bash
cd "$(dirname "$NEO")"
WORK=$(mktemp -d)
"$NEO" skill turn skills/broadband.json --out "$WORK/plan.json"
"$NEO" mo workflow run "$WORK/plan.json" --log demo.log --facts skills/example.json
python3 plugins/test_turn.py
```

Turn kiểm tra tên, danh sách bước và đầu vào cần thiết, tạo kế hoạch chỉ đọc có SHA-256. Không ghi đè kế hoạch cũ. Mã băm phát hiện thay đổi, không thay thế chữ ký. Orchestrator kiểm tra lại kế hoạch, chặn nếu thiếu dữ liệu rồi lần lượt chạy các bước đã khai báo và tổng hợp JSON. Mẫu có chủ ý tạo 9 cảnh báo và thoát 1. Mã 0 là không có phát hiện, 2 là thiếu đầu vào hoặc lỗi. Không xác nhận board đã boot thành công.

Để dùng hằng ngày, sao chép skills/example.json và điền thông số thực. Thay demo.log bằng log riêng. Dùng lại plan.json cho nhiều lần đo. Muốn thay quy trình, chỉnh bản sao skills/broadband.json rồi turn lại với đường dẫn mới. Có thể bỏ bước chưa biết thông số và các trường tương ứng.

| Bước | Dữ liệu |
|---|---|
| boot | --log, tối đa 8 MiB |
| phy | strap, reg, unit_addr |
| mdc | parent_hz, divisor, max_hz |
| root | root_driver, initramfs |

Chỉ truyền --facts nếu có bước cần thông số. Tránh đưa log và dữ liệu nội bộ lên GitHub. Khi cần review bằng Ollama, quay lại thư mục dự án Git, xem kỹ diff trước khi phê duyệt.

## Review tùy chọn với Ollama cục bộ
Chạy Ollama tin cậy tại 127.0.0.1:11434 trong cùng môi trường, tắt cloud. Không kèm model. Kiểm tra chính sách công ty trước khi gửi diff cho model. Bỏ bí mật khỏi phần stage. Thay MODEL bằng đúng tag phi3:latest, phi3:mini hoặc phi3:3.8b và nhập đủ digest 64 ký tự hex thường.

```bash
git diff --cached --no-ext-diff --no-textconv
"$NEO" models
MODEL=phi3:latest
DIGEST=replace_me
"$NEO" review --model "$MODEL" --digest "$DIGEST" --lang English
# Sau khi đọc bản xem trước, thay ticket để cho phép một lượt review
TICKET=replace_me
"$NEO" review --model "$MODEL" --digest "$DIGEST" --lang English --approve "$TICKET"
"$NEO" usage
```

Chia patch nhỏ, tối đa 3800 byte cho phần gửi review. Luôn chỉ định model vì mặc định là Qwen. Kiểm chứng đề xuất bằng build và test.

## Đối chiếu thông số mà không cần AI

Chạy ví dụ từ thư mục vừa giải nén. Mỗi ví dụ cố ý tạo một cảnh báo.

```bash
cd "$(dirname "$NEO")"
python3 plugins/board_check.py --strap 3 --reg 1 --unit-addr 1
python3 plugins/board_check.py --parent-hz 250000000 --divisor 40 --max-hz 2500000
python3 plugins/board_check.py --root-driver m --initramfs no
python3 plugins/test_board.py
```

Nhập địa chỉ PHY thực trên bus và reg cùng thiết bị ở dạng thập phân. Dùng hệ số chia hiệu dụng theo công thức MDC = parent_hz / divisor, không nhập mã thanh ghi. Đối chiếu tập hệ số được hỗ trợ trên SoC trước khi thay đổi. Mức tối thiểu của ví dụ là 100. Chỉ dùng kiểm tra root-driver với driver bắt buộc để mount rootfs. Giá trị y, m và n tương ứng với tích hợp, module và tắt. Có initramfs vẫn phải kiểm tra nội dung. Mã thoát của board_check là 0 khi không phát hiện mâu thuẫn, 1 khi có cảnh báo và 2 nếu sai đầu vào.

## Đo lại trên máy cá nhân

Cần Python 3.12 hệ thống và Ollama có model đã tải trên cùng máy. Tại thư mục chứa neo, lấy digest từ ./neo models. Mỗi lệnh dưới đây gửi 31 yêu cầu local với dữ liệu mẫu, gồm một lượt làm nóng. Chỉ chạy lệnh cho model đã cài.

```bash
python3.12 bench.py phi3:latest "$PHI_DIGEST"
python3.12 bench.py qwen3.5:4b "$QWEN_DIGEST"
```

Xem BENCHMARK.md và benchmark.csv. Bài chọn đáp án không đo năng lực tự sửa mã. Đừng tự động áp dụng đề xuất lên board.
Với PHY, nhập --unit-addr dưới dạng thập phân sau khi chuyển phần địa chỉ sau @ từ hệ 16. Khi strap phản ánh địa chỉ thực đang dùng, kiểm tra cả tên node và reg. Biên dịch lại DTB, kiểm tra node trên thiết bị và xác nhận PHY probe, link và truyền nhận gói.
