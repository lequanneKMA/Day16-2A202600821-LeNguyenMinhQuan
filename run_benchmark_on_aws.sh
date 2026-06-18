#!/bin/bash
set -e

BASTION_IP="3.227.241.126"
PRIVATE_IP="10.0.10.211"
KEY_FILE="terraform/lab-key"

echo "=== 1. Đang tải file benchmark.py lên máy ảo CPU qua Bastion Host ==="
scp -i "$KEY_FILE" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o ProxyCommand="ssh -i $KEY_FILE -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -W %h:%p ubuntu@$BASTION_IP" \
  benchmark.py ec2-user@$PRIVATE_IP:/home/ec2-user/

echo "=== 2. Kết nối SSH vào máy ảo để chuẩn bị dữ liệu và chạy benchmark ==="
ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o ProxyCommand="ssh -i $KEY_FILE -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -W %h:%p ubuntu@$BASTION_IP" \
  ec2-user@$PRIVATE_IP << 'EOF'
  set -e
  echo "Đang ở trong máy ảo CPU. Đang kiểm tra trạng thái cài đặt thư viện..."
  
  # Đợi user data setup hoàn thành cài đặt python packages
  for i in {1..30}; do
    if pip3 list 2>/dev/null | grep -q lightgbm; then
      echo "✅ Các thư viện ML (LightGBM, Pandas, Scikit-learn) đã được cài đặt thành công!"
      break
    fi
    echo "Đang đợi cài đặt thư viện (thử lại lần $i/30)..."
    sleep 10
  done

  # Tạo thư mục và tải dữ liệu từ Google/TensorFlow mirror nếu chưa có
  mkdir -p ~/ml-benchmark
  if [ ! -f ~/ml-benchmark/creditcard.csv ]; then
    echo "Đang tải bộ dữ liệu Credit Card Fraud Detection (150MB)..."
    curl -L -o ~/ml-benchmark/creditcard.csv https://storage.googleapis.com/download.tensorflow.org/data/creditcard.csv
    echo "✅ Tải dữ liệu thành công!"
  fi

  # Di chuyển file benchmark.py vào đúng vị trí và chạy
  mv ~/benchmark.py ~/ml-benchmark/benchmark.py
  cd ~/ml-benchmark
  
  echo "=== 3. Đang thực thi benchmark.py ==="
  python3 benchmark.py
EOF

echo "=== 4. Tải file kết quả benchmark_result.json về máy local ==="
scp -i "$KEY_FILE" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  -o ProxyCommand="ssh -i $KEY_FILE -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -W %h:%p ubuntu@$BASTION_IP" \
  ec2-user@$PRIVATE_IP:/home/ec2-user/ml-benchmark/benchmark_result.json ./

echo "=== HOÀN THÀNH ==="
echo "Kết quả benchmark đã được lưu tại file local: benchmark_result.json"
cat benchmark_result.json
