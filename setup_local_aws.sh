#!/bin/bash
set -e

echo "=== Cài đặt cục bộ Terraform và AWS CLI ==="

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

# 2. Cài đặt AWS CLI
if command -v aws &> /dev/null; then
    echo "✅ AWS CLI đã được cài đặt: $(aws --version)"
else
    echo "Installing AWS CLI..."
    cd /tmp
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip -o awscliv2.zip
    # Cài đặt vào thư mục cá nhân
    ./aws/install -i "$HOME/.local/aws-cli" -b "$HOME/.local/bin" --update
    rm -rf aws awscliv2.zip
    echo "✅ Đã tải và cài đặt AWS CLI vào $HOME/.local/bin/aws"
fi

# Cập nhật PATH cho session hiện tại
export PATH="$HOME/.local/bin:$PATH"

# Thêm cấu hình PATH vào .bashrc nếu chưa có
if ! grep -q '\.local/bin' "$HOME/.bashrc"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo ""
echo "=== Cài đặt hoàn tất! ==="
echo "Vui lòng chạy lệnh sau để cập nhật lại Terminal của bạn:"
echo "source ~/.bashrc"
echo ""
echo "Sau đó chạy lệnh này để cấu hình tài khoản AWS của bạn:"
echo "aws configure"
