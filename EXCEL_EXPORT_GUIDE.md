# 📊 Excel Export & Data Analysis Guide

**Export your leaf measurements to Excel with automatic statistics!**

---

## 🎯 What You Get

### Excel File with 3 Sheets:

```
📄 my_study.xlsx
├── 📊 Sheet 1: Raw Data
│   ├── All measurements
│   ├── Sortable columns
│   └── Filterable data
│
├── 📈 Sheet 2: Summary Statistics
│   ├── Average, Max, Min, Std Dev
│   ├── Size distribution breakdown
│   ├── By-species comparison
│   └── Auto-calculated (no manual work!)
│
└── 📉 Sheet 3: Analysis & Charts
    ├── Chart creation guide
    ├── Formula reference
    └── Analysis recommendations
```

---

## 🚀 Quick Start

### Option 1: Python Command Line

```bash
cd python_prototype

# Install Excel export dependencies
pip install openpyxl pandas

# Run example
python example_excel_export.py
# Choose option 1 for a quick demo
```

### Option 2: From Your Code

```python
from excel_export import export_to_excel_simple

# Your measurement data
measurements = [
    {
        'leaf_area_cm2': 145.5,
        'timestamp': '2025-01-15 10:30:00',
        'species': 'Tomato',
        'plant_id': 'T-001',
        'notes': 'Healthy leaf',
        'confidence_score': 0.92
    },
    # ... more measurements
]

# Export to Excel
export_to_excel_simple(
    measurements=measurements,
    output_file='tomato_study.xlsx',
    project_name='Tomato Leaf Area Study 2025'
)

print("✓ Excel file created with automatic statistics!")
```

---

## 📊 Statistics Automatically Calculated

### Overall Statistics
- ✅ **Total Measurements** - Count of all leaves measured
- ✅ **Average Leaf Area** - Mean area in cm²
- ✅ **Median Leaf Area** - Middle value
- ✅ **Maximum Leaf Area** - Largest leaf
- ✅ **Minimum Leaf Area** - Smallest leaf
- ✅ **Range** - Max - Min
- ✅ **Standard Deviation** - Variability measure
- ✅ **Variance** - Spread of data
- ✅ **Coefficient of Variation** - Relative variability (%)

### Size Distribution
Automatic categorization:
- **Very Small**: 0-50 cm²
- **Small**: 50-200 cm²
- **Medium**: 200-623 cm² (< A4)
- **Large**: 623-1500 cm² (1-2× A4)
- **Very Large**: 1500-3000 cm² (2-5× A4)
- **Extremely Large**: > 3000 cm² (> 5× A4)

### By-Species Analysis
- Count per species
- Average area per species
- Min/Max per species

---

## 📸 Workflow Examples

### Example 1: Field Research

```
Day 1: Collect measurements
┌────────────────────────────────┐
│ 1. Take leaf photos in field  │
│ 2. Measure with Python app    │
│ 3. Note species and plant ID  │
└────────────────────────────────┘
           ↓
Day 2: Export to Excel
┌────────────────────────────────┐
│ python example_excel_export.py │
│ → Creates study_2025.xlsx      │
└────────────────────────────────┘
           ↓
Day 3: Analysis in Excel
┌────────────────────────────────┐
│ Open in Excel/LibreOffice      │
│ Statistics already calculated! │
│ Create charts and graphs       │
│ Share with research team       │
└────────────────────────────────┘
```

### Example 2: Batch Processing

```bash
# Process all images in a folder
cd python_prototype

# Create a simple batch script
cat > batch_export.py << 'EOF'
from leaf_area_calculator import LeafAreaCalculator
from excel_export import export_to_excel_simple
import glob

calc = LeafAreaCalculator()
measurements = []

for img in glob.glob('images/*.jpg'):
    result = calc.calculate_leaf_area(img, reference_type='a4_paper')
    if result:
        measurements.append({
            'leaf_area_cm2': result.leaf_area_cm2,
            'timestamp': result.timestamp,
            'species': 'Banana',  # Or extract from filename
            'plant_id': img.split('/')[-1].replace('.jpg', ''),
            'notes': f'Processed from {img}',
            'confidence_score': result.confidence_score
        })

export_to_excel_simple(measurements, 'batch_results.xlsx')
print(f"✓ Processed {len(measurements)} images → batch_results.xlsx")
EOF

python batch_export.py
```

---

## 📈 Excel Features

### Sheet 1: Raw Data

