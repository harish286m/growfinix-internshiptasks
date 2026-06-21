# 🏡 Manresa Real Estate — Data Cleaning Project

> **Course:** Data Analytics | **Institution:** Malla Reddy Technical Campus (MRTC)
> **Tech Stack:** Microsoft Excel · Power Query · XLOOKUP / VLOOKUP
> **Dataset:** Manresa Real Estate — Santa Clara County Property Listings (Q1–Q2 2024)

---

## 📌 Project Overview

This project demonstrates end-to-end data cleaning and merging techniques on a realistic, intentionally messy real estate dataset using **Microsoft Excel** and **Power Query**. The goal is to transform 28 raw, inconsistent property listing records into a clean, analysis-ready dataset by resolving duplicates, missing values, text inconsistencies, and format errors — then enriching it with historical sales data via lookup formulas.

---

## 🗂️ Workbook Structure

The Excel file contains **7 sheets**, each serving a distinct role:

| Sheet | Purpose |
|-------|---------|
| `Raw_Property_Listings` | Original messy dataset with all data quality issues |
| `Historical_Sales_Records` | Clean lookup table with prior-year sale data |
| `Zip_Code_Reference` | ZIP code master table for 23 Santa Clara County cities |
| `Cleaned_Property_Data` | Final output after Power Query + XLOOKUP merge |
| `Data_Quality_Report` | Audit summary — issue counts, M Code steps, resolution status |
| `Summary_Dashboard` | Market analysis KPIs, price bands, city & type breakdowns |
| `Power_Query_Guide` | Step-by-step instructions with M Code snippets |

---

## 🧹 Data Quality Issues Addressed

The raw dataset (`Raw_Property_Listings`) contains the following intentional problems:

### 1. Duplicate Records — 4 removed
- `MR-1001`, `MR-1003`, `MR-1022` each appear twice in the raw data
- **Fix:** `Table.Distinct(Source, {"Property_ID"})`

### 2. Invalid / Test Records — 2 removed
- `MR-1013`: All numeric fields are `0` (placeholder record)
- `MR-1014`: State = `"XX"` — clearly a test entry
- **Fix:** `Table.SelectRows(prev, each [List_Price] > 0 and [State] <> "XX")`

### 3. Missing ZIP Codes — 5 filled
ZIP codes were missing in multiple forms:

| Property ID | Raw ZIP Value | Resolution |
|-------------|--------------|------------|
| MR-1007 | `null` | XLOOKUP from `Zip_Code_Reference` by City |
| MR-1008 | `"N/A"` | Replace → null → XLOOKUP |
| MR-1009 | `"NULL"` (text) | Replace → null → XLOOKUP |
| MR-1004 | `""` (blank) | XLOOKUP from `Zip_Code_Reference` |
| MR-1017 | `""` (blank) | XLOOKUP from `Zip_Code_Reference` |

**Fix:**
```
= Table.ReplaceValue(prev, "N/A", null, Replacer.ReplaceValue, {"Zip_Code"})
→ Merge with Zip_Code_Reference on [City] (Left Outer Join)
```

### 4. Inconsistent Text Case — 8 records fixed
Raw data mixed `lowercase`, `UPPERCASE`, and `Proper Case` in Address, City, Property_Type, Agent_Name, and Status fields.

**Fix:**
```
= Table.TransformColumns(prev, {
    {"City", Text.Proper},
    {"Address", Text.Proper},
    {"Agent_Name", Text.Proper},
    {"Property_Type", Text.Proper},
    {"Status", Text.Proper}
  })
```

### 5. Mixed Date Formats — 7 records normalized
The `List_Date` field contained 5 different date formats across records:

| Format Example | Records Affected |
|----------------|-----------------|
| `2024-01-15` (ISO — correct) | Majority |
| `01/25/2024` (MM/DD/YYYY) | MR-1004, MR-1009, MR-1018 |
| `March 10 2024` (Long text) | MR-1010, MR-1025 |
| `10-Mar-24` (DD-Mon-YY) | MR-1011, MR-1023 |
| `2024/03/15` (slash-separated) | MR-1012 |
| `April 8, 2024` (Long with comma) | MR-1020 |

