# 🏥 Healthcare Patient Admission Trends — EDA

![Python](https://img.shields.io/badge/Python-3.8%2B-blue?logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-2.0%2B-150458?logo=pandas&logoColor=white)
![Seaborn](https://img.shields.io/badge/Seaborn-0.13%2B-4C72B0)
![Matplotlib](https://img.shields.io/badge/Matplotlib-3.7%2B-11557C)
![License](https://img.shields.io/badge/License-MIT-green)

An end-to-end **Exploratory Data Analysis (EDA)** project on hospital patient admissions. The pipeline generates a realistic synthetic dataset, detects and handles outliers, uncovers seasonal admission patterns, and visualises key clinical metrics across 7 departments over 4 years (2020–2023).

---

## 📊 Dashboard Preview

![EDA Dashboard](healthcare_eda.png)

---

## 🔍 Project Overview

| Item | Detail |
|---|---|
| **Records** | 5,000 synthetic patient admissions |
| **Period** | January 2020 – December 2023 |
| **Departments** | Cardiology, Orthopedics, Neurology, Pediatrics, Emergency, Oncology, General Surgery |
| **Key metrics** | Length of Stay (LOS), readmission rate, seasonal admission volume |

---

## 📁 Project Structure

```
healthcare-eda/
│
├── healthcare_eda.py       # Main EDA script
├── healthcare_eda.png      # Output dashboard (auto-generated)
├── requirements.txt        # Python dependencies
└── README.md
```

---

## ⚙️ Setup & Installation

**1. Clone the repository**
```bash
git clone https://github.com/your-username/healthcare-eda.git
cd healthcare-eda
```

**2. Create a virtual environment (recommended)**
```bash
python -m venv venv
source venv/bin/activate        # macOS / Linux
venv\Scripts\activate           # Windows
```

**3. Install dependencies**
```bash
pip install -r requirements.txt
```

**4. Run the analysis**
```bash
python healthcare_eda.py
```

The dashboard image `healthcare_eda.png` will be saved in the project directory.

---

## 📦 Requirements

```
pandas>=2.0
numpy>=1.24
matplotlib>=3.7
seaborn>=0.13
scipy>=1.11
```

> Save these to `requirements.txt` and install with `pip install -r requirements.txt`.

---

## 🧪 Pipeline Stages

### 1 · Synthetic Data Generation
Generates 5,000 patient records with realistic attributes — department-specific LOS distributions, seasonal admission weights per quarter, age, gender, discharge type, and a ~3% outlier injection to simulate real-world data noise.

### 2 · Outlier Detection & Handling
Outliers in Length of Stay are identified using the **IQR method per department** (not a global threshold, since each department has a fundamentally different LOS baseline). Detected outliers (~3.1%) are **winsorized at the 99th percentile per department** to preserve distribution shape while limiting extreme distortion.

### 3 · Seasonal Trend Analysis
Monthly and quarterly admission volumes are aggregated and visualised to reveal seasonal patterns — e.g., Cardiology and Pediatrics spike in Q1 (winter), while Orthopedics rises in Q3 (summer injuries).

### 4 · Department-level LOS Analysis
Mean, median, standard deviation, and IQR of cleaned LOS are computed per department. Box plots and bar charts with error bars surface both central tendency and spread.

### 5 · Readmission Rate Analysis
30-day readmission rates are calculated per department and benchmarked against the standard 15% threshold.

---

## 📈 Key Findings

- **Oncology** has the highest average LOS at **9.8 days** with the widest spread (σ = 7.2)
- **Emergency** has the tightest LOS distribution: **2.5 days ± 2.0** — consistent with short-stay design
- **Cardiology & Pediatrics** exhibit strong Q1/Q4 seasonal spikes driven by winter respiratory and cardiac events
- **Orthopedics (16.1%)** and **Neurology (15.8%)** exceed the 15% readmission benchmark and may warrant clinical review
- **154 outliers (3.1%)** flagged across all departments before winsorization

---

## 📊 Visualisations Included

| Chart | Description |
|---|---|
| Monthly Admissions Line Chart | Full time-series trend 2020–2023 with year markers |
| Quarterly Grouped Bar Chart | Year-over-year quarterly volume comparison |
| Department Volume Bar | Total admissions per department (horizontal) |
| LOS Bar Chart with Error Bars | Mean LOS ± 1 SD per department, winsorized |
| LOS Box Plots | Distribution shape and spread per department |
| Monthly Heatmap | Admission density by department × month |
| Readmission Rate Bar | 30-day readmission rate vs 15% benchmark |

---

## 🛠️ Tech Stack

- **Python 3.8+**
- **Pandas** — data manipulation and aggregation
- **NumPy** — synthetic data generation and numerical operations
- **Seaborn** — statistical visualisation and heatmaps
- **Matplotlib** — figure layout and custom styling
- **SciPy** — statistical utilities

---

## 📄 License

This project is licensed under the [MIT License](https://opensource.org/licenses/MIT). Feel free to use, adapt, and build on it.

---

## 🙋 Author

**Your Name**
[GitHub](https://github.com/your-username) · [LinkedIn](https://linkedin.com/in/your-profile)

> ⭐ If you found this useful, consider starring the repo!
