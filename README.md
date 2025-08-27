# Customer Segmentation Project

## Project Overview
This project performs customer segmentation analysis on a marketing campaign dataset to identify patterns in customer demographics, spending behavior, and engagement. The goal is to understand customer groups and provide insights for targeted marketing strategies.

## Data
- **File:** `marketing_campaign.csv`  
- **Description:** Dataset includes customer demographics, purchase behavior, campaign responses, and total spending.

## Files in this Repository
| File | Description |
|------|-------------|
| `Customer_Segmentation.R` | Full R script with complete data analysis workflow. Includes data cleaning, feature engineering, standardization, clustering, and visualizations. |
| `Customer_Segmentation.rmd` | R Markdown file with key outputs and figures for reporting purposes. Uses important results from `.R` without showing all code. |
| `Customer Segmentation Analysis Report.docx` | Word report summarizing findings with visuals and interpretation. |
| `Customer Segmentation Analysis Report.pdf` | PDF version of the Word report. |
| `Customer_Segmentation.pdf` | Optional report or print version of the R Markdown outputs. |
| `customer-segmentation-using-python.ipynb` | Python notebook with alternative implementation (optional). |
| `.png` and `.pdf` images | All generated visualizations (distribution plots, boxplots, correlation heatmaps, radar charts, etc.) |

## Analysis Steps
1. **Data Cleaning and Preprocessing**  
   - Remove irrelevant columns (e.g., `ID`)  
   - Handle missing values  
   - Compute derived variables: `Age`, `Family_Size`, `Total_Spending`, `Total_Purchases`  

2. **Exploratory Data Analysis (EDA)**  
   - Distribution plots: Age, Income (extreme outliers removed for readability), Total Spending, Family Size  
   - Boxplots: Age & Income by Education, Total Spending by Marital Status  
   - Correlation heatmap of numerical features  
   - Categorical distributions: Education, Marital Status  

3. **Data Standardization**  
   - Numeric features standardized before clustering  

4. **Customer Segmentation (Clustering)**  
   - K-Means clustering  
   - Analysis of cluster characteristics  
   - Radar charts to visualize cluster profiles  

5. **Reporting**  
   - `.Rmd` contains key figures and summary tables  
   - Word/PDF report provides interpretations and insights

## Key Findings
- Four customer clusters identified with distinct spending patterns and demographics.  
- Cluster summaries are visualized using radar charts and boxplots.  
- Insights can be used to target marketing campaigns to different customer segments.

## Notes
- `.R` contains all the full code for reproducibility.  
- `.Rmd` is a clean version focusing on outputs and figures for reporting.  
- Images in `.png` and `.pdf` formats can be referred to in the report for visualization.
