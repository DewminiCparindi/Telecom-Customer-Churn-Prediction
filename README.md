# Telecom Customer Churn Prediction

## Project Overview

This project applies data analytics and machine learning techniques to identify customers who are likely to discontinue their telecommunications services.

The project combines data preprocessing, feature engineering, exploratory data analysis, classification, customer segmentation and model evaluation to support customer retention decisions.

## Academic Information

- Module Code: PUSL2076
- University: NSBM Green University
- Faculty: Faculty of Computing
- Project Type: Group Assessment
- Group Size: 6 Members
- Programming Language: R
- Development Environment: RStudio
- Version Control: Git and GitHub

## Project Objectives

- Understand customer characteristics and churn behaviour.
- Identify and resolve data quality issues.
- Develop meaningful features for predictive modelling.
- Explore factors associated with customer churn.
- Develop and compare classification models.
- Identify customer segments using K-Means clustering.
- Evaluate predictive performance using multiple metrics.
- Provide data-driven customer retention recommendations.

## Dataset

The project uses the IBM Telco Customer Churn dataset.

| Attribute | Description |
|---|---|
| Original records | 7,043 |
| Original variables | 21 |
| Target variable | Churn |
| Non-churned customers | 5,174 |
| Churned customers | 1,869 |
| Churn rate | 26.54% |
| Missing values after preprocessing | 0 |

The dataset includes customer demographics, subscribed services, account information, billing details and churn status.

## Analytical Methodology

The project follows the following analytical workflow:

1. Data understanding and preprocessing
2. Feature engineering and data preparation
3. Exploratory data analysis
4. Classification model development
5. Logistic regression evaluation
6. K-Means customer segmentation
7. Final model evaluation and comparison
8. Business recommendations

## Machine Learning Techniques

### Classification

Three classification models were developed:

- Logistic Regression
- Decision Tree
- Random Forest

The models were developed using a stratified 80:20 training and testing split and repeated five-fold cross-validation with two repetitions.

### Clustering

K-Means clustering was used to identify customer segments based on:

- Customer tenure
- Monthly charges
- Total charges

The numerical variables were standardized before clustering. The churn variable was excluded from cluster formation and used subsequently for cluster profiling.

The Elbow Method and Silhouette Analysis supported the selection of four customer segments.

## Repository Structure

```text
Telecom-Customer-Churn-Prediction/
|
|-- Dataset/
|   |-- WA_Fn-UseC_-Telco-Customer-Churn.csv
|   |-- Cleaned_Data.csv
|   |-- Engineered_Data.csv
|   |-- Training_Data.csv
|   |-- Testing_Data.csv
|   |-- Training_Data.rds
|   |-- Testing_Data.rds
|
|-- R_Scripts/
|   |-- 01_Data_Preprocessing.R
|   |-- 02_Feature_Engineering.R
|   |-- 03_Model_Development.R
|   |-- 04_Logistic_Regression_Evaluation.R
|   |-- 05_Exploratory_Data_Analysis.R
|   |-- 06_Final_Model_Evaluation.R
|   |-- 07_KMeans_Clustering.R
|
|-- Models/
|   |-- Logistic_Regression.rds
|   |-- Decision_Tree.rds
|   |-- Random_Forest.rds
|   |-- KMeans_Clustering.rds
|
|-- Outputs/
|   |-- EDA/
|   |-- Clustering/
|   |-- Evaluation/
|   |-- Other model outputs
|
|-- Report/
|   |-- Member1_Data_Preprocessing_Report.md
|   |-- Member4_Logistic_Regression_Report.md
|   |-- Member5_EDA_Report.md
|   |-- Member6_Final_Evaluation_Report.md
|   |-- KMeans_Clustering_Report.md
|
|-- .gitignore
|-- README.md
```

## Software Requirements

- R
- RStudio
- Git (optional for cloning the repository)
- Internet connection for initial package installation

Development and individual script testing were performed using R 4.6.1.

## Required R Packages

The project uses the following R packages:

| Category | Packages |
|---|---|
| Data manipulation | dplyr, tidyr, readr, stringr, tibble, forcats |
| Machine learning | caret, recipes, rpart, randomForest |
| Visualization | ggplot2, rpart.plot, scales, corrplot, patchwork, png |
| Model evaluation | pROC, PRROC |
| Statistical analysis | effectsize, broom |
| Clustering | cluster |

## Installation Instructions

### Step 1: Clone the Repository

```bash
git clone https://github.com/DewminiCparindi/Telecom-Customer-Churn-Prediction.git
cd Telecom-Customer-Churn-Prediction
```

Alternatively, download the repository as a ZIP file from GitHub and extract it.

### Step 2: Open RStudio

Open RStudio and set the working directory to the root folder of the downloaded repository.

```r
setwd("path/to/Telecom-Customer-Churn-Prediction")
getwd()
```

Replace the example path with the actual location of the repository on your computer.

### Step 3: Install Required Packages

Run the following code in the RStudio console:

```r
packages <- c(
  "dplyr", "caret", "ggplot2", "recipes",
  "rpart", "rpart.plot", "randomForest",
  "pROC", "tidyr", "readr", "scales",
  "corrplot", "patchwork", "effectsize",
  "broom", "forcats", "PRROC", "cluster",
  "png", "stringr", "tibble"
)

missing_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}
```

## Script Execution Order

