#!/bin/bash
set -e

echo "=== Cài đặt cục bộ Terraform và Google Cloud SDK ==="

# Tạo thư mục bin cá nhân
mkdir -p "$HOME/.local/bin"

# 1. Cài đặt Terraform
if command -v terraform &> /dev/null; then
    echo "✅ Terraform đã được cài đặt: $(terraform --version | head -n 1)"
else
    echo "Installing Terraform..."
    cd /tmp
    curl -LO https://releases.hashicorp.com/terraform/1.8.5/terraform_1.8.5_linux_amd64.zip
    unzip -o terraform_1.8.5_linux_amd64.zip
    mv terraform "$HOME/.local/bin/"
    rm -f terraform_1.8.5_linux_amd64.zip
    echo "✅ Đã tải và cài đặt Terraform vào $HOME/.local/bin/terraform"
fi

# 2. Cài đặt Google Cloud SDK
if command -v gcloud &> /dev/null; then
    echo "✅ Google Cloud SDK đã được cài đặt: $(gcloud --version | head -n 1)"
else
    echo "Installing Google Cloud SDK..."
    cd /tmp
    curl -O https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz
    tar -xf google-cloud-cli-linux-x86_64.tar.gz
    rm -rf "$HOME/google-cloud-sdk"
    mv google-cloud-sdk "$HOME/"
    # Chạy script cài đặt của Google
    "$HOME/google-cloud-sdk/install.sh" --quiet --path-update true --bash-rc true
    rm -f google-cloud-cli-linux-x86_64.tar.gz
    echo "✅ Đã tải và cài đặt Google Cloud SDK vào $HOME/google-cloud-sdk"
fi

# Cập nhật PATH cho session hiện tại
export PATH="$HOME/.local/bin:$HOME/google-cloud-sdk/bin:$PATH"

# Thêm cấu hình PATH vào .bashrc nếu chưa có
if ! grep -q '\.local/bin' "$HOME/.bashrc"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo ""
echo "=== Cài đặt hoàn tất! ==="
echo "Vui lòng chạy lệnh sau để cập nhật lại Terminal của bạn:"
echo "source ~/.bashrc"
echo ""
echo "Sau đó bạn có thể chạy: gcloud auth login"
