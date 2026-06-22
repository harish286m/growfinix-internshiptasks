"""
============================================================
Task 3: Customer Demographic Analysis
Tech Stack: Python, Pandas, Matplotlib
Description: Load Tour Enquiries CSV, perform EDA to find
             popular destinations and group by age & income.
============================================================
HOW TO RUN:
    pip install pandas matplotlib faker numpy
    python task3_complete.py

OUTPUT:
    - tour_enquiries.csv  (generated dataset)
    - charts/             (10 chart PNG files)
============================================================
"""

import pandas as pd
import numpy as np
import random
import os
import warnings
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from faker import Faker

warnings.filterwarnings('ignore')
fake = Faker('en_IN')
np.random.seed(42)
random.seed(42)

# ─────────────────────────────────────────────────────────
# SECTION 1: GENERATE DATASET
# ─────────────────────────────────────────────────────────
print("=" * 60)
print("STEP 1: Generating Dataset...")
print("=" * 60)

n = 2000

destinations = [
    'Goa', 'Kerala', 'Rajasthan', 'Himachal Pradesh', 'Uttarakhand',
    'Kashmir', 'Andaman & Nicobar', 'Sikkim', 'Leh Ladakh', 'Tamil Nadu',
    'Karnataka', 'Maharashtra', 'Gujarat', 'Meghalaya', 'Odisha'
]
dest_weights = [0.14,0.13,0.12,0.10,0.09,0.08,0.07,0.06,0.05,0.04,
                0.04,0.03,0.03,0.01,0.01]

travel_types   = ['Adventure','Leisure','Honeymoon','Family','Solo','Group Tour','Pilgrimage']
travel_weights = [0.18,0.22,0.15,0.20,0.10,0.10,0.05]

months        = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']
month_weights = [0.07,0.06,0.09,0.08,0.10,0.06,0.07,0.09,0.10,0.11,0.09,0.08]

sources        = ['Website','Social Media','Agent Referral','Walk-in','Email Campaign','Word of Mouth']
source_weights = [0.30,0.25,0.18,0.10,0.10,0.07]

ages    = np.random.normal(loc=35, scale=10, size=n).clip(18, 70).astype(int)
incomes = [max(150000, int(np.random.normal(300000 + (a-18)*15000, 150000))) for a in ages]
budgets = [max(5000, int(inc * np.random.uniform(0.02, 0.12))) for inc in incomes]
durations = np.random.choice([3,4,5,6,7,8,10,12,14], n,
                              p=[0.10,0.15,0.20,0.18,0.15,0.10,0.06,0.04,0.02])

data = {
    'Enquiry_ID'    : [f'ENQ{str(i).zfill(5)}' for i in range(1, n+1)],
    'Customer_Name' : [fake.name() for _ in range(n)],
    'Age'           : ages,
    'Gender'        : random.choices(['Male','Female','Other'], weights=[0.52,0.45,0.03], k=n),
    'City'          : random.choices(
                        ['Mumbai','Delhi','Bangalore','Hyderabad','Chennai',
                         'Kolkata','Pune','Ahmedabad','Jaipur','Lucknow'],
                        weights=[0.18,0.17,0.14,0.12,0.10,0.09,0.08,0.06,0.04,0.02], k=n),
    'Annual_Income' : incomes,
    'Destination'   : random.choices(destinations, weights=dest_weights, k=n),
    'Travel_Type'   : random.choices(travel_types, weights=travel_weights, k=n),
    'Travel_Month'  : random.choices(months, weights=month_weights, k=n),
    'Duration_Days' : durations,
    'Budget_INR'    : budgets,
    'Enquiry_Source': random.choices(sources, weights=source_weights, k=n),
    'Converted'     : random.choices(['Yes','No'], weights=[0.38,0.62], k=n),
    'Group_Size'    : np.random.choice(range(1,9), n, p=[0.25,0.20,0.15,0.15,0.10,0.08,0.04,0.03]),
}

df = pd.DataFrame(data)
df.to_csv('tour_enquiries.csv', index=False)
print(f"✅ Dataset created: {df.shape[0]:,} rows × {df.shape[1]} columns")
print(f"   Saved → tour_enquiries.csv\n")

# ─────────────────────────────────────────────────────────
# SECTION 2: LOAD & INSPECT
# ─────────────────────────────────────────────────────────
print("=" * 60)
print("STEP 2: Loading & Inspecting Data")
print("=" * 60)

df = pd.read_csv('tour_enquiries.csv')

# Derived columns
df['Age_Group'] = pd.cut(df['Age'],
    bins=[18,25,35,45,55,70], labels=['18-25','26-35','36-45','46-55','56-70'], right=True)