Execute the scripts from the repository root directory in the following order:

| Order | Script | Purpose |
|---|---|---|
| 1 | 01_Data_Preprocessing.R | Dataset cleaning and validation |
| 2 | 02_Feature_Engineering.R | Feature creation and data splitting |
| 3 | 03_Model_Development.R | Classification model training |
| 4 | 04_Logistic_Regression_Evaluation.R | Logistic regression and threshold evaluation |
| 5 | 05_Exploratory_Data_Analysis.R | Statistical analysis and visualization |
| 6 | 07_KMeans_Clustering.R | Customer segmentation |
| 7 | 06_Final_Model_Evaluation.R | Final model comparison and evaluation |

The K-Means clustering script must be executed before the final model evaluation script because the final evaluation uses clustering outputs.

The scripts can be executed individually in RStudio. Allow each script to complete before proceeding to the next script.

Model training may require additional execution time depending on the computer's available resources.

## Classification Results

The following results were obtained using the held-out testing dataset.

| Model | Accuracy | Precision | Recall | F1-Score | ROC-AUC |
|---|---:|---:|---:|---:|---:|
| Logistic Regression | 80.60% | 66.78% | 53.35% | 59.31% | 0.8441 |
| Decision Tree | 78.75% | 64.68% | 43.70% | 52.16% | 0.7192 |
| Random Forest | 79.10% | 68.37% | 39.41% | 50.00% | 0.8249 |
| Optimized Logistic Regression | 78.54% | 57.67% | 71.58% | 63.88% | 0.8441 |

### Final Model Selection

Logistic Regression with an optimized classification threshold of 0.35 was selected as the preferred model for customer retention analysis.

The optimized threshold was selected using cross-validation predictions rather than the held-out testing dataset.

Although the optimized threshold reduces overall accuracy and precision compared with the default threshold, it improves recall and F1-score, allowing more potentially churned customers to be identified.

## Customer Segmentation Results

K-Means clustering identified four customer segments.

| Cluster | Customers | Churn Rate | Retention Priority |
|---|---:|---:|---|
| Cluster 1 | 1,703 | 24.66% | Medium |
| Cluster 2 | 1,157 | 5.01% | Low |
| Cluster 3 | 2,274 | 48.24% | High |
| Cluster 4 | 1,909 | 15.40% | Low |

### Clustering Evaluation

| Metric | Result |
|---|---:|
| Selected number of clusters | 4 |
| Total customers segmented | 7,043 |
| Average silhouette score (sample of 2,000) | 0.4725 |
| Between-cluster sum of squares as percentage of total | 80.37% |
| Variance explained by first two principal components | 98.01% |

Cluster 3 represents the highest retention priority based on its observed churn rate.

The retention priorities are descriptive business categories rather than independently validated individual churn predictions.

## Business Recommendations

- Prioritize retention activities for customers with high predicted churn probabilities.
- Investigate the needs of short-tenure, high-spending customers.
- Provide targeted retention offers and appropriate contract incentives.
- Improve customer support and service satisfaction.
- Monitor churn indicators and model performance regularly.
- Consider the costs of retention campaigns and false-positive predictions when selecting classification thresholds.

## Group Member Contributions

| Member | Responsibility |
|---|---|
| Member 1 | Data understanding, preprocessing, K-Means clustering and project integration |
| Member 2 | Feature engineering and data preparation |
| Member 3 | Machine learning model development |
| Member 4 | Logistic regression evaluation and threshold optimization |
| Member 5 | Exploratory data analysis and visualization |
| Member 6 | Final model evaluation and comparison |

Each member contributed to the project through GitHub branches, commits, pull requests and supporting project activities.

## Generated Outputs

The project generates:

- Cleaned and engineered datasets
- Training and testing datasets
- Saved classification and clustering models
- Model predictions and evaluation metrics
- ROC and precision-recall curves
- Confusion matrix comparisons
- Exploratory data visualizations
- Statistical analysis results
- Customer segmentation profiles
- Clustering evaluation visualizations
- Data quality and evaluation checks

## Project Limitations

- The analysis is based on a historical telecommunications dataset.
- The dataset contains an imbalance between churned and non-churned customers.
- Model performance may differ when applied to other telecommunications companies.
- K-Means clustering depends on feature selection, scaling and the selected number of clusters.
- Customer segmentation describes observed customer characteristics and does not establish causal relationships.
- Business recommendations require further validation before real-world implementation.

## Documentation

Supporting technical documentation is available in the Report directory.

Generated analysis results, visualizations and evaluation metrics are available in the Outputs directory.

## Reproducibility

The repository contains the original dataset, R scripts, generated datasets, trained models and analysis outputs.

The modelling and clustering workflows use fixed random seeds where specified in the scripts to support reproducibility.

Minor numerical differences may occur across different R versions, package versions and operating systems.

## Repository Link

https://github.com/DewminiCparindi/Telecom-Customer-Churn-Prediction

## Acknowledgements

This project was developed as part of the PUSL2076 group assessment at NSBM Green University.

The IBM Telco Customer Churn dataset is acknowledged as the source of the customer data used in this project.

## Conclusion

This project demonstrates the application of data preprocessing, exploratory data analysis, classification and clustering techniques to a telecommunications customer churn problem.

The findings provide insights into customer churn behaviour, predictive model performance and customer segmentation, supporting informed customer retention strategies.
