# Neo Framework 0.7.0

[Download ZIP](https://github.com/Hamafet/neo-framework/archive/refs/heads/main.zip) · [VS Code extension](./neo-framework-0.7.0.vsix) · [Kết quả BSP](./BENCHMARK.md) · [Điều khoản](./LICENSE.txt)

Dùng trên máy phát triển Ubuntu 24.04 x86-64 hoặc WSL2. Cần Git, xz, /usr/bin/python3.12 và libpython3.12.so.1.0. Core được phân phối dạng binary. Không cài trực tiếp lên router.

## Cài đặt từ GitHub

```bash
git clone https://github.com/Hamafet/neo-framework.git
cd neo-framework
bash install.sh
NEO="$HOME/.local/opt/neo-framework/neo"
"$NEO" --version
```

Hoặc tải ZIP, giải nén và chạy từ bước bash install.sh. Trình cài kiểm tra SHA-256 của cả tar.xz và VSIX, không ghi đè bản cũ. Nếu đã có bản cũ, giải nén neo-framework-0.7.0-linux-x86_64.tar.xz vào thư mục mới và đặt neoFramework.binary tới đường dẫn Linux tuyệt đối của neo. Hãy giữ nguyên thư mục. Ví dụ dùng NEO bên dưới giả định cài mặc định.

## 0.7.0 • Phân tích bằng Clang/LLVM

Sau khi nâng cấp, chạy lại index. Chế độ mặc định vẫn chạy Tree-sitter, xử lý Kconfig và vector offline, không cần cài Clang. Khi có lệnh biên dịch từ dự án tin cậy, cài thêm libclang 18 trong Ubuntu 24.04 hoặc WSL2 rồi chạy chế độ Clang. Không cần tài khoản AI hoặc Ollama.

```bash
sudo apt install libclang1-18 libclang-common-18-dev
NEO="$HOME/.local/opt/neo-framework/neo"
cd /path/to/linux
# Sau khi build kernel trong cây nguồn, tạo cơ sở dữ liệu từ các tệp .cmd
python3 scripts/clang-tools/gen_compile_commands.py
"$NEO" index --compile-commands compile_commands.json --jobs 8
"$NEO" index --verify
"$NEO" index --diagnostics > neo-diagnostics.json
"$NEO" graph --from mt7530_probe --symbol dsa_switch_setup --depth 12 --clang-only
"$NEO" graph --from mt7530_probe --symbol mt7530_setup --depth 12
```

Với Kbuild ngoài cây nguồn, đứng tại gốc mã nguồn, truyền cả `--config /path/to/build/.config` và `--compile-commands /path/to/build/compile_commands.json`. Giữ nguyên thư mục build, các header sinh ra và đường dẫn Linux. Dùng NEO_INDEX_HOME riêng cho mỗi phiên bản cấu hình. Trong VS Code chọn **Neo: Index C with Clang Compilation Database**. MCP neo_graph cũng đọc index đã lập. Chạy lệnh index thường sẽ thay thế lớp Clang.

### Tiết kiệm CPU khi chỉ cần một driver

Tạo danh sách con từ các lệnh đã có. Có thể thay hai tùy chọn --prefix bằng --diagnostics neo-diagnostics.json để chỉ lấy các tệp C mà Tree-sitter báo lỗi. Tệp đầu ra phải khác tệp đầu vào. Giữ tệp JSON ở máy nội bộ vì có thể chứa đường dẫn và cờ build riêng tư.

```bash
python3 "$HOME/.local/opt/neo-framework/plugins/filter_compdb.py" compile_commands.json \
  --prefix drivers/net/dsa --prefix net/dsa > dsa-commands.json
"$NEO" index --jobs 6 --compile-commands dsa-commands.json
```

Chỉ bước Clang được thu hẹp. Tree-sitter vẫn lập chỉ mục toàn cây. Lần chạy mới thay index đang có nếu dùng lại NEO_INDEX_HOME.

### Đọc kết quả

- Neo chọn lệnh C hợp lệ đầu tiên của từng tệp trong cây đã quét. Hỗ trợ cả arguments và command. Lệnh trùng, tệp ẩn, tệp ngoài phạm vi và ngôn ngữ khác không được tính thành lần phân tích mới. Không chạy compiler, shell hay build script từ JSON. Chỉ dùng mã nguồn, header, đường dẫn và cơ sở dữ liệu tin cậy.
- Trình chuyển đổi giữ một tập cờ cho macro, include, target, ABI, chuẩn C và tối ưu hóa. Một số cờ GCC, plugin, response file và sysroot riêng có thể không dùng được. Chẩn đoán clean nghĩa là libclang không báo error hoặc fatal với cờ đã chuyển đổi. Các cảnh báo được tắt. Kết quả không thay thế kiểm tra build, liên kết hay chạy trên board.
- `clang_direct` ghi nhận lời gọi trực tiếp sau khai triển macro. Xem declaration_path và declaration_line. Khi đi qua ranh giới tệp, việc nối với định nghĩa vẫn có thể mơ hồ. `--clang-only` chỉ đi theo cạnh này. Để xem callback suy luận qua struct, dùng đồ thị mặc định. Các hàm mới được bổ sung cho tìm symbol và graph, không tính lại toàn bộ vector và chuỗi log từ AST Clang.
- `files_with_parse_errors` luôn là số liệu Tree-sitter thô. Trong diagnostics, clean là tệp C được Clang phân tích thành công, header chỉ có khai báo được quan sát trong một ngữ cảnh, failed là có lệnh nhưng phân tích lỗi, uncovered là chưa có bằng chứng. Nếu không tệp nào thành công, Neo giữ index cũ. Chỉ mục có thể chứa mã, đường dẫn và thông tin chẩn đoán riêng tư.
- Neo kiểm tra SHA-256 của compile_commands.json và .config khi mở index. Xây lại sau khi sửa cờ, header, toolchain hoặc mã nguồn. --verify chỉ kiểm tra tệp trong cây nguồn theo thời gian sửa và kích thước. Không tự theo dõi header ở bên ngoài.
- [Báo cáo 0.7.0](./benchmark07.json) và [đối chiếu 7.493 tệp gốc](./recovery.csv). Để kiểm tra từ CLI sau khi lập chỉ mục, chạy `python3 "$HOME/.local/opt/neo-framework/plugins/bench_compdb.py"` tại gốc cây Linux hoặc OpenWrt tương ứng của báo cáo.

## Cấu hình kernel và macro

Chạy neo index tại thư mục gốc mã nguồn trước khi dùng CLI, MCP hoặc VS Code. Neo tự đọc .config nếu có. Chỉ dùng cấu hình Kconfig hoàn chỉnh vì khóa CONFIG_ vắng mặt được coi là tắt. Khi build ngoài cây nguồn, chọn cấu hình từ thư mục build. Sau khi đổi .config, xây lại index với cùng tùy chọn. CLI từ chối dùng chỉ mục khi SHA-256 cấu hình đã thay đổi. Chỉ giữ một index hoạt động cho mỗi root trong mỗi NEO_INDEX_HOME.

```bash
"$NEO" index --config /path/to/build/.config --jobs 10
"$NEO" index --verify
"$NEO" index --diagnostics > /tmp/neo-recovery.json
"$NEO" graph --from mt7530_probe --symbol mt7530_setup --depth 12 --cpp-root /path/to/build
```

- `--config none` bỏ qua .config. Biểu thức không xác định giữ các nhánh khả dĩ. Dùng riêng .config firmware khi lập chỉ mục OpenWrt và .config kernel khi lập chỉ mục cây Linux đã áp patch. Không dùng fragment target/linux thay cho .config đầy đủ.
- Hỗ trợ ifdef, ifndef, if, elif, else, endif, defined, IS_BUILTIN, IS_MODULE, IS_ENABLED, !, &&, || và so sánh số nguyên thông dụng. Giá trị m tạo CONFIG_*_MODULE. Chuỗi và số vượt miền int64 chỉ được biểu diễn như cờ bật. Chưa mô phỏng toàn bộ CPP, header include, định nghĩa cục bộ trong điều kiện, cờ dịch riêng, IS_REACHABLE hay chọn tệp theo Makefile.
- Chuẩn hóa một số annotation, vòng lặp và khai báo macro trước khi tạo AST. Khai báo macro cấp tệp có thể được coi là khai báo mờ, không sinh hàm từ thân macro. Giữ số dòng. macro_candidate là suy luận từ alias hoặc wrapper đơn giản trước điểm gọi trong cùng tệp. Hỗ trợ thêm dạng (*ops->method)(). Kiểm tra các trường excluded, unknown, decided và normalized trong diagnostics của tệp còn lỗi.
- Tùy chọn --cpp-root chỉ đọc đầu ra .i có sẵn trong thư mục build tin cậy, tối đa 256 MiB cho truy vấn. Neo không tự chạy make. token_at_line cho biết có tên tại dòng tương ứng theo line marker. not_observed là không thấy token ở dòng đó. unavailable là thiếu bằng chứng. Kiểm tra độ mới, đúng source và config của .i trước khi dùng. Các kết quả này không xác nhận cạnh gọi khi chạy.
- [Báo cáo 0.6.0](./benchmark06.json) có số liệu đối chiếu, thời gian và đường gọi. Phân tích offline dùng 0 lượt gọi model.

## Trace toàn cây kernel

Lập chỉ mục một lần tại gốc source Linux. Nên đặt cây kernel trong filesystem Linux của WSL. Ổ Windows qua /mnt có thể chậm hơn. Cần libsqlite3.so.0, libstdc++.so.6 và khoảng 2 GiB trống cho chỉ mục, bản tạm và lần xây lại. Không cần Ollama, Copilot, compiler, tài khoản hoặc kết nối mạng.

```bash
NEO="$HOME/.local/opt/neo-framework/neo"
cd /path/to/linux
"$NEO" index --jobs 8
"$NEO" index --status
"$NEO" trace --query 'mt7530-mdio mdio-bus:1f: reset timeout' --from mt7530_probe --limit 3
"$NEO" graph --from mt7530_probe --symbol mt7530_setup --depth 12
"$NEO" graph --symbol mt7530_fdb_cmd --direction callers --depth 1
"$NEO" graph --symbol mt753x_setup --direction callees --depth 1
"$NEO" trace --mode vector --query 'ethernet transmit watchdog'
"$NEO" index --verify
```

- **AST** dùng Tree-sitter C, lấy định nghĩa, tên hàm, phạm vi dòng, chuỗi log, điểm gọi và bảng gán callback trong .c và .h. Quét cả drivers/target. Loại liên kết tượng trưng, tên ẩn và node_modules. Giới hạn 64 MiB mỗi tệp C/header. Nếu xây lỗi, giữ bản cũ.
- **Vector** dùng embedding 384 chiều tính bằng feature hashing có dấu trên tên hàm, tệp, ký hiệu gọi, chuỗi log, trigram và một số từ đồng nghĩa BSP tiếng Anh. Chuẩn hóa và lượng tử hóa int8. Xếp hạng cosine cục bộ. Không dùng mạng neural hoặc dịch vụ embedding. Điểm cosine là tương đồng đặc trưng, không phải xác suất đúng.
- **Hybrid** ưu tiên symbol và chuỗi log, hỗ trợ một số mẫu định dạng printf, xếp hạng bằng vector và tên chip, tìm vector khi không khớp chuỗi. --mode literal bỏ bước vector. --mode scan dùng bộ quét 0.4, phù hợp nếu cần tìm cả DTS, Rust hoặc C++. Mặc định auto dùng chỉ mục khi có.
- **Call graph** hỗ trợ đường gọi tĩnh, gọi ngược, gọi xuôi và callback qua kiểu struct. --file đường/dẫn/tương/đối.c chọn định nghĩa trùng tên. --depth từ 1 đến 16. Đồ thị có giới hạn số nút, cạnh và ứng viên. Kiểm tra truncated, path_truncated và file_recovered. NO_PATH chỉ có nghĩa chưa tìm được trong phạm vi đã xét.
- **Độ mới** chạy index --verify sau khi đổi nhánh, rồi index để xây lại. Xác minh dựa vào thời gian sửa và kích thước, không hash từng tệp. Lúc truy vấn chỉ kiểm tra tệp liên quan. Không chỉnh source trong khi lập chỉ mục. Chỉ mục SQLite lưu tên, cấu trúc và chuỗi từ source, không đưa lên Git. Thư mục riêng mặc định ~/.cache/neo-framework/index-v7. Có thể đặt NEO_INDEX_HOME tuyệt đối quyền 0700, dùng đồng nhất ở CLI, VS Code và MCP.
- **Giới hạn** bộ xử lý điều kiện chỉ hỗ trợ một phần CPP và không suy ra mọi macro, con trỏ hàm, alias hoặc callback gán lúc chạy. Các đường gọi là ứng viên để đối chiếu với DTB, config và runtime trace.

Trong VS Code, mở thư mục kernel và chọn **Neo: Build C AST and Vector Index**. Chọn tên hàm, sau đó chọn **Show Callers**, **Show Callees** hoặc **Find Call Path to Selected Function**. Chọn kết quả để nhảy tới điểm gọi. **Search Code by Vector** nhận cụm từ tiếng Anh. Chạy **Verify Index Freshness** để kiểm tra chỉ mục.

MCP thêm neo_graph, nhận symbol và tùy chọn origin, depth, direction. MCP chỉ đọc chỉ mục có sẵn, không tạo chỉ mục. Hãy chạy neo index trong cùng thư mục và cùng tài khoản Linux trước. Các Copilot skill /neo-index và /neo-graph cũng có trong gói.


## Khi hết quota Copilot

Trong VS Code chọn Extensions → Install from VSIX và mở neo-framework-0.7.0.vsix. Với Remote WSL hãy cài vào WSL. Với VS Code Windows cục bộ, dùng thư mục trên ổ đĩa Windows và WSL Ubuntu-24.04. Cấu hình khác có thể đặt neoFramework.distribution. Mở workspace tin cậy, nhấn Ctrl+Shift+P và tìm Neo.

- **Check Neo Installation** hiển thị phiên bản.
- **Run Boot Skill (Offline)** đọc log đang mở. **Analyze Active Log** chạy quy tắc BSP.
- **Trace Selected Log or Symbol to Code** tìm các vị trí ứng viên và mở dòng được chọn. Đặt con trỏ ở dòng log hoặc bôi đen tên hàm.
- **Run Boot Skill with Local Fallback** cho phép phân loại qua Ollama. **Explain Matches with Local AI** tạo câu hỏi chẩn đoán dựa trên đoạn code. Hai lệnh đều hỏi trước mỗi lần gửi dữ liệu.
- **Turn Active YAML to BSP Plan** tạo tệp JSON cạnh YAML. **Check Staged Changes** chạy neo check. **Show Local Usage** tách token Git review khỏi thống kê phiên extension.

Không yêu cầu tài khoản Copilot. Muốn dùng Phi-3, chạy Ollama tại 127.0.0.1:11434 trong cùng môi trường Linux và kiểm tra bằng `"$NEO" models`. Chỉ cần phi3:latest, phi3:mini hoặc phi3:3.8b. Qwen3.5:4b là tùy chọn. Tắt tính năng cloud của Ollama. Không tự tải model.

## Trace log → C và RAG cục bộ khi dùng --mode scan

Từ thư mục gốc của dự án, thay đường dẫn và số dòng bằng giá trị thực. Log .log, .txt hoặc .dmesg phải nằm trong thư mục đó. Số dòng bắt đầu từ 1.

```bash
NEO="$HOME/.local/opt/neo-framework/neo"
"$NEO" run-log --log boot.log
"$NEO" trace --log boot.log --line 184
"$NEO" trace --query mt7530_setup
# Chỉ khi được phép gửi dữ liệu cho Ollama local
"$NEO" trace --log boot.log --line 184 --assist
```

Tìm theo chuỗi, tên hàm, từ khóa và đường dẫn. Ưu tiên khớp chính xác. Không cần embedding. Giới hạn mỗi lượt là 80.000 tệp hoặc khoảng 512 MiB. Bỏ qua symlink, tệp ẩn, một số thư mục build và tệp lớn hơn 4 MiB. Kiểm tra truncated. Thu hẹp --root nếu SDK lớn. Tên hàm suy ra từ văn bản, chưa có AST hoặc call graph. Cùng một chuỗi log có thể đến từ nhiều driver hoặc nhiều nhánh code.

Mặc định tra cứu không gọi AI. Với --assist, Neo gửi từ khóa, tên hàm, ký hiệu lân cận và tối đa bốn trích đoạn ngắn cho Ollama. Chỉ dùng với source được phép. Bộ lọc bí mật không đảm bảo nhận ra mọi thông tin nhạy cảm. Phi-3 được thử trước Qwen 4B. Câu hỏi AI phải chứa ký hiệu đã tìm thấy. Nếu không xác minh được thì giữ các dòng ứng viên. Không kết luận nguyên nhân gốc hay tự sửa code.

## Copilot Agent Skills

Từ thư mục gốc dự án muốn sử dụng, sao chép các skill cần thiết vào .github/skills sau khi kiểm tra nội dung. Ví dụ cho toàn bộ 10 skill, không ghi đè file hiện có.

```bash
mkdir -p .github/skills
cp -Rn "$HOME/.local/opt/neo-framework/plugins/copilot/skills/." .github/skills/
```

Trong Copilot Chat dùng /neo-bsp, /neo-trace, /neo-turn, /neo-run, /neo-orchestrate, /neo-review, /neo-fix hoặc /neo-cost. Đây là hướng dẫn cho agent, có thể yêu cầu phê duyệt lệnh terminal. /neo-fix đề xuất bản sửa qua agent. Không tự ghi firmware. Copilot có thể dùng quota và gửi ngữ cảnh lên dịch vụ của nhà cung cấp. Khi hết quota, dùng các lệnh Neo trực tiếp trong Command Palette. [Tài liệu GitHub](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills).

## MCP qua stdio cho VS Code và Claude Code

Dùng trong Ubuntu hoặc Remote WSL. Thêm vào cấu hình .vscode/mcp.json của dự án và thay đường dẫn cho đúng. Không ghi đè cấu hình server có sẵn.

```json
{"servers":{"neo":{"type":"stdio","command":"/home/USER/.local/opt/neo-framework/neo","args":["mcp","--root","${workspaceFolder}"]}}}
```

Với [Claude Code](https://code.claude.com/docs/en/mcp), chạy từ thư mục dự án được phép.

```bash
claude mcp add --transport stdio neo -- "$HOME/.local/opt/neo-framework/neo" mcp --root "$PWD"
```

Công cụ gồm neo_turn (xem plan boot hoặc broadband), neo_bsp, neo_run (boot), neo_trace, neo_graph và neo_cost (phiên MCP). Không mở cổng mạng. Chỉ dùng trong thư mục tin cậy. Thông tin trả cho client có thể gồm đường dẫn, tên hàm và phát hiện. Không cung cấp source excerpt mặc định. --share-code cho phép gửi snippet tới client. --allow-local cho phép neo_run gọi Ollama khi client đồng thời gửi assist=true. Kiểm tra chính sách nội bộ trước khi bật. MCP không cấp quota cho client.

## Dùng thêm các tính năng CLI

```bash
NEO="$HOME/.local/opt/neo-framework/neo"
cd "$(dirname "$NEO")"
WORK=$(mktemp -d)
```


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
