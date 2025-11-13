# A Study of Crime Incidents on Seven Main Streets of Boston in 2014  
### *By Jiangyuan Liu*

![](data/plots/project3_draft.png)

---

## Overview
This project analyzes crime incidents recorded by the **Boston Police Department (BPD)** during **January–December 2014**, focusing on seven major streets in Boston.  
Using exploratory data analysis (EDA), geospatial visualization, temporal trends, and crime categorization, the project explores:

- **Spatial distribution of crimes**  
- **Time-of-day crime patterns**  
- **Day-of-week variations**  
- **Street-by-street differences**  
- **Crime type and weapon trends**  
- **Crime frequency relative to distance from downtown**

The final result includes a detailed analytical poster summarizing the findings.

---

## Dataset  
**Source:** Analyze Boston (City of Boston Open Data Portal)

**Crime Incident Reports (July 2012 – August 2015), Legacy System**  
🔗 https://data.boston.gov/dataset/crime-incident-reports-july-2012-august-2015-source-legacy-system/resource/ba5ed0e2-e901-438c-b2e0-4acfc3c452b9  

Only **2014** data are used in this study after full cleaning and refactoring.

---

## Data Processing
The raw dataset was cleaned and transformed through the following steps:

### **Data Cleaning**
- Removed unused fields (`COMPNOS`, `NatureCode`, `X`, `Y`, `REPORTINGAREA`, etc.)
- Extracted geolocation into **latitude** and **longitude**
- Converted `FROMDATE` into a proper `POSIXct` datetime field
- Standardized district names (e.g., *A1 → Downtown*)
- Removed the “Human Traffic Unit” district
- Filtered for **Year = 2014**

### **Feature Engineering**
- `hr`: hour of day  
- `AtNight`: indicator of night vs day  
- `timeDec`: day divided into four 6-hour intervals  
- `dist_from_downtown`: computed using Haversine distance  
- Crime type and weapon type grouping  
- Weekday and street-level summaries

Full analysis script:  
`project3_analysis.R`

---

## Streets Analyzed
Seven major streets selected based on crime frequency:

- **Blue Hill Ave**  
- **Commonwealth Ave**  
- **Dorchester Ave**  
- **Harrison Ave**  
- **Hyde Park Ave**  
- **Massachusetts Ave**  
- **Tremont St**

These streets represent high-traffic corridors across Boston and contain diverse crime patterns.

---

## Summary of Findings
- Crime incidents were highest during **late-night hours**, especially around **midnight**.  
- Streets **closer to downtown** experienced greater crime concentration due to higher population density and nightlife activity.  
- **Tremont Street** showed strong weekday variation, with noticeable **weekend spikes**.  
- **Commonwealth Avenue** had an unusually high number of **auto-related violations**.  
- **Blue Hill Avenue** recorded the highest number of **weapon-related incidents**, including firearm and knife cases.  
- Overall, crime patterns were shaped by **downtown proximity**, **transportation corridors**, and **nightlife-driven activity**.
