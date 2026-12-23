# Neo Framework 0.7.0 • Clang/LLVM 18

[Đo lường và chuỗi gọi](./benchmark07.json) · [Danh sách tệp](./recovery.csv) · [Linux 6.6](https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.6.tar.xz) · [OpenWrt v24.10.0](https://github.com/openwrt/openwrt/tree/v24.10.0)

### Phạm vi đối chiếu

So sánh theo đường dẫn của 7.493 tệp Tree-sitter từng báo lỗi trên cây Linux 6.6 gốc. Neo giữ nguyên cờ lỗi của Tree-sitter. Lớp Clang bổ sung định nghĩa và thay các cạnh gọi trực tiếp của hàm đã khớp bằng dữ liệu phân tích sau tiền xử lý. Các hàng trong CSV phân biệt clean (tệp C được Clang phân tích không lỗi), header (thấy ít nhất một khai báo), failed và uncovered. Hai cấu hình được lập chỉ mục độc lập. Không ghép đồ thị của các cấu hình khác nhau.

| Chỉ số | Số tệp |
|---|---:|
| Tệp C gốc có AST Clang sạch | 1210 |
| Header gốc quan sát được trong bản dịch sạch | 356 |
| Còn lỗi Clang khi phân tích | 0 |
| Chưa có bằng chứng từ hai cấu hình | 5927 |

### Linux 6.6

1. WSL2 Ubuntu 24.04 x86-64, cấu hình DSA ở phần 0.6.0. Build GCC bằng `make -j11 vmlinux modules` cho ra vmlinux và 9 module .ko. Tạo compile_commands.json bằng scripts/clang-tools/gen_compile_commands.py. Cây đã build có 57.013 tệp C/header, nhiều hơn 84 tệp so với cây gốc. Tree-sitter báo lỗi ở 7.498 tệp gồm 5 tệp tăng thêm. Không đưa tệp mới vào mẫu số 7.493.
2. Từ 2.896 lệnh, lấy 2.850 tệp C duy nhất. Có 43 lệnh assembly, 2 bản ghi C trùng và một tệp C ẩn. Kết quả 2850/2.850 tệp Clang sạch, 12 worker, 402.014 giây gồm tạo index Tree-sitter. Chi phí CPU phụ thuộc tải máy, không tính thời gian build kernel. Có 810 tệp C trong nhóm gốc được phân tích thành công.
3. Thử thêm 410 tệp mạng chưa có lệnh trong bản build chính. Dùng LLVM=1 trên bản sao allmodconfig x86-64, tắt BTF, module signing và WERROR. Kbuild tạo 400 object độc lập. 400/400 lệnh qua Clang. Mười mục không tạo được object theo cách này được liệt kê trong JSON, gồm tệp .c được include từ tệp khác, mã cho kiến trúc khác và mã cần BTF. Đã lần được hai cạnh Clang từ bcm_sf2_port_setup qua bcm_sf2_recalc_clock tới bcm_sf2_num_active_ports trong bcm_sf2.c. Đây là thử nghiệm bổ sung theo mục tiêu, không phải bản build thành công toàn bộ allmodconfig.
4. Đường gọi MT7530 có 5 cạnh trực tiếp từ Clang và 2 ứng viên callback từ phân tích struct. Macro SYSCALL_DEFINE3 ở net/socket.c:1720 sinh chuỗi __x64_sys_socket → __se_sys_socket → __do_sys_socket → __sys_socket. Đã kiểm tra hai đầu chuỗi trong net/socket.o bằng nm. Kiểm tra symbol không xác nhận đường chạy runtime.

### OpenWrt

Quét toàn bộ 701 tệp C/header trong cây OpenWrt sau defconfig RAMIPS MT7621. Dùng 9 lệnh host scripts/config từ clang -MJ và 4 object driver Ralink MIPS32 little-endian (mt7530, mtk_eth_soc, mdio, ethtool). Driver dùng Linux 6.6 gốc, cấu hình chuẩn bị từ fragment mt7621, header generic OpenWrt và hai patch 894 ethtool_puts và 720 no-auto-carrier-off, thêm CONFIG_NET_RALINK_MDIO. Có cảnh báo so sánh kiểu con trỏ tại mtk_eth_soc.c:367. Không build firmware hoặc boot router. OpenWrt 24.10.0 dùng bản vá kernel 6.6.73 riêng trong quy trình build firmware chuẩn.

Cả 13 lệnh qua Clang. Trong 82 tệp Tree-sitter báo lỗi có 6 tệp C được Clang phân tích thành công, 1 header có khai báo, 75 tệp chưa có bằng chứng. Hàm fe_driver_init sinh từ module_platform_driver tại mtk_eth_soc.c:1664 có trong object thực tế. Đường gọi MT7530 từ apply_config qua write_vlan_entry đến vtcr có 2 cạnh trực tiếp.

Chạy lại bằng plugins/bench_kernel66.py, plugins/bench_openwrt.py và plugins/bench_compdb.py từ thư mục gốc dự án tương ứng sau khi index. Tất cả các truy vấn này dùng 0 lượt gọi model. Các bảng sau đây là số liệu lịch sử.
# Neo Framework 0.6.0 • Linux và OpenWrt

[JSON kết quả](./benchmark06.json) · [Linux 6.6](https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.6.tar.xz) · [OpenWrt 24.10.0](https://github.com/openwrt/openwrt/tree/v24.10.0)

| Cây nguồn | Tệp .c/.h | Tệp lỗi AST 0.5 → 0.6 | Hết báo lỗi, không loại dòng theo điều kiện | Hết báo lỗi, có loại dòng | Lỗi mới |
|---|---:|---:|---:|---:|---:|
| Linux 6.6 x86_64 defconfig + DSA MT7530 | 56.929 | 20.483 → 7.493 | 9.700 | 3.290 | 0 |
| OpenWrt RAMIPS MT7621 Xiaomi Mi Router 4A Gigabit | 701 | 181 → 82 | 62 | 37 | 0 |

So sánh theo đường dẫn trên cùng tập C/header. Chỉ số là số tệp Tree-sitter còn báo lỗi sau chuẩn hóa. Chuẩn hóa có thể làm mất chi tiết macro. Hết báo lỗi không đảm bảo AST chính xác. Vẫn lập chỉ mục cả những driver không được build. Cây OpenWrt sau make defconfig gồm mã có sẵn và tệp sinh ra, chưa tải toàn bộ feeds, toolchain và kernel vendor. Chưa build firmware hoặc boot router.

- Linux dùng 10 worker trên WSL2, 55,797 giây và 715.255.808 byte. Mỗi ca truy vấn lặp ba lần. Sáu ca Linux và bốn ca OpenWrt đều qua, 0 lượt gọi model. OpenWrt kiểm tra fe_probe, mt7530_vtcr và đường gọi qua mt7530_write_vlan_entry.
- Đối chiếu gcc -E với include/linux/kconfig.h cho 12 điều kiện nhân 3 trạng thái n/m/y. Kbuild biên dịch các object và xuất .i cho drivers/net/dsa/mt7530-mdio, drivers/net/dsa/mt7530 và net/dsa/dsa với cùng .config Linux. Xác nhận token theo số dòng tại 7 điểm gọi và 2 gán callback.
- Để lặp lại, dùng scripts/config bật NET_DSA, NET_DSA_MT7530, NET_DSA_MT7530_MDIO, NET_DSA_TAG_MTK, BRIDGE, VLAN_8021Q, NET_SWITCHDEV sau defconfig, rồi olddefconfig. Với OpenWrt, chọn TARGET_ramips, TARGET_ramips_mt7621 và TARGET_ramips_mt7621_DEVICE_xiaomi_mi-router-4a-gigabit trước make defconfig. Chạy neo index ở từng root. Dùng python3 với plugins/bench_kernel66.py, plugins/check_gcc.py tại gốc Linux và plugins/bench_openwrt.py tại gốc OpenWrt. Các bảng phía dưới là lịch sử của bản cũ.

# Neo Framework 0.5.0 • Linux 6.6

[Chỉ số và từng cạnh của đường gọi](./kernel-6.6.json) · [Mã nguồn kernel tham chiếu](https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.6.tar.xz)

Chạy trên WSL2 Ubuntu 24.04 x86-64, CPU Intel i7-10700, 10 worker. SHA-256 tar.xz d926a06c63dd8ac7df3f86ee1ffc2ce2a3b81a2d168484e76b5b389aba8e56d0 đối chiếu với [danh sách của kernel.org](https://cdn.kernel.org/pub/linux/kernel/v6.x/sha256sums.asc). Không kèm source kernel hoặc index trong gói.

| Chỉ số | Kết quả |
|---|---:|
| Tệp thường trong cây nguồn | 81.703 |
| Tệp C/header đã phân tích | 56.929 / 56.929 |
| Hàm và vector 384 chiều | 673.899 |
| Biểu thức gọi nhận diện được | 3.946.777 |
| Tệp có lỗi cú pháp hoặc cần phục hồi | 20.483 |
| Dung lượng chỉ mục | 737.607.680 byte |
| Thời gian xây chỉ mục CLI | 52,664 s |
| Lượt gọi model | 0 |

Mọi tệp C/header đã được đưa vào trình phân tích. Lỗi cú pháp cục bộ có thể làm thiếu hoặc sai kết quả. Không dùng số lượng biểu thức gọi để suy ra số cạnh đã phân giải. Không tính thời gian tải, giải nén hoặc biên dịch kernel.

## Kiểm tra trên toàn bộ chỉ mục

Trung vị ba lượt mỗi bài, gồm khởi động CLI. Lặp lại bằng python3 "$HOME/.local/opt/neo-framework/plugins/bench_kernel66.py" tại gốc Linux 6.6 sau khi lập chỉ mục.

| Đầu vào | Kiểm tra | Trung vị |
|---|---|---:|
| Lỗi PCIe của [OpenWrt #8295](https://github.com/openwrt/openwrt/issues/8295) | mt7621_pcie_probe dòng 502 | 252,6 ms |
| Lỗi cấp phát PCI BAR cùng log | pci_assign_resource dòng 356 | 369,1 ms |
| Link down của [OpenWrt #17320](https://github.com/openwrt/openwrt/issues/17320) | phylink_link_down dòng 1408 trong top 3 | 305,6 ms |
| Symbol mt7530_setup | Định nghĩa dòng 2192 | 139,4 ms |
| Vector cho ethernet transmit watchdog | mv643xx_eth_tx_timeout dòng 2600 trong top 5 | 368,5 ms |
| Reset timeout của [OpenWrt #18405](https://github.com/openwrt/openwrt/issues/18405) | Ba dòng và đường 7 cạnh đến mt7530_setup | 328,6 ms |

Đường từ [mt7530_probe](https://github.com/torvalds/linux/blob/v6.6/drivers/net/dsa/mt7530-mdio.c#L217) qua DSA có năm lời gọi trực tiếp và hai bước qua callback. Đã kiểm tra số dòng, tên hàm và điểm gán callback trong source Linux 6.6. Xem [ds->ops->setup](https://github.com/torvalds/linux/blob/v6.6/net/dsa/dsa.c#L652), [gán setup](https://github.com/torvalds/linux/blob/v6.6/drivers/net/dsa/mt7530.c#L3113), [gọi sw_setup](https://github.com/torvalds/linux/blob/v6.6/drivers/net/dsa/mt7530.c#L3039) và [bảng chip](https://github.com/torvalds/linux/blob/v6.6/drivers/net/dsa/mt7530.c#L3152).

Các bài trên là hồi quy, không phải đánh giá độ chính xác trên mẫu độc lập. Ba log được phát lại bằng các cụm thông báo chọn lọc. Phiên bản kernel của thiết bị có thể khác. Không build, flash hay chạy kernel trên router. Không dùng LLM cho việc lập chỉ mục hay các bài này.

## Các báo cáo trước đây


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