```
┌────┬─────────────────────┬──────────┬─────────┬──────────┬─────────┬──────────┐
│ ID │ Date/Time           │ Area(cm²)│ Species │ Plant ID │ Conf(%) │ Notes    │
├────┼─────────────────────┼──────────┼─────────┼──────────┼─────────┼──────────┤
│  1 │ 2025-01-15 10:30:00 │   145.50 │ Tomato  │ T-001    │    92.0 │ Healthy  │
│  2 │ 2025-01-15 10:35:00 │   132.80 │ Tomato  │ T-002    │    89.0 │ Smaller  │
│  3 │ 2025-01-15 10:40:00 │  2150.50 │ Banana  │ B-001    │    87.0 │ Large    │
└────┴─────────────────────┴──────────┴─────────┴──────────┴─────────┴──────────┘
```

Features:
- ✅ **Sortable** - Click column headers
- ✅ **Filterable** - Use Excel filters
- ✅ **Frozen header** - Header stays visible when scrolling

### Sheet 2: Summary Statistics

```
PROJECT: Leaf Area Study 2025
Generated: 2025-01-15 14:30:00

OVERALL STATISTICS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total Measurements        50
                          
Average Leaf Area      809.45 cm²
Median Leaf Area       456.30 cm²
Maximum Leaf Area     2980.50 cm²
Minimum Leaf Area       35.20 cm²
Range                 2945.30 cm²

Standard Deviation     645.23 cm²
Variance            416,321.5 cm²
Coefficient of Var.     79.7 %

SIZE DISTRIBUTION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Category          Range        Count  %
─────────────────────────────────────
Very Small        0-50           5   10%
Small            50-200         12   24%
Medium          200-623         15   30%
Large (< A4)    623-1500        10   20%
Very Large     1500-3000         6   12%
Extremely Large  > 3000          2    4%

BY SPECIES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Species    Count  Avg(cm²)  Min   Max
─────────────────────────────────────
Tomato       20    156.4   100   250
Banana       15   2100.8  1500  2800
Sunflower    10    650.2   400   900
Maple         5     98.5    50   150
```

### Sheet 3: Analysis & Charts

Includes:
- Chart creation instructions
- Excel formula reference
- Recommended analyses
- Tips for visualization

---

## 🔧 Advanced Usage

### Custom Statistics

Add your own formulas in Excel:

```excel
# Growth rate (if you have time-series data)
=((B10-B2)/B2)*100

# Above/Below average count
=COUNTIF(C:C,">"&AVERAGE(C:C))

# 95th percentile
=PERCENTILE(C:C,0.95)

# Quartiles
=QUARTILE(C:C,1)  # Q1
=QUARTILE(C:C,3)  # Q3
```

### Pivot Tables

Create powerful summaries:

1. Select Raw Data sheet
2. Insert → PivotTable
3. Drag fields:
   - Rows: Species
   - Values: Average of Area
   - Columns: Date (grouped by month)

### Charts & Graphs

Recommended visualizations:

#### Histogram
```
1. Select Area column
2. Insert → Histogram
3. Adjust bin width (e.g., 100 cm²)
```

#### Box Plot by Species
```
1. Select Species and Area columns
2. Insert → Box & Whisker
3. Shows distribution per species
```

#### Time Series
```
1. Select Date and Area columns
2. Insert → Line Chart
3. Shows growth over time
```

---

## 📱 Flutter App Export

The Flutter app already exports to CSV format. To convert CSV to Excel with statistics:

### Method 1: Use Python Script

```bash
# Export from Flutter app → saves as measurements.csv
# Then convert:
cd python_prototype
python example_excel_export.py
# Choose option 4: Convert CSV to Excel
```

### Method 2: Open CSV in Excel

1. Flutter app → Export to CSV
2. Open Excel
3. File → Open → Select CSV
4. Data → Remove Duplicates (if needed)
5. Insert → PivotTable for analysis

---

## 🎓 Research Use Cases

### Use Case 1: Crop Monitoring

```python
# Daily measurements over growing season
measurements = []

for day in range(1, 31):  # 30 days
    # ... measure leaves ...
    measurements.append({
        'leaf_area_cm2': area,
        'timestamp': f'2025-01-{day:02d} 10:00:00',
        'species': 'Tomato',
        'plant_id': f'T-{plot}-{plant}',
        'notes': f'Day {day} of growth'
    })

export_to_excel_simple(measurements, 'tomato_growth_2025.xlsx')
```

