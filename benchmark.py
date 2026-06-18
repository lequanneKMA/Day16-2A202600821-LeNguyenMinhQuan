import os
import time
import json
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score, accuracy_score, f1_score, precision_score, recall_score
import lightgbm as lgb

def main():
    print("=== STARTING LIGHTGBM CPU BENCHMARK ===")
    
    # Path to the dataset
    data_path = os.path.expanduser("~/ml-benchmark/creditcard.csv")
    if not os.path.exists(data_path):
        data_path = "./creditcard.csv"
        
    if not os.path.exists(data_path):
        raise FileNotFoundError(
            f"Dataset not found at '{os.path.expanduser('~/ml-benchmark/creditcard.csv')}' "
            f"or './creditcard.csv'. Please make sure to download it first."
        )

    # 1. Load Data
    print(f"Loading dataset from: {data_path}...")
    start_time = time.time()
    df = pd.read_csv(data_path)
    load_time = time.time() - start_time
    print(f"Dataset loaded successfully in {load_time:.4f} seconds.")
    print(f"Shape: {df.shape[0]} rows, {df.shape[1]} columns.")

    # 2. Preprocessing
    X = df.drop(columns=['Class'])
    y = df['Class']
    
    # Train / Test split
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    # 3. Training
    print("Training LightGBM model...")
    X_tr, X_val, y_tr, y_val = train_test_split(
        X_train, y_train, test_size=0.1, random_state=42, stratify=y_train
    )
    train_data = lgb.Dataset(X_tr, label=y_tr)
    val_data = lgb.Dataset(X_val, label=y_val, reference=train_data)
    
    params = {
        'objective': 'binary',
        'metric': 'auc',
        'boosting_type': 'gbdt',
        'n_jobs': -1,  # Use all available CPU cores
        'verbose': -1,
        'random_state': 42
    }
    
    start_train = time.time()
    # Train model with early stopping
    gbm = lgb.train(
        params,
        train_data,
        num_boost_round=100,
        valid_sets=[val_data],
        callbacks=[lgb.early_stopping(stopping_rounds=10, verbose=False)]
    )
    train_time = time.time() - start_train
    best_iter = gbm.best_iteration
    print(f"Training completed in {train_time:.4f} seconds. Best iteration: {best_iter}")

    # 4. Evaluation
    print("Evaluating model...")
    y_pred_prob = gbm.predict(X_test)
    y_pred = (y_pred_prob >= 0.5).astype(int)

    auc = roc_auc_score(y_test, y_pred_prob)
    accuracy = accuracy_score(y_test, y_pred)
    f1 = f1_score(y_test, y_pred)
    precision = precision_score(y_test, y_pred)
    recall = recall_score(y_test, y_pred)

    print(f"AUC-ROC: {auc:.6f}")
    print(f"Accuracy: {accuracy:.6f}")
    print(f"F1-Score: {f1:.6f}")
    print(f"Precision: {precision:.6f}")
    print(f"Recall: {recall:.6f}")

    # 5. Latency & Throughput Benchmark
    print("Benchmarking inference speed...")
    
    # Latency: single row prediction
    single_row = X_test.iloc[[0]]
    latencies = []
    for _ in range(100):
        t0 = time.time()
        _ = gbm.predict(single_row)
        latencies.append(time.time() - t0)
    avg_latency = np.mean(latencies) * 1000  # Convert to ms
    
    # Throughput: predicting 1000 rows
    thousand_rows = X_test.iloc[:1000]
    t_start = time.time()
    for _ in range(50):
        _ = gbm.predict(thousand_rows)
    t_end = time.time()
    avg_throughput_time = (t_end - t_start) / 50
    throughput = 1000 / avg_throughput_time  # rows per second

    print(f"Average Inference Latency (1 row): {avg_latency:.4f} ms")
    print(f"Average Inference Throughput (1000 rows): {throughput:.2f} rows/sec")

    # 6. Save results
    results = {
        "load_time_seconds": float(load_time),
        "train_time_seconds": float(train_time),
        "best_iteration": int(best_iter),
        "auc_roc": float(auc),
        "accuracy": float(accuracy),
        "f1_score": float(f1),
        "precision": float(precision),
        "recall": float(recall),
        "inference_latency_ms": float(avg_latency),
        "inference_throughput_rows_per_sec": float(throughput)
    }

    output_file = "benchmark_result.json"
    with open(output_file, 'w') as f:
        json.dump(results, f, indent=4)
        
    print(f"\nResults saved successfully to {output_file}.")
    print("=== BENCHMARK FINISHED ===")

if __name__ == "__main__":
    main()
