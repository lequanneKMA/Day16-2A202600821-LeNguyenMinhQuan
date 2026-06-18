# Kế hoạch Triển khai - Thiết lập Môi trường Cloud AI trên AWS

## 📋 Tổng quan (Overview)
Thiết lập một môi trường huấn luyện/inference Cloud AI bảo mật trên Amazon Web Services (AWS) sử dụng Terraform (Infrastructure as Code - IaC) và Docker. Dự án hỗ trợ hai kịch bản:
1. **GPU Inference (Chính):** Chạy model `google/gemma-4-E2B-it` bằng vLLM trên node GPU `g4dn.xlarge` (NVIDIA T4).
2. **CPU Machine Learning (Dự phòng):** Chạy benchmark phân loại LightGBM trên instance CPU cao cấp (`r5.2xlarge`) với bộ dữ liệu *Credit Card Fraud Detection* từ Kaggle.

---

## 🏗️ Loại dự án (Project Type)
**BACKEND / INFRASTRUCTURE**

---

## 🎯 Tiêu chí thành công (Success Criteria)
- **Hạ tầng:** Khởi tạo thành công VPC, Public/Private Subnets, Internet Gateway, NAT Gateway, các Route Tables, Security Groups, Bastion Host, GPU Node, Application Load Balancer (ALB) thông qua lệnh `terraform apply`.
- **Kết nối:** Có thể SSH vào Bastion Host bằng SSH key, từ đó SSH tiếp vào GPU Node nằm trong Private Subnet.
- **Chạy thực tế (GPU):** vLLM chạy thành công, trả về kết quả inference từ model Gemma khi gọi cURL đến DNS Name của ALB.
- **Chạy thực tế (CPU Dự phòng):** Thực thi thành công file `benchmark.py` trên máy ảo `r5.2xlarge`, lưu kết quả vào file `benchmark_result.json`.
- **Dọn dẹp:** Thực thi lệnh `terraform destroy` thành công, không còn tài nguyên nào chạy trên AWS để tránh phát sinh chi phí lớn.

---

## 🛠️ Công nghệ sử dụng (Tech Stack)
- **Hạ tầng:** Terraform (v1.5+), AWS Provider.
- **Hệ điều hành / AMI:** Ubuntu 22.04 (cho Bastion), Deep Learning Base OSS Nvidia Driver GPU AMI (cho GPU Node) hoặc Amazon Linux 2023 (cho CPU Node).
- **Machine Learning (CPU):** LightGBM, Pandas, Scikit-learn, Numpy, Kaggle CLI, Python 3.
- **Inference (GPU):** Docker, vLLM (`vllm/vllm-openai:latest`), Gemma 4 E2B IT.

---

## 📁 Cấu trúc thư mục (File Structure)
```plaintext
Day16-Track2-Assignment/
├── README_aws.md             # Hướng dẫn gốc của Lab (AWS)
├── aws-ai-setup.md           # Kế hoạch này
├── benchmark.py              # Script chạy benchmark LightGBM (sẽ tạo)
└── terraform/                # Thư mục chứa code Terraform AWS
    ├── main.tf               # Khai báo hạ tầng AWS
    ├── variables.tf          # Định nghĩa các biến cấu hình
    ├── outputs.tf            # Đầu ra sau khi deploy xong
    ├── providers.tf          # Cấu hình provider AWS
    └── user_data.sh          # Script khởi động tự động của GPU Node
```

---

## 📋 Chi tiết các nhiệm vụ (Task Breakdown)

### Phase 1: Chuẩn bị môi trường (P0)
- **Nhiệm vụ 1.1: Cấu hình AWS CLI**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `bash-linux`
  - **Phụ thuộc:** Không có
  - **Đầu vào (INPUT):** AWS Access Key ID, Secret Access Key.
  - **Đầu ra (OUTPUT):** Cấu hình AWS CLI hoàn tất trên máy cá nhân với region `us-east-1`.
  - **Xác minh (VERIFY):** Chạy `aws sts get-caller-identity` để xác nhận tài khoản AWS đã kết nối thành công.

- **Nhiệm vụ 1.2: Kiểm tra Quota & Token**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `brainstorming`
  - **Phụ thuộc:** Nhiệm vụ 1.1
  - **Đầu vào (INPUT):** Truy cập AWS Console / Tài khoản Hugging Face.
  - **Đầu ra (OUTPUT):** Hugging Face Read Token (cho GPU) hoặc Kaggle API JSON Key (cho CPU).
  - **Xác minh (VERIFY):** Kiểm tra quota của `Running On-Demand G and VT instances` trên AWS Service Quotas (phải >= 4 vCPUs) hoặc chuẩn bị sẵn Kaggle API Key.

---

