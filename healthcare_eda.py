"""
Healthcare Patient Admission Trends — EDA
Tech Stack: Python, Pandas, Seaborn
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
import seaborn as sns
from scipy import stats
import warnings
warnings.filterwarnings("ignore")

# ── Reproducibility ──────────────────────────────────────────────────────────
np.random.seed(42)

# ═══════════════════════════════════════════════════════════════════════════════
# 1. SYNTHETIC DATASET GENERATION
# ═══════════════════════════════════════════════════════════════════════════════
N = 5_000
departments = ["Cardiology", "Orthopedics", "Neurology", "Pediatrics",
                "Emergency", "Oncology", "General Surgery"]

# Department base LOS (days) and std
dept_params = {
    "Cardiology":      (6.5, 3.0),
    "Orthopedics":     (5.0, 2.5),
    "Neurology":       (7.0, 4.0),
    "Pediatrics":      (3.5, 2.0),
    "Emergency":       (2.0, 1.5),
    "Oncology":        (9.0, 5.0),
    "General Surgery": (4.5, 2.5),
}

# Seasonal admission multipliers (Q1–Q4)
seasonal_weights = {
    "Cardiology":      [1.3, 0.9, 0.8, 1.2],
    "Orthopedics":     [1.1, 1.0, 1.2, 0.9],
    "Neurology":       [1.0, 1.0, 1.0, 1.0],
    "Pediatrics":      [1.4, 0.8, 1.1, 1.2],
    "Emergency":       [1.2, 0.9, 1.0, 1.1],
    "Oncology":        [1.0, 1.0, 1.0, 1.0],
    "General Surgery": [1.0, 1.1, 1.0, 0.9],
}

records = []
start = pd.Timestamp("2020-01-01")
end   = pd.Timestamp("2023-12-31")
date_range = (end - start).days

for _ in range(N):
    dept   = np.random.choice(departments)
    mu, sd = dept_params[dept]
    los    = max(1, np.random.normal(mu, sd))

    # Inject outliers (~3 %)
    if np.random.rand() < 0.03:
        los = los * np.random.uniform(4, 8)

    # Seasonal date skew
    quarter_probs = seasonal_weights[dept]
    quarter_probs = np.array(quarter_probs) / sum(quarter_probs)
    quarter = np.random.choice([0, 1, 2, 3], p=quarter_probs)
    month   = quarter * 3 + np.random.randint(0, 3) + 1
    day     = np.random.randint(1, 29)
    year    = np.random.choice([2020, 2021, 2022, 2023])
    try:
        admit_date = pd.Timestamp(year=year, month=month, day=day)
    except Exception:
        admit_date = pd.Timestamp(year=year, month=month, day=28)

    age            = int(np.clip(np.random.normal(52, 18), 1, 99))
    gender         = np.random.choice(["Male", "Female"], p=[0.48, 0.52])
    readmission    = np.random.choice([0, 1], p=[0.85, 0.15])
    discharge_type = np.random.choice(
        ["Home", "Transfer", "AMA", "Expired"],
        p=[0.75, 0.15, 0.07, 0.03]
    )

    records.append({
        "patient_id":     f"P{np.random.randint(10000,99999)}",
        "admit_date":     admit_date,
        "department":     dept,
        "age":            age,
        "gender":         gender,
        "los_days":       round(los, 1),
        "readmission":    readmission,
        "discharge_type": discharge_type,
    })

df = pd.DataFrame(records)
df["admit_date"] = pd.to_datetime(df["admit_date"])
df["year"]       = df["admit_date"].dt.year
df["month"]      = df["admit_date"].dt.month
df["quarter"]    = df["admit_date"].dt.quarter
df["month_name"] = df["admit_date"].dt.strftime("%b")

print(f"Dataset shape : {df.shape}")
print(df.dtypes)
print("\nMissing values:\n", df.isnull().sum())
print("\nBasic stats:\n", df[["age", "los_days"]].describe().round(2))

# ═══════════════════════════════════════════════════════════════════════════════
# 2. OUTLIER DETECTION & HANDLING  (IQR per department)
# ═══════════════════════════════════════════════════════════════════════════════
def flag_outliers_iqr(group, col="los_days", k=1.5):
    q1, q3 = group[col].quantile([0.25, 0.75])
    iqr    = q3 - q1
    lower, upper = q1 - k * iqr, q3 + k * iqr
    return group[col].apply(lambda x: "outlier" if x < lower or x > upper else "normal")

df["los_flag"] = df.groupby("department", group_keys=False).apply(
    lambda g: flag_outliers_iqr(g)
)

n_outliers = (df["los_flag"] == "outlier").sum()
print(f"\nOutliers detected (IQR method): {n_outliers} "
      f"({n_outliers/len(df)*100:.1f}%)")

# Winsorize: cap at 99th percentile per department (vectorised — avoids groupby apply column loss)
caps = df.groupby("department")["los_days"].quantile(0.99).rename("cap")
df = df.join(caps, on="department")
df["los_days_clean"] = df[["los_days", "cap"]].min(axis=1)
df.drop(columns="cap", inplace=True)

# ═══════════════════════════════════════════════════════════════════════════════
# 3. AGGREGATIONS
# ═══════════════════════════════════════════════════════════════════════════════
# Monthly admissions
monthly = (df.groupby(["year", "month", "month_name"])
             .size().reset_index(name="admissions"))
monthly["date"] = pd.to_datetime(
    monthly["year"].astype(str) + "-" + monthly["month"].astype(str) + "-01"
)
monthly.sort_values("date", inplace=True)

# Quarterly admissions
quarterly = (df.groupby(["year", "quarter"])
               .size().reset_index(name="admissions"))
quarterly["period"] = quarterly["year"].astype(str) + "-Q" + quarterly["quarter"].astype(str)

# Dept LOS (cleaned)
dept_los = (df.groupby("department")["los_days_clean"]
              .agg(mean="mean", median="median", std="std",
                   p25=lambda x: x.quantile(0.25),
                   p75=lambda x: x.quantile(0.75))
              .reset_index()
              .sort_values("mean", ascending=False))

# Monthly dept heatmap
heatmap_data = (df.groupby(["department", "month"])
                  .size().unstack(fill_value=0))
month_labels = ["Jan","Feb","Mar","Apr","May","Jun",
                "Jul","Aug","Sep","Oct","Nov","Dec"]
heatmap_data.columns = month_labels

# Readmission by dept
readmission_rate = (df.groupby("department")["readmission"]
                      .mean().reset_index()
                      .rename(columns={"readmission": "readmission_rate"})
                      .sort_values("readmission_rate", ascending=False))

# ═══════════════════════════════════════════════════════════════════════════════
# 4. VISUALISATION
# ═══════════════════════════════════════════════════════════════════════════════
PALETTE   = "#1B2A4A"       # deep navy
ACCENT    = "#E8734A"       # coral
ACCENT2   = "#4ABDE8"       # sky
LIGHT     = "#F5F7FA"
GREY      = "#8E9BAD"
TEXT      = "#1B2A4A"
BG        = "#FFFFFF"

dept_colors = sns.color_palette("muted", len(departments))

plt.rcParams.update({
    "figure.facecolor":   BG,
    "axes.facecolor":     LIGHT,
    "axes.edgecolor":     GREY,
    "axes.labelcolor":    TEXT,
    "axes.titlesize":     12,
    "axes.titleweight":   "bold",
    "axes.labelsize":     10,
    "xtick.color":        GREY,
    "ytick.color":        GREY,
    "text.color":         TEXT,
    "font.family":        "DejaVu Sans",
    "grid.color":         "#DDE3EC",
    "grid.linestyle":     "--",
    "grid.alpha":         0.6,
})

fig = plt.figure(figsize=(20, 24))
fig.patch.set_facecolor(BG)

gs = gridspec.GridSpec(4, 2, figure=fig, hspace=0.45, wspace=0.35)

# ── Title ────────────────────────────────────────────────────────────────────
fig.text(0.5, 0.98, "Healthcare Patient Admission Trends — EDA",
         ha="center", va="top", fontsize=22, fontweight="bold", color=PALETTE)
fig.text(0.5, 0.965, "2020–2023 · 5,000 Admissions · 7 Departments",
         ha="center", va="top", fontsize=13, color=GREY)

# ── [0,0] Monthly admissions line chart ──────────────────────────────────────
ax0 = fig.add_subplot(gs[0, :])
ax0.plot(monthly["date"], monthly["admissions"],
         color=ACCENT, linewidth=2, zorder=3)
ax0.fill_between(monthly["date"], monthly["admissions"],
                 alpha=0.15, color=ACCENT)
for yr in [2020, 2021, 2022, 2023]:
    ax0.axvline(pd.Timestamp(f"{yr}-01-01"), color=PALETTE, lw=0.8,
                linestyle=":", alpha=0.4)
ax0.set_title("Monthly Admissions (2020–2023)")
ax0.set_xlabel("Month")
ax0.set_ylabel("Admissions")
ax0.grid(True, axis="y")
ax0.set_facecolor(LIGHT)
sns.despine(ax=ax0, left=True, bottom=True)

# ── [1,0] Quarterly grouped bar ──────────────────────────────────────────────
ax1 = fig.add_subplot(gs[1, 0])
qpivot = quarterly.pivot(index="quarter", columns="year", values="admissions")
x = np.arange(len(qpivot.index))
bar_w = 0.2
year_colors = [ACCENT, ACCENT2, "#7CB9E8", "#B8D8E8"]
for i, (yr, col) in enumerate(zip(qpivot.columns, year_colors)):
    ax1.bar(x + i * bar_w, qpivot[yr], bar_w, label=str(yr),
            color=col, alpha=0.88)
ax1.set_xticks(x + bar_w * 1.5)
ax1.set_xticklabels([f"Q{q}" for q in qpivot.index])
ax1.set_title("Quarterly Admissions by Year")
ax1.set_ylabel("Admissions")
ax1.legend(title="Year", fontsize=8)
ax1.grid(True, axis="y")
ax1.set_facecolor(LIGHT)
sns.despine(ax=ax1, left=True, bottom=True)

# ── [1,1] Department volume bar (horizontal) ─────────────────────────────────
ax2 = fig.add_subplot(gs[1, 1])
dept_vol = df["department"].value_counts().sort_values()
bars = ax2.barh(dept_vol.index, dept_vol.values,
                color=dept_colors[:len(dept_vol)], alpha=0.85)
for bar, val in zip(bars, dept_vol.values):
    ax2.text(val + 10, bar.get_y() + bar.get_height() / 2,
             f"{val:,}", va="center", fontsize=9, color=TEXT)
ax2.set_title("Total Admissions by Department")
ax2.set_xlabel("Admissions")
ax2.set_facecolor(LIGHT)
ax2.grid(True, axis="x")
sns.despine(ax=ax2, left=True, bottom=True)

# ── [2,0] Avg LOS bar with error bars ────────────────────────────────────────
ax3 = fig.add_subplot(gs[2, 0])
ax3.barh(dept_los["department"], dept_los["mean"],
         xerr=dept_los["std"], color=ACCENT2, alpha=0.85,
         error_kw=dict(ecolor=PALETTE, capsize=4, linewidth=1.4))
ax3.axvline(dept_los["mean"].mean(), color=ACCENT, linestyle="--",
            linewidth=1.5, label=f"Overall mean ({dept_los['mean'].mean():.1f}d)")
ax3.set_title("Avg Length of Stay by Department\n(Winsorized · ±1 SD)")
ax3.set_xlabel("Days")
ax3.legend(fontsize=8)
ax3.set_facecolor(LIGHT)
ax3.grid(True, axis="x")
sns.despine(ax=ax3, left=True, bottom=True)

# ── [2,1] Box plots LOS per dept (cleaned vs raw overlay) ────────────────────
ax4 = fig.add_subplot(gs[2, 1])
dept_order = dept_los["department"].tolist()
sns.boxplot(data=df, x="los_days_clean", y="department",
            order=dept_order, palette="muted",
            flierprops=dict(marker="o", markersize=3, alpha=0.3),
            ax=ax4)
ax4.set_title("LOS Distribution by Department (Winsorized)")
ax4.set_xlabel("Length of Stay (days)")
ax4.set_ylabel("")
ax4.set_facecolor(LIGHT)
ax4.grid(True, axis="x")
sns.despine(ax=ax4, left=True, bottom=True)

# ── [3,0] Monthly heatmap ─────────────────────────────────────────────────────
ax5 = fig.add_subplot(gs[3, 0])
sns.heatmap(heatmap_data, annot=True, fmt="d", cmap="YlOrRd",
            linewidths=0.4, linecolor="white",
            cbar_kws={"label": "Admissions"}, ax=ax5)
ax5.set_title("Monthly Admission Heatmap by Department")
ax5.set_xlabel("Month")
ax5.set_ylabel("")
ax5.tick_params(axis="x", rotation=45)

# ── [3,1] Readmission rate bar ────────────────────────────────────────────────
ax6 = fig.add_subplot(gs[3, 1])
colors_r = [ACCENT if v > 0.15 else ACCENT2
            for v in readmission_rate["readmission_rate"]]
ax6.barh(readmission_rate["department"],
         readmission_rate["readmission_rate"] * 100,
         color=colors_r, alpha=0.85)
ax6.axvline(15, color=PALETTE, linestyle="--", linewidth=1.2,
            label="15% benchmark")
for i, row in readmission_rate.iterrows():
    ax6.text(row["readmission_rate"] * 100 + 0.3,
             list(readmission_rate["department"]).index(row["department"]),
             f"{row['readmission_rate']*100:.1f}%",
             va="center", fontsize=9, color=TEXT)
ax6.set_title("30-day Readmission Rate by Department")
ax6.set_xlabel("Readmission Rate (%)")
ax6.legend(fontsize=8)
ax6.set_facecolor(LIGHT)
ax6.grid(True, axis="x")
sns.despine(ax=ax6, left=True, bottom=True)

plt.savefig("/mnt/user-data/outputs/healthcare_eda.png",
            dpi=160, bbox_inches="tight", facecolor=BG)
print("\n✅ Chart saved → healthcare_eda.png")

# ═══════════════════════════════════════════════════════════════════════════════
# 5. PRINT SUMMARY TABLE
# ═══════════════════════════════════════════════════════════════════════════════
print("\n── Dept LOS Summary (cleaned) ──────────────────────────────────────")
print(dept_los.to_string(index=False, float_format="%.2f"))

print("\n── Outlier counts per department ───────────────────────────────────")
print(df.groupby(["department", "los_flag"]).size()
        .unstack(fill_value=0).to_string())

print("\n── Readmission rates ───────────────────────────────────────────────")
print(readmission_rate.to_string(index=False, float_format="%.3f"))