**Fix:** Changed column data type to `Date` in Power Query, which auto-parses all recognized formats. Remaining edge cases handled with `Date.FromText([List_Date])`.

---

## 🔗 XLOOKUP / VLOOKUP Merge

After cleaning, the dataset is enriched with historical sales data from `Historical_Sales_Records` using lookup formulas.

**Columns added via XLOOKUP (highlighted gold in `Cleaned_Property_Data`):**

| Column | Source | Formula |
|--------|--------|---------|
| Sale_Price | Historical_Sales_Records[B] | `=XLOOKUP(A4, Historical_Sales_Records!$A:$A, Historical_Sales_Records!$B:$B, "Not Found")` |
| Days_On_Market | Historical_Sales_Records[D] | `=XLOOKUP(A4, ..., $D:$D, "Not Found")` |
| Price_Per_SqFt | Historical_Sales_Records[E] | `=XLOOKUP(A4, ..., $E:$E, "Not Found")` |
| Neighborhood | Historical_Sales_Records[F] | `=XLOOKUP(A4, ..., $F:$F, "Not Found")` |
| School_District | Historical_Sales_Records[G] | `=XLOOKUP(A4, ..., $G:$G, "Not Found")` |

**Power Query equivalent (Merge Queries):**
```
= Table.NestedJoin(
    CleanedData, {"Property_ID"},
    Historical_Sales_Records, {"Property_ID"},
    "HistoricalData", JoinKind.LeftOuter
  )
```

---

## 📊 Summary Findings (Cleaned Dataset)

| Metric | Value |
|--------|-------|
| Total clean records | 23 |
| Average list price | $1,508,261 |
| Median list price | $1,250,000 |
| Average sq ft | 2,156 sq ft |
| Average price per sq ft | $670 |
| Active listings | 16 |
| Sold | 3 |
| Pending | 4 |

**Property Type Breakdown:**

| Type | Count | Share |
|------|-------|-------|
| Single Family | 15 | 65% |
| Condo | 5 | 22% |
| Townhouse | 3 | 13% |

---

## 📁 File Structure

```
manresa-real-estate-data-cleaning/
│
├── Manresa_Real_Estate_Data_Cleaning.xlsx   ← Main Excel workbook (all 7 sheets)
└── README.md                                ← This file
```

---

## 🚀 How to Use

1. **Download** `Manresa_Real_Estate_Data_Cleaning.xlsx`
2. **Open in Microsoft Excel** (2019 or later / Microsoft 365 recommended)
3. **Start with** `Raw_Property_Listings` — observe the messy data
4. **Read** the `Power_Query_Guide` sheet for step-by-step cleaning instructions
5. **Apply** Power Query transformations following the guide
6. **Compare** your result with the pre-built `Cleaned_Property_Data` sheet
7. **Review** `Data_Quality_Report` for a full audit of what was fixed

---

## 🛠️ Tools & Technologies

- **Microsoft Excel** (2019 / Microsoft 365)
- **Power Query** (Get & Transform Data)
- **M Language** (Power Query formula language)
- **XLOOKUP** (Excel 2019+ / Microsoft 365)
- **VLOOKUP** (compatible alternative for older Excel versions)

---

## 📚 Key Concepts Demonstrated

- **Data deduplication** using `Table.Distinct()`
- **Conditional row filtering** using `Table.SelectRows()`
- **Handling null / placeholder values** using `Table.ReplaceValue()`
- **Text normalization** using `Text.Proper()` in Power Query
- **Date parsing & standardization** using `Date.FromText()`
- **Table merging / joining** using Power Query Merge and XLOOKUP
- **Left Outer Join** pattern for enriching master datasets with lookup tables
- **Data audit reporting** — documenting issues, actions, and M Code steps

---

## 👤 Author

**Harish**
B.Tech — Computer Science & Engineering
Malla Reddy Technical Campus (MRTC), Hyderabad, Telangana

---

## 📄 License

This project is submitted as academic coursework. Dataset is fictional and created for educational purposes only.