### Phase 2: Cấu hình mã nguồn & Điều chỉnh thông số (P1)
- **Nhiệm vụ 2.1: Thiết lập các biến Terraform**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `clean-code`
  - **Phụ thuộc:** Nhiệm vụ 1.2
  - **Đầu vào (INPUT):** File `terraform/variables.tf`.
  - **Đầu ra (OUTPUT):** Biến môi trường `TF_VAR_hf_token` được set trên terminal (nếu chạy GPU).
  - **Xác minh (VERIFY):** Chạy `echo $TF_VAR_hf_token` để kiểm tra.

- **Nhiệm vụ 2.2: Cấu hình CPU Fallback (Nếu không có GPU Quota)**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `clean-code`
  - **Phụ thuộc:** Nhiệm vụ 2.1
  - **Đầu vào (INPUT):** File `terraform/main.tf` và lệnh lấy AMI ID của Amazon Linux 2023.
  - **Đầu ra (OUTPUT):** File `main.tf` được chỉnh sửa: đổi `instance_type` của GPU Node sang `r5.2xlarge`, đổi AMI của Deep Learning sang Amazon Linux 2023.
  - **Xác minh (VERIFY):** Chạy `terraform validate` trong thư mục `terraform/` để xác nhận cú pháp đúng.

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
  - **Đầu vào (INPUT):** Mã nguồn Terraform trong `terraform/`.
  - **Đầu ra (OUTPUT):** Tài nguyên chạy thực tế trên AWS.
  - **Xác minh (VERIFY):** Lệnh `terraform apply` chạy thành công và in ra các Outputs (`alb_dns_name`, `bastion_public_ip`, `endpoint_url`, `gpu_private_ip`).

---

### Phase 4: Kiểm tra & Xác minh thực tế (P2)
- **Nhiệm vụ 4.1: SSH vào GPU Node qua Bastion Host**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `bash-linux`
  - **Phụ thuộc:** Nhiệm vụ 3.1
  - **Đầu vào (INPUT):** Key pair `.pem` và IP của Bastion & GPU Node.
  - **Đầu ra (OUTPUT):** Phiên làm việc SSH hoạt động bên trong GPU Node (hoặc CPU Node) private.
  - **Xác minh (VERIFY):** Thực hiện SSH vào Bastion Host, từ đó SSH tiếp vào private IP của Node.

- **Nhiệm vụ 4.2: Thực hiện Inference hoặc Chạy Benchmark**
  - **Agent:** `test-engineer`
  - **Kỹ năng:** `testing-patterns`
  - **Phụ thuộc:** Nhiệm vụ 4.1, Nhiệm vụ 2.3
  - **Đầu vào (INPUT):** DNS của Load Balancer hoặc file `benchmark.py`.
  - **Đầu ra (OUTPUT):** Kết quả API JSON từ model Gemma hoặc kết quả từ file `benchmark_result.json`.
  - **Xác minh (VERIFY):** Gọi `curl` thử đến địa chỉ Load Balancer hoặc kiểm tra sự tồn tại của file `benchmark_result.json`.

---

### Phase 5: Thu hồi tài nguyên (P0)
- **Nhiệm vụ 5.1: Xóa bỏ hạ tầng tránh phát sinh chi phí**
  - **Agent:** `devops-engineer`
  - **Kỹ năng:** `deployment-procedures`
  - **Phụ thuộc:** Nhiệm vụ 4.2
  - **Đầu vào (INPUT):** Chạy trong thư mục `terraform/`.
  - **Đầu ra (OUTPUT):** Toàn bộ tài nguyên trên AWS bị xóa.
  - **Xác minh (VERIFY):** Màn hình hiển thị `Destroy complete! Resources: X destroyed.`. Kiểm tra lại AWS Console xem các instance đã bị Terminated hoàn toàn chưa.

---

## 🔄 Phase X: Kiểm tra và Nghiệm thu cuối cùng

- [x] Toàn bộ hạ tầng được tạo tự động qua Terraform thành công. (Đã hoàn thành lúc 12:30)
- [x] Xác minh kết nối SSH qua Bastion Host hoạt động. (Đã kết nối thành công qua ProxyJump)
- [x] Chạy thành công API vLLM (GPU) hoặc huấn luyện + kiểm tra LightGBM (CPU). (Đã chạy LightGBM CPU và xuất file benchmark_result.json)
- [ ] Chụp đầy đủ ảnh minh chứng gọi API thành công, kết quả benchmark và bảng chi phí AWS Cost Explorer / Billing Dashboard sau 1 giờ. (Bạn cần chụp ảnh màn hình terminal và Billing Dashboard sau 1 tiếng)
- [ ] Hủy toàn bộ tài nguyên thành công qua `terraform destroy`. (Sẽ thực hiện sau khi bạn chụp ảnh xong)
