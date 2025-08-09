#!/bin/sh
echo "=== OpenWrt USB Extroot Installer ==="
echo "⚠️ Lưu ý: USB sẽ bị format sang ext4 và xóa toàn bộ dữ liệu!"
read -p "Nhấn Enter để tiếp tục hoặc Ctrl+C để hủy..."

# Cài gói cần thiết
opkg update
opkg install block-mount kmod-usb-storage kmod-fs-ext4 e2fsprogs fdisk

# Xác định thiết bị USB
DEV=$(blkid | grep -o '/dev/sd[a-z][0-9]*' | head -n 1)
if [ -z "$DEV" ]; then
    echo "Không tìm thấy USB. Hãy chắc chắn USB đã cắm vào router!"
    exit 1
fi
echo "USB phát hiện: $DEV"

# Unmount nếu đang mount
umount "$DEV" 2>/dev/null

# Format sang ext4
mkfs.ext4 -F "$DEV"

# Mount tạm
mkdir -p /mnt/usb
mount "$DEV" /mnt/usb

# Copy dữ liệu rootfs sang USB
tar -C /overlay -cvf - . | tar -C /mnt/usb -xvf -

# Cấu hình fstab
block detect > /etc/config/fstab
sed -i '/config mount/,$d' /etc/config/fstab
cat >> /etc/config/fstab <<EOF
config mount
    option target '/overlay'
    option device '$DEV'
    option fstype 'ext4'
    option options 'rw,sync'
    option enabled '1'
    option enabled_fsck '0'
EOF

# Hoàn tất
echo "=== Hoàn tất! Khởi động lại router để áp dụng extroot ==="