**Analysis in Excel:**
- Create line chart: Day vs. Average Area
- Calculate daily growth rate
- Compare different plots

### Use Case 2: Species Comparison

```python
# Multiple species study
species = ['Tomato', 'Pepper', 'Eggplant', 'Basil']

for sp in species:
    for plant in range(1, 11):  # 10 plants each
        # ... measure ...
        measurements.append({
            'species': sp,
            'plant_id': f'{sp[0]}-{plant:02d}',
            # ...
        })

export_to_excel_simple(measurements, 'species_comparison.xlsx')
```

**Analysis in Excel:**
- ANOVA between species
- Box plots comparing distributions
- Check by-species statistics table

### Use Case 3: Environmental Study

```python
# Different treatments/conditions
treatments = ['Control', 'High Water', 'Low Light', 'Fertilized']

for treatment in treatments:
    # ... measure leaves ...
    measurements.append({
        'notes': f'Treatment: {treatment}',
        # ...
    })

export_to_excel_simple(measurements, 'treatment_effects.xlsx')
```

**Analysis in Excel:**
- Group by treatment (use Notes column)
- Calculate averages per treatment
- T-test or ANOVA for significance

---

## 🔍 Data Quality Checks

### In Excel - Check Your Data

```excel
# Find outliers (> 3 standard deviations)
=IF(ABS(C2-AVERAGE($C$2:$C$100))>3*STDEV($C$2:$C$100),"OUTLIER","OK")

# Check for duplicates
=COUNTIF($C$2:$C$100,C2)>1

# Validate confidence scores
=IF(F2<0.8,"Low Confidence","Good")
```

### Filter Low-Confidence Measurements

1. Select Raw Data sheet
2. Data → Filter
3. Click Confidence column dropdown
4. Filter for > 80%

---

## 💡 Tips & Best Practices

### Data Organization
- ✅ Use consistent species names
- ✅ Include plant IDs for tracking
- ✅ Add detailed notes
- ✅ Record environmental conditions
- ✅ Note any anomalies immediately

### File Management
```
project_folder/
├── images/
│   ├── tomato_001.jpg
│   ├── tomato_002.jpg
│   └── ...
├── measurements_raw.xlsx       # Exported data
├── measurements_analyzed.xlsx  # With your charts
└── final_report.xlsx           # Cleaned & formatted
```

### Backup Strategy
- ✅ Export to Excel after each measurement session
- ✅ Keep dated versions (`study_2025-01-15.xlsx`)
- ✅ Backup to cloud (OneDrive, Google Drive)
- ✅ Version control for important studies

---

## 🆘 Troubleshooting

### Error: "Module 'openpyxl' not found"

```bash
pip install openpyxl pandas
```

### Excel File Won't Open

Check file size - very large datasets (>10,000 rows) may need:
```python
# Split into multiple files
export_to_excel_simple(measurements[:5000], 'part1.xlsx')
export_to_excel_simple(measurements[5000:], 'part2.xlsx')
```

### Charts Not Showing

Excel/LibreOffice may require manual chart creation:
1. Select data
2. Insert → Recommended Charts
3. Choose appropriate type

### Formulas Show as Text

Ensure Excel is in "Show Formulas" mode (toggle off):
- Press `Ctrl+`` (backtick)

---

## 📚 Resources

### Excel Formula Reference
- `=AVERAGE(range)` - Mean
- `=MEDIAN(range)` - Middle value
- `=STDEV(range)` - Standard deviation
- `=MAX(range)` - Maximum
- `=MIN(range)` - Minimum
- `=COUNT(range)` - Count numbers
- `=PERCENTILE(range, k)` - k-th percentile
- `=CORREL(range1, range2)` - Correlation

### Statistical Analysis
- t-Test: `=TTEST(array1, array2, tails, type)`
- ANOVA: Use Data Analysis ToolPak
- Regression: Data → Data Analysis → Regression

---

## ✨ Summary

✅ **Automatic Statistics** - No manual calculations needed  
✅ **Professional Format** - Ready for research reports  
✅ **Multiple Sheets** - Raw data, statistics, analysis  
✅ **Excel Compatible** - Works with Excel, LibreOffice, Google Sheets  
✅ **Easy to Use** - One function call exports everything  
✅ **Flexible** - Add your own analyses and charts  

---

**🎉 Your leaf measurement data is now research-grade!**

**Start using:**
```bash
cd python_prototype
pip install openpyxl pandas
python example_excel_export.py
```

