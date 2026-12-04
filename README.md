# Sửa lỗi ô vuông tiếng Việt trên Linux

Sửa lỗi chữ tiếng Việt hiện thành ô vuông (▯) trong Chrome, Firefox và các app Electron trên Linux. Lỗi hay gặp nhất ở các bài Facebook viết bằng **chữ in đậm kiểu Unicode** như 𝐂𝐡𝐚̀𝐨 𝐦𝐮̛̀𝐧𝐠.

| Trước | Sau |
|---|---|
| ![Trước](docs/before.png) | ![Sau](docs/after.png) |

## Cài đặt

Repo này để **riêng tư**, nên máy cài phải có quyền truy cập repo. Có hai cách.

### Cách 1: dùng GitHub CLI (`gh`)

```bash
gh auth login
gh repo clone ivanovmarcus0910/linux-vietnamese-font-fix
cd linux-vietnamese-font-fix
./install.sh
```

### Cách 2: dùng git

```bash
git clone https://github.com/ivanovmarcus0910/linux-vietnamese-font-fix.git
cd linux-vietnamese-font-fix
./install.sh
```

Khi được hỏi mật khẩu, dùng **Personal Access Token** của GitHub chứ không phải mật khẩu tài khoản.

### Máy không có tài khoản GitHub

Trên máy đã có repo, nén lại:

```bash
git archive --format=tar.gz -o vn-font-fix.tar.gz HEAD
```

Chép file đó sang máy kia (USB, Zalo, Drive...), rồi chạy:

```bash
mkdir vn-font-fix && tar -xzf vn-font-fix.tar.gz -C vn-font-fix
cd vn-font-fix && ./install.sh
```

Sau khi cài: **tắt hẳn trình duyệt** (cả tiến trình nền, ví dụ `pkill chrome`) và các app như Discord, VS Code, Claude rồi mở lại. App chỉ đọc cấu hình font khi khởi động.

Kiểm tra: mở file `test.html` trong trình duyệt. Không còn ô vuông là xong.

### Tùy chọn

| Lệnh | Tác dụng |
|---|---|
| `./install.sh` | Cài cho người dùng hiện tại, vào `~/.config/fontconfig/conf.d` |
| `./install.sh --system` | Cài cho mọi người dùng, vào `/etc/fonts/conf.d` (cần sudo) |
| `./install.sh --no-packages` | Không cài thêm gói font, chỉ chép cấu hình |

Script chỉ dùng `sudo` khi máy còn thiếu font Liberation Sans hoặc DejaVu Serif, hoặc khi chạy với `--system`. Hỗ trợ Ubuntu/Debian/Mint (apt), Fedora (dnf), Arch/Manjaro (pacman), openSUSE (zypper).

## Gỡ cài đặt

```bash
./uninstall.sh            # hoặc ./uninstall.sh --system
```

## Nguyên nhân

Có hai lỗi riêng:

1. **Chữ thường:** Facebook khai báo font `Helvetica, Arial`. Trên nhiều máy Linux, Helvetica được thay bằng **Nimbus Sans**, font này không có chữ tiếng Việt có dấu.
   → [`30-vietnamese-helvetica.conf`](fontconfig/30-vietnamese-helvetica.conf) chuyển Helvetica sang **Liberation Sans**.

2. **Chữ in đậm kiểu Unicode:** Các chữ như 𝐚 là ký hiệu toán học (U+1D400–1D7FF), dấu được ghép vào sau (U+0300 huyền, U+031B móc ơ/ư, U+0309 hỏi...). Chrome dùng font toán học như *Noto Sans Math* để vẽ các chữ này, nhưng font đó không có dấu tiếng Việt nên ra ô vuông.
   → [`31-no-math-fallback.conf`](fontconfig/31-no-math-fallback.conf) ẩn font toán học để dùng **DejaVu Serif**, font có cả chữ toán học lẫn dấu tiếng Việt.

Tự kiểm tra trên máy:

```bash
fc-match Helvetica                 # nên ra: Liberation Sans
fc-match ':charset=1d41a'          # nên ra: DejaVu Serif
```

## Lưu ý

File `31-no-math-fallback.conf` ẩn các font toán học khỏi mọi ứng dụng. Nếu bạn cần hiển thị công thức toán (LaTeX, MathML) bằng các font đó, hãy xóa file đó trong `~/.config/fontconfig/conf.d` (hoặc `/etc/fonts/conf.d`) rồi chạy `fc-cache -f`.