df['Income_Bracket'] = pd.cut(df['Annual_Income'],
    bins=[0,300000,600000,900000,1200000,df['Annual_Income'].max()+1],
    labels=['<3L','3L-6L','6L-9L','9L-12L','12L+'])

print(f"\nShape       : {df.shape}")
print(f"Null Values : \n{df.isnull().sum()[df.isnull().sum()>0]}")
print(f"\nBasic Stats :\n{df[['Age','Annual_Income','Budget_INR','Duration_Days']].describe().round(0)}")

# ─────────────────────────────────────────────────────────
# SECTION 3: CHARTS
# ─────────────────────────────────────────────────────────
print("\n" + "=" * 60)
print("STEP 3: Generating Charts")
print("=" * 60)

OUTPUT = 'charts/'
os.makedirs(OUTPUT, exist_ok=True)

# Global style
PURPLE  = '#6C3FC5'; GOLD   = '#F5A623'; TEAL  = '#1ABC9C'
CORAL   = '#E74C3C'; NAVY   = '#2C3E6B'; SKYBLUE = '#5DADE2'
ORANGE  = '#E67E22'; GREEN  = '#27AE60'
PALETTE = [PURPLE,GOLD,TEAL,CORAL,NAVY,SKYBLUE,ORANGE,GREEN,
           '#8E44AD','#16A085','#D35400','#2980B9','#C0392B','#1ABC9C','#F39C12']

plt.rcParams.update({
    'font.family':'DejaVu Sans','axes.spines.top':False,
    'axes.spines.right':False,'axes.grid':True,
    'grid.alpha':0.25,'grid.linestyle':'--',
    'figure.dpi':150,'savefig.dpi':150,'savefig.bbox':'tight',
})

# ── Chart 1: Top Destinations ────────────────────────────
dest_counts = df['Destination'].value_counts().sort_values()
fig, ax = plt.subplots(figsize=(10,7))
bars = ax.barh(dest_counts.index, dest_counts.values,
               color=PALETTE[:len(dest_counts)], edgecolor='white', linewidth=0.6)
for bar, val in zip(bars, dest_counts.values):
    ax.text(val+5, bar.get_y()+bar.get_height()/2,
            f'{val:,}', va='center', fontsize=9, fontweight='bold', color=NAVY)
