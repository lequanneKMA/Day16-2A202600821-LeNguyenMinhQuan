# BÁO CÁO KẾT QUẢ THỰC HÀNH - LAB 16 (PHƯƠNG ÁN DỰ PHÒNG CPU)

*   **Họ và tên:** [Điền tên của bạn]
*   **Mã sinh viên:** [Điền MSV của bạn]
*   **Phương án triển khai:** Triển khai hạ tầng CPU (máy ảo `t3.micro`) và chạy Benchmark mô hình LightGBM trên bộ dữ liệu Credit Card Fraud Detection (theo Phần 7 của tài liệu hướng dẫn).

---

## 1. Kết quả chạy thử nghiệm & Đánh giá mô hình (Thay thế cho API GPU)

Quá trình huấn luyện và đánh giá mô hình LightGBM trên CPU Node đã hoàn thành thành công. Dưới đây là các chỉ số đo lường thực tế thu được từ file `benchmark_result.json`:

| Chỉ số (Metric) | Kết quả thực tế | Ý nghĩa |
|---|---|---|
| **Thời gian nạp dữ liệu** | `3.33 giây` | Tải và nạp bộ dữ liệu 284,807 dòng vào RAM |
| **Thời gian huấn luyện (Train)** | `1.38 giây` | Thời gian huấn luyện mô hình LightGBM |
| **Vòng lặp tốt nhất (Best Iteration)** | `1` | Vòng lặp tối ưu nhất được chọn nhờ Early Stopping |
| **AUC-ROC** | `0.926753` | Độ chính xác phân biệt giao dịch gian lận (Rất cao) |
| **Độ chính xác (Accuracy)** | `99.8912%` | Tỉ lệ dự đoán đúng trên toàn bộ tập test |
| **F1-Score** | `0.735043` | Chỉ số cân bằng giữa Precision và Recall |
| **Precision (Độ chính xác)** | `63.2353%` | Tỉ lệ giao dịch bị gắn nhãn gian lận thực sự là gian lận |
| **Recall (Độ nhạy)** | `87.7551%` | Tỉ lệ phát hiện được các giao dịch gian lận thực tế |
| **Độ trễ dự đoán (Latency - 1 dòng)**| `0.4298 ms` | Thời gian xử lý 1 yêu cầu dự đoán |
| **Thông lượng (Throughput - 1000 dòng)**| `1,426,624.31 rows/s`| Số dòng có thể xử lý trong 1 giây |

### Nội dung file kết quả `benchmark_result.json` tải về máy local:
```json
{
    "load_time_seconds": 3.3338844776153564,
    "train_time_seconds": 1.3839991092681885,
    "best_iteration": 1,
    "auc_roc": 0.9267532702445074,
    "accuracy": 0.9989115550718023,
    "f1_score": 0.7350427350427351,
    "precision": 0.6323529411764706,
    "recall": 0.8775510204081632,
    "inference_latency_ms": 0.42980432510375977,
    "inference_throughput_rows_per_sec": 1426624.3086781723
}
```

---

## 2. Báo cáo thời gian triển khai (Cold Start Time)

*   **Thời gian chạy Terraform để hoàn thành tạo tài nguyên (VPC, ALB, Bastion, NAT, EC2):** `~3 phút 15 giây`.
*   **Thời gian máy ảo khởi động và tự động cài đặt môi trường ML (Python, LightGBM):** `~1 phút`.
*   **Tổng thời gian chuẩn bị (Cold Start Time):** `~4 phút 15 giây` (Đáp ứng mục tiêu đề bài yêu cầu < 15 phút).

---

## 3. Ảnh minh chứng nộp kèm
*(Sinh viên đính kèm các ảnh sau vào thư mục nộp bài)*
1.  `screenshot_terminal.png`: Ảnh chụp terminal chạy lệnh `bash run_benchmark_on_aws.sh` hiển thị đầy đủ bảng log kết quả.
2.  `screenshot_ec2_instances.png`: Ảnh chụp bảng điều khiển AWS EC2 hiển thị 2 máy ảo `AI-Bastion-Host` và `AI-Inference-Node` đang ở trạng thái `Running` tại vùng `us-east-1`.
3.  `screenshot_aws_billing.png`: Ảnh chụp AWS Billing Dashboard hiển thị tài khoản an toàn không phát sinh chi phí vượt định mức.
