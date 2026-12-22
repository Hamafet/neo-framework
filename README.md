# Neo Framework 0.3.0 Preview 1

[Binary Linux x86-64](./neo-framework-0.3.0-preview.1-linux-x86_64.tar.xz) · [SHA256SUMS](./SHA256SUMS) · [Kết quả](./BENCHMARK.md) · [Điều khoản](./LICENSE.txt)

Neo Mate Turn Skill và Multi-Orchestrator cho kỹ sư Linux broadband. Hợp đồng YAML và bước kiểm tra cố định chạy không cần model. Chỉ bật Ollama khi cần phân loại triệu chứng mạng chưa giải thích được. Không tự flash board.

## Cài trên Ubuntu 24.04 x86-64 hoặc WSL2

Cần Git, xz, /usr/bin/python3.12 và libpython3.12.so.1.0. Tải tệp tar.xz và SHA256SUMS cùng thư mục hoặc dùng Code → Download ZIP rồi giải nén. Chạy Bash tại thư mục chứa SHA256SUMS.

```bash
sha256sum -c SHA256SUMS &&
DEST=$(mktemp -d "$HOME/neo-0.3.XXXXXX") &&
tar -xJf neo-framework-0.3.0-preview.1-linux-x86_64.tar.xz -C "$DEST" &&
NEO="$DEST/neo-framework/neo" &&
"$NEO" --version
cd "$(dirname "$NEO")"
WORK=$(mktemp -d)
```

Giữ nguyên cả thư mục đã cài. Nếu mở terminal khác, đặt lại NEO và WORK. Dùng các ví dụ dưới đây từ thư mục chứa binary.

## 1. Chạy workflow không cần token

```bash
./neo skill turn skills/broadband.yaml --out "$WORK/plan.json"
./neo mo workflow run "$WORK/plan.json" --log demo.log --facts skills/example.json
python3 plugins/test_mate.py
```

Mẫu cố ý tạo 9 phát hiện, thoát 1 và ghi model_requests bằng 0. Mã 0 là không có phát hiện, 2 là thiếu đầu vào hoặc lỗi. Không có kết quả nào chứng nhận boot thành công. Dùng lại kế hoạch với log mới và bản sao example.json chứa thông số board thực.

Đầu vào --out là YAML đạt kiểm tra native, có neo_bsp.steps hoặc hợp đồng JSON BSP cũ. Chỉ các bước khai báo sau được chạy theo thứ tự, không thực thi lệnh ghi trong YAML. SHA-256 giúp phát hiện thay đổi, không thay thế chữ ký.

| Bước | Đầu vào |
|---|---|
| boot | --log, tối đa 8 MiB |
| phy | strap, reg, unit_addr |
| mdc | parent_hz, divisor, max_hz |
| root | root_driver, initramfs |

## 2. Cho phép phân loại cục bộ khi cần

```bash
./neo skill turn skills/boot.yaml --out "$WORK/log.json"
printf '%s\n' 'wan: DHCP discover timeout, no lease' > "$WORK/wan.log"
./neo mo workflow run "$WORK/log.json" --log "$WORK/wan.log" --assist
```

Bỏ --assist để cấm mọi yêu cầu Ollama. Khi bật, Neo dùng PhaseRouter của Neo Mate trên danh sách model ở 127.0.0.1:11434. Chỉ cho phép một tag Phi-3 theo thứ tự latest, mini, 3.8b rồi qwen3.5:4b. Dùng model đã tải trong Ollama tin cậy, tắt cloud. Không tự tải, không dùng Qwen 9B. Không có Phi-3 thì có thể đi thẳng tới Qwen. Tối đa một yêu cầu mỗi tầng, đối chiếu digest ngay trước khi gửi.

Chỉ gửi tối đa 64 từ khóa thuộc danh sách cố định. Không gửi log gốc. Không gọi AI khi quy tắc đã xử lý hết hoặc không có từ khóa phù hợp. Khi Phi-3 trả nhãn chưa có căn cứ hoặc lỗi, Neo thử Qwen nếu có. Thiếu bằng chứng thì trả UNRESOLVED hoặc NEEDS_INPUT. Nhãn ADVISORY chỉ xác định nhóm triệu chứng, không kết luận nguyên nhân. Các trường route, attempts và usage phân biệt kế hoạch với lượt gọi và số token thực tế.

## 3. Dùng giao diện gốc Neo Mate

```bash
./neo skill validate skills/broadband.yaml
./neo skill turn skills/broadband.yaml --output "$WORK/turned.yaml" --json
./neo run "$WORK/turned.yaml" --plan-only --report-dir "$WORK/preview"
./neo skill turn --skill skills/broadband.yaml --report-dir "$WORK/report" --input provider_id=bsp --input target_path=. --input report_dir="$WORK/report" --no-interactive --json
./neo mo route explain no-model --json
./neo mo --help
```

--output tạo neo.turned-skill.v1 cho neo run. --skill dùng luồng nhập tham số, profile, manifest và báo cáo của Mate. --out tạo kế hoạch BSP. Với YAML khác không có neo_bsp, dùng luồng native. Chỉ dùng skill tin cậy và kiểm tra script sinh ra trước khi chạy.

Lệnh mo models, route, exec, session và workflow run --session-manifest sử dụng giao diện Rust gốc với cấu hình riêng. Một số chức năng cần registry hoặc OpenCode. Chính sách Phi-3 → Qwen trên đây áp dụng cho mo workflow run PLAN --assist. Chức năng review Git bên dưới dùng model chỉ định và cần phê duyệt riêng.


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
