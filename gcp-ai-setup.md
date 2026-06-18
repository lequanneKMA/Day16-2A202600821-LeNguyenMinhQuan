# Kế hoạch Triển khai - Thiết lập Môi trường Cloud AI trên GCP

## 📋 Tổng quan (Overview)
Thiết lập một môi trường huấn luyện/inference Cloud AI bảo mật trên Google Cloud Platform (GCP) sử dụng Terraform (Infrastructure as Code - IaC) và Docker. Dự án hỗ trợ hai kịch bản:
1. **GPU Inference (Chính):** Chạy model `google/gemma-4-E2B-it` bằng vLLM trên node GPU NVIDIA T4.
2. **CPU Machine Learning (Dự phòng):** Chạy benchmark phân loại LightGBM trên instance CPU cao cấp (`n2-standard-8`) với bộ dữ liệu *Credit Card Fraud Detection* từ Kaggle.

---

## 🏗️ Loại dự án (Project Type)
**BACKEND / INFRASTRUCTURE**

---

## 🎯 Tiêu chí thành công (Success Criteria)
- **Hạ tầng:** Khởi tạo thành công VPC, Private Subnet, Cloud Router, Cloud NAT, các luật tường lửa IAP, Compute Instance và Load Balancer thông qua lệnh `terraform apply`.
- **Kết nối:** Có thể SSH vào VM nằm trong Private Subnet thông qua Identity-Aware Proxy (IAP).
- **Chạy thực tế (GPU):** vLLM chạy thành công, trả về kết quả inference khi gọi qua URL của Load Balancer.
- **Chạy thực tế (CPU Dự phòng):** Thực thi thành công file `benchmark.py` trên máy ảo `n2-standard-8`, lưu kết quả vào file `benchmark_result.json`.
- **Dọn dẹp:** Thực thi lệnh `terraform destroy` thành công, không còn tài nguyên nào chạy trên GCP để tránh mất tiền.

---

## 🛠️ Công nghệ sử dụng (Tech Stack)
- **Hạ tầng:** Terraform (v1.5+), GCP Provider.
- **Compute Engine:** Deep Learning VM Image (Debian 11 cài sẵn CUDA 12.1 cho GPU, hoặc Debian/AL2023 thông thường cho CPU).
- **Machine Learning (CPU):** LightGBM, Pandas, Scikit-learn, Numpy, Kaggle CLI, Python 3.
- **Inference (GPU):** Docker, vLLM (`vllm/vllm-openai:latest`), Gemma 4 E2B IT.

---

## 📁 Cấu trúc thư mục (File Structure)
```plaintext
Day16-Track2-Assignment/
├── README_gcp.md             # Hướng dẫn gốc của Lab
├── gcp-ai-setup.md           # Kế hoạch này
├── benchmark.py              # Script chạy benchmark LightGBM (sẽ tạo)
└── terraform-gcp/            # Thư mục chứa code Terraform GCP
    ├── main.tf               # Khai báo hạ tầng GCP
    ├── variables.tf          # Định nghĩa các biến cấu hình
    ├── outputs.tf            # Đầu ra sau khi deploy xong
    ├── providers.tf          # Cấu hình provider GCP
    └── user_data.sh          # Script khởi động tự động của VM
```

---

## 📋 Chi tiết các nhiệm vụ (Task Breakdown)

### Phase 1: Chuẩn bị môi trường (P0)
- **Nhiệm vụ 1.1: Xác thực GCP CLI & Cấu hình Project**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `bash-linux`
  - **Phụ thuộc:** Không có
  - **Đầu vào (INPUT):** GCP Project ID.
  - **Đầu ra (OUTPUT):** Cấu hình xác thực gcloud CLI hoàn tất trên máy cá nhân.
  - **Xác minh (VERIFY):** Chạy `gcloud auth list` và `gcloud config get-value project` để kiểm tra tài khoản và Project ID chính xác.

- **Nhiệm vụ 1.2: Kiểm tra Quota & Token**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `brainstorming`
  - **Phụ thuộc:** Nhiệm vụ 1.1
  - **Đầu vào (INPUT):** Truy cập GCP Console / Tài khoản Hugging Face.
  - **Đầu ra (OUTPUT):** Hugging Face Read Token (cho GPU) hoặc Kaggle API JSON Key (cho CPU).
  - **Xác minh (VERIFY):** Kiểm tra sự tồn tại của file `~/.kaggle/kaggle.json` (CPU) hoặc tính hợp lệ của token Hugging Face (GPU).

---

### Phase 2: Cấu hình mã nguồn & Điều chỉnh thông số (P1)
- **Nhiệm vụ 2.1: Thiết lập các biến Terraform**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `clean-code`
  - **Phụ thuộc:** Nhiệm vụ 1.2
  - **Đầu vào (INPUT):** File `terraform-gcp/variables.tf`.
  - **Đầu ra (OUTPUT):** Các biến môi trường được export (`TF_VAR_project_id`, `TF_VAR_hf_token`, v.v.).
  - **Xác minh (VERIFY):** Chạy `printenv | grep TF_VAR` để xác nhận các biến đã được nạp.

