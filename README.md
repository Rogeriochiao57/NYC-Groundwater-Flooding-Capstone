# NYC Groundwater-Driven Street Flooding Analysis

**Author:** Rogerio Chiao  
**Tools:** Python (Pandas, Rasterio, Pyproj, Scikit-learn), PostgreSQL, Tableau  

## 📖 Project Overview
This project investigates a hidden driver of urban street flooding in New York City: **shallow groundwater**. While traditional stormwater models assume rain is the sole trigger for flooding, FloodNet sensors have recorded chronic flooding on days with zero rainfall. 

By integrating spatial, weather, and event data, this project proves that shallow groundwater is a primary, rain-independent indicator of urban flooding and provides actionable recommendations for the NYC Department of Environmental Protection (DEP).

## 🎯 The Business Question
Does shallower depth-to-water-table predict a higher dry-day flood ratio across active FloodNet sensors?

## 🗂️ Data Sources
1. **FloodNet Events (NYC Open Data):** 1,000 street flood events.
2. **NOAA Precipitation:** 57,651 rows of raw data filtered to 2,471 daily rainfall records.
3. **USGS Groundwater Raster:** A 417 MB GeoTIFF mapping depth-to-water-table across the Long Island aquifer system.

## ⚙️ Methodology & Data Pipeline
1. **Data Cleaning (Python):** Standardized timestamps, converted units (tenths-of-mm to mm), and filtered irrelevant data. 
2. **Geospatial Extraction (Python):** Transformed 491 sensor coordinates from Lat/Lon (EPSG:4326) to UTM Zone 18N (EPSG:26918) using `pyproj`. Extracted pixel values using `rasterio`.
3. **Relational Database (PostgreSQL):** Bulk-loaded CSVs using `COPY`. Joined the datasets using `INNER JOIN` (sensors) and `LEFT JOIN` (rainfall). Performed a strict `NULL` sensitivity check to ensure missing data didn't skew results.
4. **Aggregation & Filtering:** Reduced the dataset from 491 sensors to 25 statistically stable sensors using a `HAVING COUNT(*) >= 5` filter to prevent attenuation bias.
5. **Predictive Modeling (Python):** Trained a Random Forest Classifier (Scikit-learn) on 917 events to predict dry-day flooding.
6. **Visualization (Tableau):** Built a dashboard showing the spatial distribution, the 5.69× effect size, and the statistical proof.

## 📊 Key Findings
*   **The 5.69× Difference:** Sensors in shallow zones (< 10 ft) had a dry ratio of **49.52%** (359 dry floods out of 725). Medium sensors (10–20 ft) had a dry ratio of **8.70%** (2 out of 23). 
*   **The Coastal Mechanism:** There is a strong positive correlation (r = 0.4466) between distance to the coast and groundwater depth. The ocean is hydrostatically pushing the groundwater table up.
*   **Machine Learning:** The Random Forest model achieved an **ROC-AUC score of 0.7452**. Feature Importance revealed that Longitude, Flood Duration, and Water Table Depth were the strongest predictors.

## 💡 Recommendations
1.  **Use Depth as a Screening Layer:** Overlay the USGS depth raster on DEP's 86 stormwater priority locations.
2.  **Shift Engineering Interventions:** In shallow coastal zones, surface green infrastructure (rain gardens) captures rainfall, but the water comes from below. DEP should prioritize subsurface drainage and dewatering systems.

## 📁 Repository Contents
*   `/data`: Raw and cleaned CSV files.
*   `/scripts`: Python scripts for data cleaning, raster extraction, and ML modeling.
*   `/sql`: PostgreSQL pipeline scripts.
*   `/visuals`: Tableau dashboard screenshots and scatter plots.
*   `RChiao_F26_CapstonePaper.pdf`: The final written report.
  
## 📂 Project Deliverables
* [View the Tableau Dashboard](Tableau_Dashboard.png)
* [Read the Written Report](RChiao_F26_CapstonePaper.docx)
* [View the Executive Presentation](RChiao_F26_ExecSlides.pptx)
* [Review the Python Code](Capstone_redo.ipynb)
* [Review the SQL Pipeline](sql_pipeline.sql)
