# 📊 Task 3: Customer Demographic Analysis — Tour Enquiries EDA

> **Tech Stack:** Python · Pandas · Matplotlib  
> **Dataset:** 2,000 Tour Enquiry records across Indian travel destinations  
> **Goal:** EDA to find popular destinations and group customers by age & income bracket

---

## 📁 File Structure

```
task3-customer-eda/
├── eda_analysis.py               # Main Python EDA script
├── tour_enquiries.csv            # Dataset (2000 records, 14 columns)
├── chart1_top_destinations.png   # Most popular travel destinations
├── chart2_age_group.png          # Enquiries by age group (bar)
├── chart3_age_histogram.png      # Age distribution histogram
├── chart4_income_bracket.png     # Enquiries by income bracket (bar)
├── chart5_income_histogram.png   # Income distribution histogram
├── chart6_dest_by_age.png        # Top 5 destinations × age group
├── chart7_budget_by_income.png   # Avg travel budget by income bracket
├── chart8_travel_type.png        # Enquiries by travel type
├── chart9_monthly_trend.png      # Seasonal monthly enquiry trend
├── chart10_conversion_age.png    # Conversion rate by age group
└── README.md
```

---

## 🗂️ Dataset Columns

| Column | Type | Description |
|---|---|---|
| `Enquiry_ID` | str | Unique ID (ENQ00001…) |
| `Customer_Name` | str | Customer full name |
| `Age` | int | Customer age (18–70) |
| `Gender` | str | Male / Female / Other |
| `City` | str | Customer's home city |
| `Annual_Income` | int | Annual income in ₹ |
| `Destination` | str | Enquired travel destination |
| `Travel_Type` | str | Adventure / Leisure / Honeymoon / Family… |
| `Travel_Month` | str | Preferred travel month |
| `Duration_Days` | int | Trip duration in days |
| `Budget_INR` | int | Total travel budget in ₹ |
| `Enquiry_Source` | str | Website / Social Media / Agent… |
| `Converted` | str | Yes / No (booked or not) |
| `Group_Size` | int | Number of travellers |

**Derived columns added during EDA:**
- `Age_Group` — binned: 18-25 / 26-35 / 36-45 / 46-55 / 56-70
- `Income_Bracket` — binned: <3L / 3L-6L / 6L-9L / 9L-12L / 12L+

---

## 📊 Charts Generated

| # | Chart | Type | Insight |
|---|---|---|---|
| 1 | Top Travel Destinations | Horizontal Bar | Goa #1 with 286 enquiries |
| 2 | Enquiries by Age Group | Bar Chart | 26–35 most active segment |
| 3 | Age Distribution | Histogram | Mean age 35.1 yrs, near-normal |
| 4 | Enquiries by Income Bracket | Bar Chart | 3L–6L bracket dominates |
| 5 | Income Distribution | Histogram | Median income ₹5.56L |
| 6 | Top 5 Destinations × Age Group | Grouped Bar | Goa popular across all ages |
| 7 | Avg Budget by Income Bracket | Bar Chart | Budget rises sharply with income |
| 8 | Travel Type Distribution | Bar Chart | Leisure > Family > Adventure |
| 9 | Monthly Enquiry Trend | Line + Fill | Peak in Oct, May, Sep |
| 10 | Conversion Rate by Age Group | Bar Chart | 36–45 converts best |

---

## 🔑 Key EDA Findings

- **Top Destination:** Goa — 286 enquiries (14.3% share)
- **Most Active Age Group:** 26–35 years
- **Peak Enquiry Month:** October (holiday season)
- **Best Converting Segment:** Age 36–45
- **Overall Conversion Rate:** 37.8%
- **Average Travel Budget:** ₹38,722
- **Most Common Travel Type:** Leisure, followed by Family

---

## ▶️ How to Run

```bash
# Install dependencies
pip install pandas matplotlib faker numpy

# Run the EDA script
python eda_analysis.py
```

All 10 charts will be saved to a `charts/` folder automatically.

---

## 🧠 Python Concepts Used

| Concept | Used For |
|---|---|
| `pd.read_csv()` | Loading dataset |
| `pd.cut()` | Binning age & income into groups |
| `df.groupby()` | Aggregating by demographic segment |
| `df.value_counts()` | Frequency of destinations, travel types |
| `df.describe()` | Summary statistics |
| `plt.bar()` / `barh()` | Bar and horizontal bar charts |
| `plt.hist()` | Age & income histograms |
| `plt.plot()` + `fill_between()` | Monthly trend line chart |
| `DataFrame.plot(kind='bar')` | Grouped bar (destinations × age) |
| `ax.axvline()` / `axhline()` | Mean/median reference lines |

---

## Author

**Harish** — B.Tech CSE, Malla Reddy Technical Campus, Hyderabad  
Aspiring Data Analyst | Python · Pandas · Power BI · SQL