- **Nhiệm vụ 2.2: Cấu hình CPU Fallback (Nếu không có GPU Quota)**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `clean-code`
  - **Phụ thuộc:** Nhiệm vụ 2.1
  - **Đầu vào (INPUT):** File `terraform-gcp/main.tf`.
  - **Đầu ra (OUTPUT):** File `main.tf` được chỉnh sửa: comment out block `guest_accelerator`, sửa scheduling sang `MIGRATE`, đổi machine type sang `n2-standard-8` và đổi OS image sang Debian thông thường.
  - **Xác minh (VERIFY):** Chạy `terraform validate` trong thư mục `terraform-gcp/` để xác nhận cú pháp đúng.

- **Nhiệm vụ 2.3: Viết Script chạy benchmark LightGBM (`benchmark.py`)**
  - **Agent:** `backend-specialist`
  - **Kỹ năng:** `python-patterns`
  - **Phụ thuộc:** Không có
  - **Đầu vào (INPUT):** Yêu cầu bài toán phân loại và tính toán metrics (AUC, F1, Latency).
  - **Đầu ra (OUTPUT):** File `benchmark.py` được tạo tại thư mục gốc.
  - **Xác minh (VERIFY):** Chạy `python3 -m py_compile benchmark.py` để kiểm tra lỗi cú pháp Python.

---

### Phase 3: Triển khai hạ tầng (P1)
- **Nhiệm vụ 3.1: Khởi tạo và Apply Terraform**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `deployment-procedures`
  - **Phụ thuộc:** Nhiệm vụ 2.1 (hoặc Nhiệm vụ 2.2 nếu chạy CPU)
  - **Đầu vào (INPUT):** Mã nguồn Terraform trong `terraform-gcp/`.
  - **Đầu ra (OUTPUT):** Tài nguyên chạy thực tế trên GCP.
  - **Xác minh (VERIFY):** Lệnh `terraform apply` chạy thành công và in ra các Outputs (`alb_ip_address`, `endpoint_url`, `gpu_private_ip`).

---

### Phase 4: Kiểm tra & Xác minh thực tế (P2)
- **Nhiệm vụ 4.1: SSH vào VM thông qua IAP**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `bash-linux`
  - **Phụ thuộc:** Nhiệm vụ 3.1
  - **Đầu vào (INPUT):** Tên instance và zone của VM.
  - **Đầu ra (OUTPUT):** Phiên làm việc SSH hoạt động bên trong VM private.
  - **Xác minh (VERIFY):** Chạy lệnh `gcloud compute ssh ai-gpu-node --zone=us-central1-a --tunnel-through-iap`.

- **Nhiệm vụ 4.2: Thực hiện Inference hoặc Chạy Benchmark**
  - **Agent:** `test-engineer`
  - **Kỹ năng:** `testing-patterns`
  - **Phụ thuộc:** Nhiệm vụ 4.1, Nhiệm vụ 2.3
  - **Đầu vào (INPUT):** Endpoint Load Balancer hoặc file `benchmark.py`.
  - **Đầu ra (OUTPUT):** Kết quả API JSON từ model Gemma hoặc kết quả từ file `benchmark_result.json`.
  - **Xác minh (VERIFY):** Kiểm tra phản hồi JSON hoặc kiểm tra sự tồn tại và nội dung của file `benchmark_result.json`.

---

### Phase 5: Thu hồi tài nguyên (P0)
- **Nhiệm vụ 5.1: Xóa bỏ hạ tầng tránh phát sinh chi phí**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `deployment-procedures`
  - **Phụ thuộc:** Nhiệm vụ 4.2
  - **Đầu vào (INPUT):** Chạy trong thư mục `terraform-gcp/`.
  - **Đầu ra (OUTPUT):** Toàn bộ tài nguyên trên GCP bị xóa.
  - **Xác minh (VERIFY):** Màn hình hiển thị `Destroy complete! Resources: X destroyed.`. Kiểm tra lại GCP Console xem VM đã biến mất hoàn toàn chưa.

---

## 🔄 Phase X: Kiểm tra và Nghiệm thu cuối cùng

- [ ] Toàn bộ hạ tầng được tạo tự động qua Terraform thành công.
- [ ] Xác minh kết nối SSH qua IAP hoạt động.
- [ ] Chạy thành công API vLLM (GPU) hoặc huấn luyện + kiểm tra LightGBM (CPU).
- [ ] Chụp đầy đủ ảnh minh chứng gọi API thành công, kết quả benchmark và bảng chi phí GCP Billing Report sau 1 giờ.
- [ ] Hủy toàn bộ tài nguyên thành công qua `terraform destroy`.
