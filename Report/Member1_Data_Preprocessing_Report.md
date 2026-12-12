# Member 1 – Data Understanding and Preprocessing

## 1. Introduction

The Telecom Customer Churn Prediction project focuses on identifying customers who are likely to discontinue their telecommunications services. Data preprocessing is an important stage of this project because the quality of the dataset directly affects the reliability of subsequent analysis and machine learning models.

My responsibility was to inspect, understand, clean and validate the original dataset before handing it over for feature engineering and model development.

## 2. Dataset Description

The IBM Telco Customer Churn dataset was selected for this project.

| Attribute | Description |
|---|---|
| Dataset | IBM Telco Customer Churn |
| Number of records | 7,043 |
| Number of variables | 21 |
| Target variable | Churn |
| Programming language | R |
| Development environment | RStudio |

The dataset contains customer demographic information, subscribed services, account information, billing details and customer churn status.

## 3. Initial Data Understanding

The original dataset was imported into RStudio using the `read.csv()` function.

Several R functions were used to understand the dataset:

- `head()` – Inspect the first few records.
- `dim()` – Identify the dataset dimensions.
- `names()` – Identify variable names.
- `str()` – Examine the data structure and variable types.
- `summary()` – Obtain descriptive statistics.
- `unique()` – Inspect categorical values.
- `table()` – Examine the distribution of categorical variables.

This initial inspection helped identify potential data quality issues and understand the characteristics of the dataset.

## 4. Missing Value Identification and Handling

The dataset was examined for missing values using `is.na()` and `colSums()`.

A total of 11 missing values were identified in the `TotalCharges` variable. Further investigation confirmed that all customers with missing total charges had a tenure of zero months.

These missing values were replaced with zero because customers with zero recorded months of tenure could reasonably have no accumulated charges.

This approach allowed all customer records to be retained instead of removing the affected observations.

After preprocessing, no missing values remained in the cleaned dataset.

## 5. Duplicate Detection

Duplicate records and duplicate customer identifiers were checked using the `duplicated()` function.

The final validation confirmed:

- Duplicate records: 0
- Duplicate customer IDs: 0

Therefore, no duplicate removal was necessary.

## 6. Data Type Conversion

Appropriate data types were assigned to numerical and categorical variables during preprocessing.

### Numerical Variables

| Variable | Data Type |
|---|---|
| tenure | Integer |
| MonthlyCharges | Numeric |
| TotalCharges | Numeric |

### Categorical Variables

The following variables were converted into factors in R:

- gender
- SeniorCitizen
- Partner
- Dependents
- PhoneService
- MultipleLines
- InternetService
- OnlineSecurity
- OnlineBackup
- DeviceProtection
- TechSupport
- StreamingTV
- StreamingMovies
- Contract
- PaperlessBilling
- PaymentMethod
- Churn

These conversions supported appropriate statistical analysis and subsequent machine learning activities.

As CSV files do not preserve R factor metadata, categorical data types need to be established again when importing the cleaned dataset for further processing.

## 7. Outlier Detection

Boxplots and the `boxplot.stats()` function were used to investigate potential outliers in the main numerical variables.

| Variable | Detected Outliers |
|---|---:|
| tenure | 0 |
| MonthlyCharges | 0 |
| TotalCharges | 0 |

No outliers were detected using the applied boxplot method. Therefore, all numerical observations were retained.

## 8. Customer Churn Distribution

The distribution of the target variable was examined to understand the balance between churned and non-churned customers.

| Churn Status | Number of Customers | Percentage |
|---|---:|---:|
| No | 5,174 | 73.46% |
| Yes | 1,869 | 26.54% |
| Total | 7,043 | 100% |

The results indicate that the dataset contains more non-churned customers than churned customers.

This class imbalance highlights the importance of considering evaluation metrics such as precision, recall, F1-score and ROC-AUC alongside accuracy during model evaluation.

## 9. Final Data Quality Validation

The cleaned dataset was validated to ensure that the preprocessing activities were completed successfully.

| Validation Check | Before Preprocessing | After Preprocessing |
|---|---:|---:|
| Customer records | 7,043 | 7,043 |
| Number of variables | 21 | 21 |
| Total missing values | 11 | 0 |
| Missing TotalCharges values | 11 | 0 |

### Additional Validation Results

| Validation Check | Result | Status |
|---|---:|---|
| Missing values | 0 | PASS |
| Duplicate records | 0 | PASS |
| Duplicate customer IDs | 0 | PASS |
| Tenure outliers | 0 | PASS |
| MonthlyCharges outliers | 0 | PASS |
| TotalCharges outliers | 0 | PASS |
| Customer records retained | 7,043 | PASS |
| Variables retained | 21 | PASS |

All original customer records and variables were retained during preprocessing.

## 10. Limitations

Replacing missing total charges with zero was based on the observation that the affected customers had zero months of tenure. Although this is a reasonable assumption, the original billing information was not available for independent confirmation.

Furthermore, the absence of detected outliers using the boxplot method does not necessarily guarantee that every observation is free from unusual characteristics.

## 11. Deliverables

The following files were produced as part of the data preprocessing stage:

- `R_Scripts/01_Data_Preprocessing.R` – Data understanding, cleaning and validation script.
- `Dataset/Cleaned_Data.csv` – Final cleaned dataset containing 7,043 customer records and 21 variables.
- `Report/Member1_Data_Preprocessing_Report.md` – Supporting documentation of preprocessing activities and validation results.

## 12. Handover to Member 2

The cleaned dataset was provided to Member 2 for feature engineering and data preparation.

The preprocessing stage ensured that the dataset contained no missing values or duplicate records, providing a consistent foundation for subsequent feature engineering, exploratory data analysis, classification and clustering.

## 13. Conclusion

The data understanding and preprocessing stage was successfully completed. Missing values were handled, data types were established, duplicates were checked and numerical variables were examined for potential outliers.

The final cleaned dataset retained all 7,043 customer records and 21 variables and was prepared for the subsequent stages of the Telecom Customer Churn Prediction project.