ax.set_xlabel('Number of Enquiries', fontsize=11)
ax.set_title('🌍  Most Popular Travel Destinations', fontsize=14, fontweight='bold', pad=15)
ax.set_xlim(0, dest_counts.max()*1.15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart1_top_destinations.png'); plt.close()
print("✅ Chart 1 — Top Destinations")

# ── Chart 2: Enquiries by Age Group ─────────────────────
age_counts = df['Age_Group'].value_counts().sort_index()
fig, ax = plt.subplots(figsize=(9,5))
bars = ax.bar(age_counts.index.astype(str), age_counts.values,
              color=[PURPLE,GOLD,TEAL,CORAL,NAVY], edgecolor='white', width=0.6)
for bar, val in zip(bars, age_counts.values):
    ax.text(bar.get_x()+bar.get_width()/2, bar.get_height()+8,
            f'{val:,}', ha='center', fontsize=10, fontweight='bold', color=NAVY)
ax.set_xlabel('Age Group', fontsize=11); ax.set_ylabel('Number of Enquiries', fontsize=11)
ax.set_title('👥  Enquiries by Customer Age Group', fontsize=14, fontweight='bold', pad=15)
ax.set_ylim(0, age_counts.max()*1.15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart2_age_group.png'); plt.close()
print("✅ Chart 2 — Age Group Bar Chart")

# ── Chart 3: Age Histogram ───────────────────────────────
fig, ax = plt.subplots(figsize=(9,5))
n_hist, bins_out, patches = ax.hist(df['Age'], bins=25, color=TEAL, edgecolor='white', alpha=0.85)
cmap = {(18,25):PURPLE,(25,35):GOLD,(35,45):TEAL,(45,55):CORAL,(55,70):NAVY}
for patch, left in zip(patches, bins_out[:-1]):
    for (lo,hi),c in cmap.items():
        if lo <= left < hi: patch.set_facecolor(c)
mean_age = df['Age'].mean()
ax.axvline(mean_age, color=CORAL, linestyle='--', linewidth=2, label=f'Mean Age: {mean_age:.1f}')
ax.legend(fontsize=10)
ax.set_xlabel('Age (years)', fontsize=11); ax.set_ylabel('Frequency', fontsize=11)
ax.set_title('📊  Age Distribution of Tour Enquiry Customers', fontsize=14, fontweight='bold', pad=15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart3_age_histogram.png'); plt.close()
print("✅ Chart 3 — Age Histogram")

# ── Chart 4: Enquiries by Income Bracket ────────────────
inc_counts = df['Income_Bracket'].value_counts().sort_index()
fig, ax = plt.subplots(figsize=(9,5))
bars = ax.bar(inc_counts.index.astype(str), inc_counts.values,
              color=[SKYBLUE,TEAL,GOLD,ORANGE,CORAL], edgecolor='white', width=0.6)
for bar, val in zip(bars, inc_counts.values):
    ax.text(bar.get_x()+bar.get_width()/2, bar.get_height()+6,
            f'{val:,}', ha='center', fontsize=10, fontweight='bold', color=NAVY)
ax.set_xlabel('Annual Income Bracket', fontsize=11); ax.set_ylabel('Number of Enquiries', fontsize=11)
ax.set_title('💰  Enquiries by Customer Income Bracket', fontsize=14, fontweight='bold', pad=15)
ax.set_ylim(0, inc_counts.max()*1.15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart4_income_bracket.png'); plt.close()
print("✅ Chart 4 — Income Bracket")

# ── Chart 5: Income Histogram ────────────────────────────
fig, ax = plt.subplots(figsize=(9,5))
ax.hist(df['Annual_Income']/100000, bins=30, color=GOLD, edgecolor='white', alpha=0.85)
median_inc = df['Annual_Income'].median()/100000
ax.axvline(median_inc, color=PURPLE, linestyle='--', linewidth=2,
           label=f'Median: ₹{median_inc:.1f}L')
ax.legend(fontsize=10)
ax.set_xlabel('Annual Income (₹ Lakhs)', fontsize=11); ax.set_ylabel('Frequency', fontsize=11)
ax.set_title('📈  Distribution of Customer Annual Income', fontsize=14, fontweight='bold', pad=15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart5_income_histogram.png'); plt.close()
print("✅ Chart 5 — Income Histogram")

# ── Chart 6: Top 5 Destinations × Age Group ─────────────
top5 = df['Destination'].value_counts().head(5).index.tolist()
pivot = df[df['Destination'].isin(top5)].groupby(
    ['Destination','Age_Group'], observed=True).size().unstack(fill_value=0)
fig, ax = plt.subplots(figsize=(11,6))
pivot.plot(kind='bar', ax=ax, color=[PURPLE,GOLD,TEAL,CORAL,NAVY],
           edgecolor='white', linewidth=0.5, width=0.75)
ax.set_xlabel('Destination', fontsize=11); ax.set_ylabel('Number of Enquiries', fontsize=11)
ax.set_title('🗺️  Top 5 Destinations — Breakdown by Age Group', fontsize=14, fontweight='bold', pad=15)
ax.legend(title='Age Group', bbox_to_anchor=(1.01,1), loc='upper left', fontsize=9)
ax.set_xticklabels(ax.get_xticklabels(), rotation=20, ha='right')
plt.tight_layout(); plt.savefig(OUTPUT+'chart6_dest_by_age.png'); plt.close()
print("✅ Chart 6 — Destinations by Age Group")

# ── Chart 7: Avg Budget by Income Bracket ───────────────
avg_budget = df.groupby('Income_Bracket', observed=True)['Budget_INR'].mean()/1000
fig, ax = plt.subplots(figsize=(9,5))
bars = ax.bar(avg_budget.index.astype(str), avg_budget.values,
              color=[SKYBLUE,TEAL,GOLD,ORANGE,CORAL], edgecolor='white', width=0.6)
for bar, val in zip(bars, avg_budget.values):
    ax.text(bar.get_x()+bar.get_width()/2, bar.get_height()+0.5,
            f'₹{val:.0f}K', ha='center', fontsize=10, fontweight='bold', color=NAVY)
ax.set_xlabel('Income Bracket', fontsize=11)
ax.set_ylabel('Avg Travel Budget (₹ Thousands)', fontsize=11)
ax.set_title('💸  Average Travel Budget by Income Bracket', fontsize=14, fontweight='bold', pad=15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart7_budget_by_income.png'); plt.close()
print("✅ Chart 7 — Budget by Income")

# ── Chart 8: Travel Type Distribution ───────────────────
travel_counts = df['Travel_Type'].value_counts()
fig, ax = plt.subplots(figsize=(9,5))
bars = ax.bar(travel_counts.index, travel_counts.values,
              color=PALETTE[:len(travel_counts)], edgecolor='white', width=0.6)
for bar, val in zip(bars, travel_counts.values):
    ax.text(bar.get_x()+bar.get_width()/2, bar.get_height()+5,
            f'{val}', ha='center', fontsize=9, fontweight='bold', color=NAVY)
ax.set_xlabel('Travel Type', fontsize=11); ax.set_ylabel('Number of Enquiries', fontsize=11)
ax.set_title('✈️  Enquiries by Travel Type', fontsize=14, fontweight='bold', pad=15)
ax.set_xticklabels(travel_counts.index, rotation=15, ha='right')
plt.tight_layout(); plt.savefig(OUTPUT+'chart8_travel_type.png'); plt.close()
print("✅ Chart 8 — Travel Type")

# ── Chart 9: Monthly Enquiry Trend ──────────────────────
month_order = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']
monthly = df['Travel_Month'].value_counts().reindex(month_order)
fig, ax = plt.subplots(figsize=(11,5))
ax.fill_between(range(12), monthly.values, alpha=0.25, color=TEAL)
ax.plot(range(12), monthly.values, color=TEAL, linewidth=2.5, marker='o',
        markersize=7, markerfacecolor=GOLD, markeredgecolor=NAVY, markeredgewidth=1.5)
for i, (m,v) in enumerate(zip(month_order, monthly.values)):
    ax.text(i, v+4, str(v), ha='center', fontsize=8.5, color=NAVY, fontweight='bold')
ax.set_xticks(range(12)); ax.set_xticklabels(month_order, fontsize=10)
ax.set_ylabel('Number of Enquiries', fontsize=11)
ax.set_title('📅  Monthly Enquiry Volume — Seasonal Travel Trends', fontsize=14, fontweight='bold', pad=15)
plt.tight_layout(); plt.savefig(OUTPUT+'chart9_monthly_trend.png'); plt.close()
print("✅ Chart 9 — Monthly Trend")

# ── Chart 10: Conversion Rate by Age Group ──────────────
conv = df.groupby('Age_Group', observed=True)['Converted'].apply(
    lambda x: (x=='Yes').sum()/len(x)*100).reset_index()
conv.columns = ['Age_Group','Conversion_Rate']
fig, ax = plt.subplots(figsize=(9,5))
bars = ax.bar(conv['Age_Group'].astype(str), conv['Conversion_Rate'],
              color=[PURPLE,GOLD,TEAL,CORAL,NAVY], edgecolor='white', width=0.55)
for bar, val in zip(bars, conv['Conversion_Rate']):
    ax.text(bar.get_x()+bar.get_width()/2, bar.get_height()+0.5,
            f'{val:.1f}%', ha='center', fontsize=10, fontweight='bold', color=NAVY)
overall = (df['Converted']=='Yes').mean()*100
ax.axhline(overall, color=CORAL, linestyle='--', linewidth=1.8, label=f'Overall: {overall:.1f}%')
ax.legend(fontsize=10)
ax.set_xlabel('Age Group', fontsize=11); ax.set_ylabel('Conversion Rate (%)', fontsize=11)
ax.set_title('🎯  Enquiry-to-Booking Conversion Rate by Age Group', fontsize=14, fontweight='bold', pad=15)
ax.set_ylim(0, conv['Conversion_Rate'].max()*1.2)
plt.tight_layout(); plt.savefig(OUTPUT+'chart10_conversion_age.png'); plt.close()
print("✅ Chart 10 — Conversion by Age Group")

# ─────────────────────────────────────────────────────────
# SECTION 4: EDA SUMMARY
# ─────────────────────────────────────────────────────────
print("\n" + "=" * 60)
print("STEP 4: EDA Summary — Key Findings")
print("=" * 60)
print(f"\n📍 Top Destination     : {df['Destination'].value_counts().index[0]} ({df['Destination'].value_counts().values[0]} enquiries)")
print(f"👥 Most Active Age     : {df['Age_Group'].value_counts().index[0]}")
print(f"💰 Most Common Income  : {df['Income_Bracket'].value_counts().index[0]}")
print(f"✈️  Top Travel Type    : {df['Travel_Type'].value_counts().index[0]}")
print(f"📅 Peak Enquiry Month  : {df['Travel_Month'].value_counts().index[0]}")
print(f"🎯 Overall Conversion  : {(df['Converted']=='Yes').mean()*100:.1f}%")
print(f"💸 Avg Travel Budget   : ₹{df['Budget_INR'].mean():,.0f}")
print(f"👤 Avg Customer Age    : {df['Age'].mean():.1f} years")
print(f"📊 Avg Annual Income   : ₹{df['Annual_Income'].mean():,.0f}")
print(f"\n✅ All 10 charts saved to → {OUTPUT}")
print("✅ Dataset saved       → tour_enquiries.csv")
