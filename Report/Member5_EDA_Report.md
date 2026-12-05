
# Telecom Customer Churn Prediction
## Exploratory Data Analysis (EDA) Report



## Project Information

| Property | Details |
|---|---|
| Module | PUSL2076 |
| Project Title | Telecom Customer Churn Prediction |
| Individual Contribution | Member 5 - Exploratory Data Analysis |
| Dataset | IBM Telco Customer Churn Dataset |
| Programming Language | R |
| Development Environment | RStudio |
| Version Control | Git and GitHub |
| Git Branch | exploratory-data-analysis |
| Analysis Script | R_Scripts/05_Exploratory_Data_Analysis.R |
| Output Directory | Outputs/EDA/ |



## Table of Contents

1. Executive Summary
2. Introduction
3. EDA Objectives
4. Individual Responsibilities
5. Dataset Description
6. Analytical Methodology
7. Descriptive Statistical Analysis
8. Customer Churn Distribution
9. Demographic Characteristics
10. Customer Tenure Analysis
11. Financial Characteristics
12. Contract Type Analysis
13. Payment and Billing Analysis
14. Telecommunication Services
15. Additional Service Analysis
16. Numerical Correlation Analysis
17. Engineered Feature Analysis
18. Multivariate Exploratory Data Analysis
19. Categorical Statistical Analysis
20. Numerical Statistical Analysis
21. Consolidated Key Findings
22. Business Recommendations
23. Analytical Limitations
24. Output Quality Assurance
25. Reproducibility and Deliverables
26. Conclusion and References



## 1. Executive Summary

This report presents the exploratory data analysis conducted as the Member 5 contribution to the Telecom Customer Churn Prediction project.

The analysis investigated customer demographics, financial characteristics, contract arrangements, payment methods, service subscriptions, engineered features and their relationships with customer churn.

The cleaned dataset contained 7,043 customer records. Of these, 1,869 customers had churned, representing an overall churn rate of 26.54%.

Contract type demonstrated the strongest categorical association with churn, with a Cramer's V effect size of 0.410. Customer tenure demonstrated the largest standardized numerical mean difference, with Hedges' g equal to -0.852.

Month-to-month contracts, shorter customer tenure, electronic check payments, fiber optic internet services and the absence of online security or technical support were associated with higher observed churn rates.

Multivariate analysis identified several overlapping customer segments with churn rates exceeding 50%.

Statistical analysis established that 18 of the 20 primary categorical association tests were statistically significant after Benjamini-Hochberg adjustment. Three of the four numerical variables demonstrated significant differences under both Welch's t-test and the Wilcoxon rank-sum test.

A total of 105 output files were generated, consisting of 44 CSV files and 61 PNG visualizations. All 14 automated quality assurance checks passed successfully.

The findings provide evidence for customer retention investigations and support the interpretation of the wider group project. However, the observed associations do not establish causal relationships.

### Executive Summary Visualization

![EDA Executive Summary](../Outputs/EDA/EDA_Executive_Summary.png)

*Figure 1: Executive summary of the principal exploratory and statistical findings.*



## 2. Introduction

Customer churn refers to customers discontinuing their relationship with a service provider. In the telecommunications industry, customer churn is an important business concern because retaining existing customers contributes to revenue stability and customer lifetime value.

Exploratory data analysis provides a systematic approach to understanding customer characteristics, identifying patterns and investigating relationships before interpreting predictive modelling results.

The purpose of this individual contribution was to investigate the IBM Telco Customer Churn Dataset through descriptive statistics, data visualization, correlation analysis, multivariate exploration and statistical hypothesis testing.

The analysis was conducted using R and RStudio, with reproducible scripts and exported analytical deliverables maintained through Git and GitHub.



## 3. EDA Objectives

The main objectives of the exploratory data analysis were:

- Understand the structure and characteristics of the cleaned dataset.
- Investigate the distribution of customer churn.
- Identify customer characteristics associated with higher observed churn.
- Examine demographic, financial and service-related factors.
- Analyze numerical correlations and potential multicollinearity.
- Investigate engineered customer features.
- Examine joint relationships between customer characteristics.
- Evaluate statistical significance using appropriate tests.
- Quantify association strength using effect sizes.
- Develop evidence-based business recommendations.
- Produce reproducible and professionally presented analytical outputs.



## 4. Individual Responsibilities

The Member 5 contribution focused on exploratory data analysis and statistical interpretation.

The responsibilities included:

- Importing and validating the cleaned dataset.
- Performing descriptive statistical analysis.
- Investigating categorical and numerical characteristics.
- Developing customer churn visualizations.
- Conducting numerical correlation analysis.
- Reproducing existing feature definitions for descriptive analysis.
- Performing multivariate exploratory analysis.
- Conducting categorical and numerical statistical tests.
- Calculating statistical effect sizes.
- Consolidating key findings and business recommendations.
- Documenting analytical limitations.
- Performing output quality assurance.
- Preparing the individual EDA report.

The cleaned dataset produced by the preprocessing stage was reused without modification.

The feature definitions developed by Member 2 were reproduced in a temporary analytical dataset without modifying the original modelling datasets.

Model training, hyperparameter tuning and final model evaluation were outside the scope of this individual contribution.



## 5. Dataset Description

### 5.1 Original Cleaned Dataset

The analysis used:

`Dataset/Cleaned_Data.csv`

| Dataset Characteristic | Value |
|---|---:|
| Customer records | 7,043 |
| Original variables | 21 |
| Customer identifier | customerID |
| Target variable | Churn |
| Numerical predictors | 3 |
| Original categorical predictors | 16 |
| Missing values after preprocessing | 0 |
| Duplicate customer identifiers | 0 |

The target variable contains two categories:

- No: retained customers.
- Yes: churned customers.

### 5.2 Numerical Variables

| Variable | Description |
|---|---|
| tenure | Recorded duration of the customer relationship in months |
| MonthlyCharges | Monthly amount charged to the customer |
| TotalCharges | Total recorded charges accumulated by the customer |

### 5.3 Categorical Variables

The original categorical predictors included:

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

The customerID variable was retained for dataset integrity verification and was not treated as a predictive characteristic in the EDA statistical tests.

### 5.4 Engineered Features

Four engineered features were reproduced using the definitions established during the feature engineering stage.

| Feature | Description |
|---|---|
| TenureGroup | Customer tenure grouped into four intervals |
| TotalServices | Number of subscribed services according to the agreed feature definition |
| AutomaticPayment | Indicates whether an automatic payment method is used |
| FamilyStatus | Combined partner and dependent status |

The temporary engineered EDA dataset contained 7,043 rows and 25 columns.

All original 21 columns were verified as unchanged.

Supporting output:

[Variable Information](../Outputs/EDA/Variable_Information.csv)



## 6. Analytical Methodology

The exploratory analysis followed a structured workflow:

1. Project setup and package preparation.
2. Dataset import and validation.
3. Variable classification.
4. Descriptive statistical analysis.
5. Univariate and bivariate visualization.
6. Numerical correlation analysis.
7. Engineered feature analysis.
8. Multivariate exploratory analysis.
9. Statistical hypothesis testing.
10. Effect size calculation.
11. Findings consolidation.
12. Output quality assurance.

### 6.1 R Packages

The principal R packages used were:

| Package | Purpose |
|---|---|
| ggplot2 | Statistical visualization |
| dplyr | Data manipulation |
| tidyr | Data transformation |
| readr | CSV import and export |
| scales | Numerical and percentage formatting |
| corrplot | Correlation visualization support |
| patchwork | Combining visualizations |
| effectsize | Statistical effect size support |
| broom | Statistical result organization support |
| forcats | Categorical variable handling |
| png | PNG image quality verification |

Base R statistical functions were used for hypothesis testing and the implemented effect size calculations.

### 6.2 Churn Rate Calculation

Customer churn rates were calculated as:

**Churn Rate (%) = (Churned Customers / Total Customers in the Group) × 100**

For multivariate analyses, the denominator contained only customers satisfying both selected characteristics.

This prevented misleading comparisons based solely on the number of churned customers.

### 6.3 Statistical Analysis Settings

The statistical analysis used:

- Significance level of 0.05.
- Two-sided numerical comparison tests.
- Individual 95% confidence intervals.
- Benjamini-Hochberg adjusted p-values.
- Cramer's V for categorical associations.
- Hedges' g for standardized mean differences.
- Rank-biserial correlation for rank-based comparisons.
- Random seed 42 where reproducible sampling or simulation was required.

All statistical analyses were conducted for exploratory interpretation rather than confirmatory causal inference.



## 7. Descriptive Statistical Analysis

### 7.1 Numerical Descriptive Statistics

| Variable | Mean | Median | Standard Deviation |
|---|---:|---:|---:|
| tenure | 32.4 | 29.0 | 24.6 |
| MonthlyCharges | 64.8 | 70.4 | 30.1 |
| TotalCharges | 2,280 | 1,395 | 2,267 |

Values are rounded for reporting.

Customer tenure ranged from 0 to 72 months.

TotalCharges demonstrated substantial variability, with a mean considerably higher than its median, suggesting an asymmetric distribution.

### 7.2 Selected Categorical Distributions

| Characteristic | Category | Frequency |
|---|---|---:|
| Contract | Month-to-month | 3,875 |
| Contract | One year | 1,473 |
| Contract | Two year | 1,695 |
| InternetService | Fiber optic | 3,096 |
| InternetService | DSL | 2,421 |
| InternetService | No internet | 1,526 |
| PaymentMethod | Electronic check | 2,365 |
| PhoneService | Yes | 6,361 |
| PaperlessBilling | Yes | 4,171 |

Month-to-month contracts represented the largest contract category.

Fiber optic internet represented the largest internet service category.

Supporting outputs:

- [Numerical Descriptive Statistics](../Outputs/EDA/Numerical_Descriptive_Statistics.csv)
- [Categorical Descriptive Statistics](../Outputs/EDA/Categorical_Descriptive_Statistics.csv)



## 8. Customer Churn Distribution

| Churn Status | Customers | Percentage |
|---|---:|---:|
| No | 5,174 | 73.46% |
| Yes | 1,869 | 26.54% |
| Total | 7,043 | 100.00% |

The retained-to-churned class ratio was approximately 2.77:1.

The target variable therefore demonstrated class imbalance.

This finding supports the importance of evaluating classification models using measures beyond accuracy alone, including precision, recall, F1-score and discrimination metrics.

![Customer Churn Distribution](../Outputs/EDA/Churn_Distribution.png)

*Figure 2: Distribution of retained and churned customers.*

Supporting output:

[Churn Summary](../Outputs/EDA/Churn_Summary.csv)



## 9. Demographic Characteristics

### 9.1 Gender

| Gender | Observed Churn Rate |
|---|---:|
| Female | 26.92% |
| Male | 26.16% |

The difference between gender categories was approximately 0.76 percentage points.

Gender did not demonstrate a statistically significant marginal association with churn after multiple comparison adjustment.

### 9.2 Senior Citizen Status

| Customer Group | Observed Churn Rate |
|---|---:|
| Senior citizen | 41.68% |
| Non-senior citizen | 23.61% |

Senior citizens demonstrated a higher observed churn rate, with a difference of approximately 18.08 percentage points.

This finding should be interpreted cautiously because other customer characteristics may contribute to the observed difference.

![Demographic Churn Analysis](../Outputs/EDA/Demographic_Churn.png)

*Figure 3: Gender and senior citizen churn comparisons.*

### 9.3 Partner and Dependent Status

| Characteristic | Churn Rate |
|---|---:|
| No partner | 32.96% |
| Partner | 19.66% |
| No dependents | 31.28% |
| Dependents | 15.45% |

Customers without partners or dependents demonstrated higher observed churn rates.

These associations do not establish that family circumstances directly influence customer retention.

![Family Characteristics](../Outputs/EDA/Family_Characteristics_Churn.png)

*Figure 4: Customer churn by partner and dependent status.*



## 10. Customer Tenure Analysis

| Statistic | Retained Customers | Churned Customers |
|---|---:|---:|
| Mean tenure | 37.6 months | 18.0 months |
| Median tenure | 38 months | 10 months |
| Standard deviation | 24.1 months | 19.5 months |

Retained customers had a mean tenure approximately 19.59 months longer than churned customers.

The observed difference indicates that shorter recorded customer tenure is strongly associated with churn.

![Tenure Boxplot](../Outputs/EDA/Tenure_Boxplot.png)

*Figure 5: Customer tenure distributions by churn status.*

![Tenure Churn Rate](../Outputs/EDA/Tenure_Churn_Rate.png)

*Figure 6: Observed churn proportions across recorded tenure values.*

Recorded tenure is not equivalent to prospective time-to-event data. Therefore, these observed churn proportions should not be interpreted as monthly churn hazards.

Supporting output:

[Tenure Churn Summary](../Outputs/EDA/Tenure_Churn_Summary.csv)



## 11. Financial Characteristics

### 11.1 Monthly Charges

| Statistic | Retained | Churned |
|---|---:|---:|
| Mean | 61.3 | 74.4 |
| Median | 64.4 | 79.6 |
| Standard deviation | 31.1 | 24.7 |

Churned customers paid approximately 13.18 more per month on average.

This indicates a positive marginal association between monthly charges and churn.

### 11.2 Total Charges

| Statistic | Retained | Churned |
|---|---:|---:|
| Mean | 2,550 | 1,532 |
| Median | 1,680 | 704 |
| Standard deviation | 2,330 | 1,891 |

Churned customers accumulated lower total charges on average.

This relationship may partly reflect their shorter recorded tenure.

### 11.3 Monthly Charge Ranges

Observed churn rates were not strictly increasing across all monthly charge ranges.

Customers paying between 80 and below 100 demonstrated a higher churn rate than customers paying 100 or more.

The multivariate analysis further showed that charge-related churn patterns varied according to internet service type.

![Financial Characteristics](../Outputs/EDA/Financial_Characteristics_Churn.png)

*Figure 7: Financial characteristics and customer churn.*

Supporting outputs:

- [Charges Churn Summary](../Outputs/EDA/Charges_Churn_Summary.csv)
- [Charges Group Differences](../Outputs/EDA/Charges_Group_Differences.csv)
- [Monthly Charge Range Summary](../Outputs/EDA/Monthly_Charge_Range_Churn_Summary.csv)



## 12. Contract Type Analysis

| Contract | Total Customers | Churned Customers | Churn Rate |
|---|---:|---:|---:|
| Month-to-month | 3,875 | 1,655 | 42.71% |
| One year | 1,473 | 166 | 11.27% |
| Two year | 1,695 | 48 | 2.83% |

Month-to-month customers demonstrated the highest observed churn rate.

The difference between month-to-month and two-year contracts was approximately 39.88 percentage points.

Furthermore, month-to-month customers accounted for 88.55% of all churned customers.

Contract type demonstrated the strongest categorical association among the tested predictors, with Cramer's V equal to 0.410.

![Contract Type and Churn](../Outputs/EDA/Contract_Churn.png)

*Figure 8: Customer churn by contract type.*

The results support further investigation into voluntary contract incentives and customer loyalty programmes.

Supporting output:

[Contract Churn Summary](../Outputs/EDA/Contract_Churn_Summary.csv)



## 13. Payment and Billing Analysis

### 13.1 Payment Method

| Payment Method | Churn Rate |
|---|---:|
| Electronic check | 45.29% |
| Mailed check | 19.11% |
| Automatic bank transfer | 16.71% |
| Automatic credit card | 15.24% |

Electronic check customers demonstrated the highest observed churn rate.

The difference between electronic check and automatic credit card customers was approximately 30.04 percentage points.

### 13.2 Paperless Billing

| Paperless Billing | Churn Rate |
|---|---:|
| Yes | 33.57% |
| No | 16.33% |

Paperless billing customers demonstrated higher observed churn.

However, this association may reflect differences in other customer characteristics, including contract and service arrangements.

![Payment and Billing Analysis](../Outputs/EDA/Payment_Billing_Churn.png)

*Figure 9: Payment methods and paperless billing relationships with churn.*

Supporting outputs:

- [Payment Method Summary](../Outputs/EDA/Payment_Method_Churn_Summary.csv)
- [Paperless Billing Summary](../Outputs/EDA/Paperless_Billing_Churn_Summary.csv)



## 14. Telecommunication Services

### 14.1 Internet Service

| Internet Service | Customers | Churn Rate |
|---|---:|---:|
| Fiber optic | 3,096 | 41.89% |
| DSL | 2,421 | 18.96% |
| No internet service | 1,526 | 7.40% |

Fiber optic customers demonstrated the highest observed churn rate among internet service categories.

Potential explanations involving pricing, service reliability or customer satisfaction require further investigation because these mechanisms were not established by the dataset.

### 14.2 Phone Service

| Phone Service | Churn Rate |
|---|---:|
| Yes | 26.71% |
| No | 24.93% |

Phone service demonstrated a relatively small descriptive difference and no statistically significant marginal association after multiple comparison adjustment.

### 14.3 Multiple Lines

| Multiple Lines | Churn Rate |
|---|---:|
| Yes | 28.61% |
| No | 25.04% |
| No phone service | 24.93% |

MultipleLines demonstrated a statistically significant but negligible association with churn.

![Telecommunication Services](../Outputs/EDA/Telecommunication_Services_Churn.png)

*Figure 10: Telecommunication service characteristics and churn.*



## 15. Additional Service Analysis

The analysis investigated six additional internet services:

- OnlineSecurity
- OnlineBackup
- DeviceProtection
- TechSupport
- StreamingTV
- StreamingMovies

A separate comparison was conducted among the 5,517 customers with internet service.

This prevented customers without internet access from being interpreted as customers who had declined an available additional service.

| Additional Service | Without Service | With Service |
|---|---:|---:|
| Online security | 41.77% | 14.61% |
| Technical support | 41.64% | 15.17% |
| Online backup | 39.93% | 21.53% |
| Device protection | 39.13% | 22.50% |
| Streaming movies | 33.68% | 29.94% |
| Streaming TV | 33.52% | 30.07% |

Online security and technical support demonstrated the largest descriptive differences among internet customers.

Streaming subscriptions demonstrated considerably smaller differences.

![Additional Services Comparison](../Outputs/EDA/Additional_Services_Churn_Comparison.png)

*Figure 11: Churn rate comparisons among internet customers.*

Supporting output:

[Additional Services Churn Comparison](../Outputs/EDA/Additional_Services_Churn_Comparison.csv)



## 16. Numerical Correlation Analysis

Pearson and Spearman correlations were calculated for tenure, MonthlyCharges, TotalCharges and a binary representation of churn.

Churn was encoded as:

- No = 0
- Yes = 1

### 16.1 Pearson Correlation Matrix

| Variable | tenure | MonthlyCharges | TotalCharges | Churn |
|---|---:|---:|---:|---:|
| tenure | 1.0000 | 0.2479 | 0.8262 | -0.3522 |
| MonthlyCharges | 0.2479 | 1.0000 | 0.6512 | 0.1934 |
| TotalCharges | 0.8262 | 0.6512 | 1.0000 | -0.1983 |
| Churn | -0.3522 | 0.1934 | -0.1983 | 1.0000 |

### 16.2 Correlations with Churn

| Predictor | Pearson | Spearman |
|---|---:|---:|
| tenure | -0.3522 | -0.3671 |
| MonthlyCharges | 0.1934 | 0.1847 |
| TotalCharges | -0.1983 | -0.2300 |

Tenure demonstrated the strongest absolute correlation with churn among the three original numerical predictors.

### 16.3 Potential Multicollinearity

Tenure and TotalCharges demonstrated:

- Pearson correlation: 0.8262.
- Spearman correlation: 0.8897.

This strong relationship suggests a potential multicollinearity concern when interpreting regression coefficients.

However, correlation alone does not establish problematic multicollinearity within a fitted model. Further model-specific diagnostics would be required.

No predictors were removed and no existing models were modified as part of this analysis.

![Pearson Correlation Heatmap](../Outputs/EDA/Pearson_Correlation_Heatmap.png)

*Figure 12: Pearson correlations among numerical variables and binary churn.*

Supporting outputs:

- [Pearson Correlation Matrix](../Outputs/EDA/Pearson_Correlation_Matrix.csv)
- [Spearman Correlation Matrix](../Outputs/EDA/Spearman_Correlation_Matrix.csv)
- [Numerical Churn Correlations](../Outputs/EDA/Numerical_Churn_Correlations.csv)



## 17. Engineered Feature Analysis

The four feature definitions established by Member 2 were reproduced in a separate temporary dataset for descriptive analysis.

### 17.1 TenureGroup

| Tenure Group | Customers | Churn Rate |
|---|---:|---:|
| 0-12 Months | 2,186 | 47.44% |
| 13-24 Months | 1,024 | 28.71% |
| 25-48 Months | 1,594 | 20.39% |
| 49+ Months | 2,239 | 9.51% |

Observed churn proportions decreased across increasing tenure groups.

Customers in the first tenure group accounted for 1,037 of all 1,869 churned customers.

### 17.2 TotalServices

TotalServices was calculated using the agreed subscription-count definition, including phone service, multiple lines, six additional internet services and internet service availability.

| Number of Services | Customers | Churn Rate |
|---|---:|---:|
| 1 | 1,264 | 10.92% |
| 2 | 859 | 30.97% |
| 3 | 846 | 44.92% |
| 4 | 965 | 36.48% |
| 5 | 922 | 31.34% |
| 6 | 908 | 25.55% |
| 7 | 676 | 22.49% |
| 8 | 395 | 12.41% |
| 9 | 208 | 5.29% |

The relationship was nonlinear.

Customers with three services demonstrated the highest observed churn rate, followed by decreasing churn proportions across higher service counts.

### 17.3 AutomaticPayment

| Automatic Payment | Customers | Churn Rate |
|---|---:|---:|
| No | 3,977 | 34.67% |
| Yes | 3,066 | 15.98% |

Automatic payments included automatic bank transfers and automatic credit card payments.

The observed churn rate difference was approximately 18.69 percentage points.

### 17.4 FamilyStatus

| Family Status | Churn Rate |
|---|---:|
| No Partner or Dependents | 34.24% |
| Partner Only | 25.41% |
| Dependents Only | 21.33% |
| Partner and Dependents | 14.24% |

Customers with both partners and dependents demonstrated the lowest observed churn rate among the four family categories.

![Engineered Features](../Outputs/EDA/Engineered_Features_Churn.png)

*Figure 13: Engineered feature relationships with customer churn.*

Supporting outputs:

- [Engineered Feature Summary](../Outputs/EDA/Engineered_Features_Churn_Summary.csv)
- [Engineered Feature Comparison](../Outputs/EDA/Engineered_Features_Churn_Comparison.csv)
- [TotalServices Statistics](../Outputs/EDA/Engineered_TotalServices_Statistics.csv)



## 18. Multivariate Exploratory Data Analysis

Multivariate analysis investigated joint relationships between customer characteristics.

Three combinations were selected:

1. Contract type and tenure group.
2. Internet service and monthly charge range.
3. Contract type and payment method.

Each analysis accounted for all 7,043 customers and 1,869 churned customers.

Groups with fewer than 30 customers were designated for cautious interpretation. None of the observed combinations fell below this threshold.

### 18.1 Contract and Tenure Group

| Tenure Group | Monthly Contract | One Year | Two Year |
|---|---:|---:|---:|
| 0-12 Months | 51.35% | 10.48% | 0.00% |
| 13-24 Months | 37.72% | 8.12% | 0.00% |
| 25-48 Months | 32.92% | 10.62% | 2.19% |
| 49+ Months | 26.02% | 12.93% | 3.33% |

Customers in their first 12 months with month-to-month contracts contributed 1,024 churned customers.

This represented approximately 54.79% of all churned customers.

Zero observed churn in certain two-year contract groups should not be interpreted as zero future churn risk.

### 18.2 Internet Service and Monthly Charges

Within the observed DSL and fiber optic monthly charge ranges, churn proportions decreased across higher charge categories.

Fiber optic customers paying between 60 and below 80 demonstrated a churn rate of 56.81%.

This finding illustrates how aggregate relationships may differ from relationships observed within customer subgroups.

Unobserved combinations were treated as missing combinations rather than zero churn rates.

### 18.3 Contract and Payment Method

| Payment Method | Monthly Contract | One Year | Two Year |
|---|---:|---:|---:|
| Automatic bank transfer | 34.13% | 9.72% | 3.37% |
| Automatic credit card | 32.78% | 10.30% | 2.24% |
| Electronic check | 53.73% | 18.44% | 7.74% |
| Mailed check | 31.58% | 6.82% | 0.79% |

Electronic check customers demonstrated the highest observed churn rate within every contract category.

### 18.4 Combined Multivariate Visualization

![Multivariate Churn Analysis](../Outputs/EDA/Multivariate_Churn_Analysis.png)

*Figure 14: Joint relationships between contract, tenure, internet service, charges and payment methods.*

The analysis provides descriptive evidence of overlapping customer characteristics. It does not establish adjusted causal effects or formally tested statistical interactions.

Supporting outputs:

- [Contract and Tenure Summary](../Outputs/EDA/Contract_Tenure_Churn_Summary.csv)
- [Internet and Charges Summary](../Outputs/EDA/Internet_Monthly_Charges_Churn_Summary.csv)
- [Contract and Payment Summary](../Outputs/EDA/Contract_Payment_Churn_Summary.csv)



## 19. Categorical Statistical Analysis

### 19.1 Chi-Square Test of Independence

Pearson Chi-square tests were conducted to investigate associations between categorical predictors and churn.

The hypotheses were:

**Null hypothesis:** The selected categorical predictor and customer churn are independent.

**Alternative hypothesis:** The selected categorical predictor and customer churn are associated.

A total of 20 primary categorical tests were performed, covering 16 original categorical predictors and four engineered features.

TotalServices was treated as a categorical variable for this analysis.

### 19.2 Expected Frequency Assumptions

The expected frequency guidelines required:

- No expected frequency below 1.
- At least 80% of expected frequencies equal to or above 5.

All 20 primary tests satisfied these guidelines.

Every expected cell frequency was above 5, with the smallest expected frequency approximately 55.2.

Consequently, Pearson Chi-square tests were used for all primary categorical predictors without requiring Monte Carlo simulation.

Independence of customer observations remained an analytical assumption.

### 19.3 Multiple Comparison Adjustment

Benjamini-Hochberg adjustment was applied to the 20 primary p-values to address multiple comparison concerns.

A separate adjustment was applied to the six supplementary internet-only tests.

### 19.4 Cramer's V Results

| Predictor | Adjusted P-value | Cramer's V | Effect Size |
|---|---:|---:|---|
| Contract | 1.17e-256 | 0.410 | Medium |
| TenureGroup | 1.96e-184 | 0.349 | Medium |
| OnlineSecurity | 1.96e-184 | 0.347 | Medium |
| TechSupport | 7.22e-180 | 0.343 | Medium |
| InternetService | 3.83e-159 | 0.322 | Medium |
| PaymentMethod | 1.23e-139 | 0.303 | Medium |
| OnlineBackup | 5.94e-131 | 0.292 | Small |
| DeviceProtection | 1.38e-121 | 0.282 | Small |
| TotalServices | 1.11e-95 | 0.258 | Small |
| StreamingMovies | 5.34e-82 | 0.231 | Small |
| StreamingTV | 1.01e-81 | 0.231 | Small |
| AutomaticPayment | 3.12e-69 | 0.210 | Small |
| PaperlessBilling | 4.02e-58 | 0.192 | Small |
| FamilyStatus | 6.08e-52 | 0.185 | Small |
| Dependents | 4.37e-43 | 0.164 | Small |
| SeniorCitizen | 1.18e-36 | 0.151 | Small |
| Partner | 1.79e-36 | 0.150 | Small |
| MultipleLines | 0.00385 | 0.0401 | Negligible |
| PhoneService | 0.333 | 0.0119 | Negligible |
| gender | 0.470 | 0.00861 | Negligible |

Effect sizes were interpreted using approximate guidelines of 0.10, 0.30 and 0.50 for small, medium and large associations.

These thresholds were used as descriptive interpretation aids rather than universal business importance criteria.

### 19.5 Statistical Significance Summary

| Statistical Decision | Number of Predictors |
|---|---:|
| Statistically significant | 18 |
| Not statistically significant | 2 |
| Total | 20 |

Contract demonstrated the strongest categorical association.

Gender and PhoneService did not provide sufficient evidence of a marginal association at the selected significance level.

MultipleLines demonstrated statistical significance despite a negligible effect size.

This illustrates that statistical significance does not necessarily imply practical importance.

![Cramer's V Effect Sizes](../Outputs/EDA/Cramers_V_Effect_Size_Comparison.png)

*Figure 15: Comparison of categorical association effect sizes.*

### 19.6 Supplementary Internet-Only Analysis

Six additional Chi-square tests were conducted among the 5,517 customers with internet service.

| Service | Adjusted P-value | Cramer's V |
|---|---:|---:|
| OnlineSecurity | 7.73e-96 | 0.281 |
| TechSupport | 7.09e-92 | 0.274 |
| OnlineBackup | 9.69e-48 | 0.196 |
| DeviceProtection | 2.35e-39 | 0.177 |
| StreamingMovies | 0.00345 | 0.0401 |
| StreamingTV | 0.00591 | 0.0371 |

All six supplementary tests remained statistically significant.

However, streaming services demonstrated negligible effect sizes after restricting the analysis to internet customers.

This suggests that the full-dataset streaming service associations partly reflect differences associated with internet service availability.

![Internet Only Effect Sizes](../Outputs/EDA/Internet_Only_Cramers_V_Comparison.png)

*Figure 16: Additional service association strengths among internet customers.*

Supporting outputs:

- [Chi-Square Test Results](../Outputs/EDA/Chi_Square_Test_Results.csv)
- [Observed and Expected Frequencies](../Outputs/EDA/Chi_Square_Observed_Expected_Frequencies.csv)
- [Internet-Only Statistical Results](../Outputs/EDA/Internet_Only_Chi_Square_Results.csv)



## 20. Numerical Statistical Analysis

### 20.1 Selected Numerical Variables

Four numerical characteristics were analyzed:

- tenure
- MonthlyCharges
- TotalCharges
- TotalServices

Comparisons were conducted between 5,174 retained customers and 1,869 churned customers.

### 20.2 Normality Assessment

Shapiro-Wilk tests and Q-Q plots were used to assess numerical distributions.

Because Shapiro-Wilk testing in R supports a maximum of 5,000 observations, a reproducible random sample of 5,000 retained customers was used for each retained-group normality test.

All 1,869 churned customers were used for each churned-group normality test.

All eight Shapiro-Wilk tests rejected the normality hypothesis.

![Numerical Normality Assessment](../Outputs/EDA/Numerical_Normality_QQ_Plots.png)

*Figure 17: Numerical normality assessment using Q-Q plots.*

### 20.3 Variance Assessment

Brown-Forsythe tests were performed by comparing absolute deviations from group medians.

| Variable | F Statistic | P-value | Equal Variance Rejected |
|---|---:|---:|---|
| tenure | 417 | 3.96e-90 | Yes |
| TotalCharges | 166 | 1.27e-37 | Yes |
| MonthlyCharges | 362 | 1.03e-78 | Yes |
| TotalServices | 363 | 5.72e-79 | Yes |

All four variance tests rejected equality of group variances.

### 20.4 Welch's Independent Samples T-Test

Welch's t-test was selected because it does not require equal population variances.

The large sample sizes also support its use alongside complementary distributional analyses.

| Variable | Mean Difference | Adjusted P-value | Significant |
|---|---:|---:|---|
| tenure | -19.59 | 4.78e-232 | Yes |
| TotalCharges | -1,018 | 1.18e-74 | Yes |
| MonthlyCharges | 13.18 | 1.15e-72 | Yes |
| TotalServices | -0.101 | 0.0631 | No |

Mean differences were calculated as churned customers minus retained customers.

### 20.5 Wilcoxon Rank-Sum Test

The Wilcoxon rank-sum test provided a complementary rank-based comparison.

An asymptotic calculation accounting for tied observations and continuity correction was used.

A numerically stable tail probability calculation was implemented to prevent incorrect zero p-values.

| Variable | Adjusted P-value | Significant |
|---|---:|---|
| tenure | 9.68e-208 | Yes |
| TotalCharges | 1.14e-82 | Yes |
| MonthlyCharges | 4.42e-54 | Yes |
| TotalServices | 0.684 | No |

The Wilcoxon results agreed with the Welch test decisions for all four numerical variables.

The rank-sum test was not interpreted solely as a test of median differences.

### 20.6 Hedges' g and Rank-Biserial Correlation

| Variable | Hedges' g | Effect Size | Rank-Biserial |
|---|---:|---|---:|
| tenure | -0.852 | Large | -0.480 |
| TotalCharges | -0.458 | Small | -0.301 |
| MonthlyCharges | 0.446 | Small | 0.242 |
| TotalServices | -0.0439 | Negligible | -0.00630 |

Negative effect sizes indicate higher values among retained customers.

Positive effect sizes indicate higher values among churned customers.

Tenure demonstrated the largest standardized mean difference.

![Hedges' g Effect Sizes](../Outputs/EDA/Numerical_Hedges_G_Effect_Sizes.png)

*Figure 18: Standardized numerical mean differences.*

![Rank-Biserial Effect Sizes](../Outputs/EDA/Numerical_Rank_Biserial_Effect_Sizes.png)

*Figure 19: Rank-based numerical differences.*

### 20.7 Confidence Intervals

| Variable | Mean Difference | 95% Lower Limit | 95% Upper Limit |
|---|---:|---:|---:|
| tenure | -19.59 | -20.7 | -18.5 |
| TotalCharges | -1,018 | -1,125 | -911 |
| MonthlyCharges | 13.18 | 11.8 | 14.6 |
| TotalServices | -0.101 | -0.209 | 0.00556 |

The TotalServices confidence interval included zero, consistent with its non-significant Welch test result.

These were individual confidence intervals rather than simultaneous multiple-comparison-adjusted intervals.

### 20.8 Interpretation of TotalServices

TotalServices demonstrated a statistically significant categorical association with churn, with Cramer's V equal to 0.258.

However, its mean difference was negligible and neither the Welch nor Wilcoxon comparison was statistically significant.

These results are not contradictory.

The categorical analysis identified differences across individual service counts, whereas the numerical comparisons examined average values and overall rank tendencies.

This finding demonstrates the importance of applying complementary analytical methods to investigate nonlinear relationships.

Supporting outputs:

- [Numerical Statistical Results](../Outputs/EDA/Numerical_Statistical_Test_Results.csv)
- [Normality Test Results](../Outputs/EDA/Numerical_Normality_Test_Results.csv)
- [Variance Test Results](../Outputs/EDA/Numerical_Variance_Test_Results.csv)



## 21. Consolidated Key Findings

| ID | Analysis Area | Key Finding |
|---|---|---|
| F01 | Overall churn | 26.54% of customers churned |
| F02 | Contract | Monthly contract churn was 42.71% compared with 2.83% for two-year contracts |
| F03 | Tenure | Customers in the first 12 months had 47.44% churn |
| F04 | Internet service | Fiber optic customers had 41.89% churn |
| F05 | Online security | Churn was 41.77% without security and 14.61% with security among internet customers |
| F06 | Technical support | Churn was 41.64% without support and 15.17% with support among internet customers |
| F07 | Payment method | Electronic check customers had 45.29% churn |
| F08 | Automatic payment | Automatic payment customers had 15.98% churn compared with 34.67% for other payment methods |
| F09 | Monthly charges | Churned customers paid 13.18 more monthly on average |
| F10 | Early tenure and monthly contract | Observed churn rate was 51.35% |
| F11 | Electronic check and monthly contract | Observed churn rate was 53.73% |
| F12 | Fiber optic charge segment | Observed churn rate was 56.81% for the 60 to below 80 charge range |
| F13 | Numerical correlation | Tenure and TotalCharges had Pearson correlation of 0.8262 |
| F14 | Statistical significance | 18 of 20 primary categorical tests were significant |
| F15 | TotalServices | Significant categorical association but no significant Welch or Wilcoxon result |

### 21.1 Selected High-Churn Customer Segments

| Customer Segment | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| Fiber optic and monthly charges 60 to below 80 | 697 | 396 | 56.81% |
| Electronic check and month-to-month contract | 1,850 | 994 | 53.73% |
| Early tenure and month-to-month contract | 1,994 | 1,024 | 51.35% |

These selected customer segments demonstrated observed churn rates substantially above the overall dataset churn rate.

However, the groups may overlap and their customer counts must not be added together as distinct individuals.

![Selected High-Churn Segments](../Outputs/EDA/EDA_Selected_Churn_Segments.png)

*Figure 20: Selected customer segments with high observed churn rates.*

Supporting outputs:

- [Consolidated Key Findings](../Outputs/EDA/EDA_Key_Findings.csv)
- [Selected Churn Segments](../Outputs/EDA/EDA_Selected_Churn_Segments.csv)



## 22. Business Recommendations

The following recommendations were developed from the exploratory evidence.

| ID | Focus Area | Proposed Action |
|---|---|---|
| R01 | Early customer retention | Evaluate proactive onboarding and customer support during the first year |
| R02 | Contract arrangements | Evaluate voluntary longer-term contract incentives and loyalty benefits |
| R03 | Technical support | Investigate support accessibility, responsiveness and service quality |
| R04 | Online security | Evaluate affordable security packages and customer education |
| R05 | Payment convenience | Investigate payment friction and voluntary automatic payment incentives |
| R06 | Fiber optic services | Investigate pricing, service reliability and customer satisfaction |
| R07 | Pricing and service packages | Evaluate appropriate bundles and service value for different customer segments |
| R08 | Model interpretation | Communicate correlated predictors and statistical limitations to the modelling team |

### 22.1 Evaluation of Recommendations

Potential evaluation measures include:

- Early customer retention.
- Subsequent customer churn.
- Customer satisfaction.
- Technical support satisfaction.
- Payment failures.
- Service subscription uptake.
- Contract uptake.
- Model diagnostic results.

The recommendations are proposed business interventions rather than demonstrated causal solutions.

Controlled trials, prospective monitoring or other appropriate evaluation designs would be required to establish their effectiveness.

Supporting output:

[EDA Business Recommendations](../Outputs/EDA/EDA_Business_Recommendations.csv)



## 23. Analytical Limitations

| Limitation | Description |
|---|---|
| Observational data | Statistical associations do not establish causation |
| Generalizability | Findings may not represent all telecommunications providers |
| Potential confounding | Customer characteristics may jointly influence observed associations |
| Class imbalance | Classification accuracy alone may provide an incomplete performance assessment |
| Correlated predictors | Tenure and TotalCharges may complicate regression coefficient interpretation |
| Overlapping segments | Customers may belong to multiple high-churn segments |
| Engineered feature dependence | Engineered variables contain information derived from existing predictors |
| Statistical significance | Significant p-values may accompany negligible practical effect sizes |
| Non-normal distributions | Numerical comparisons require careful distributional interpretation |
| Multiple comparisons | Adjusted p-values reduce but do not eliminate exploratory interpretation concerns |
| Historical customer snapshot | Recorded tenure does not establish future churn hazards |
| Full-dataset EDA | Findings must not be used to retune existing models or alter held-out evaluations |

Additional considerations include:

- Independent customer observations were assumed.
- Effect size thresholds were approximate interpretation guidelines.
- Statistical tests evaluated marginal associations rather than adjusted predictor effects.
- The dataset did not establish the underlying reasons for service dissatisfaction.
- The selected high-churn segments were descriptive and were not prospectively validated.
- Statistical significance and effect size rankings should not be interpreted as machine learning feature importance.

Supporting output:

[EDA Limitations](../Outputs/EDA/EDA_Limitations.csv)



## 24. Output Quality Assurance

Automated quality assurance was performed after completion of the analytical work.

### 24.1 Analytical Deliverables

| File Type | Analytical Files | Quality Checks Passed |
|---|---:|---:|
| CSV | 42 | 42 |
| PNG | 61 | 61 |
| Total | 103 | 103 |

Two additional CSV files were generated to document quality assurance.

### 24.2 Final Output Counts

| File Type | Final Count |
|---|---:|
| CSV files | 44 |
| PNG visualizations | 61 |
| Total files | 105 |

### 24.3 Automated Quality Checks

| Quality Check | Result |
|---|---|
| Expected analytical file count | Passed |
| Expected CSV file count | Passed |
| Expected PNG file count | Passed |
| Expected filenames match | Passed |
| No duplicate filenames | Passed |
| All analytical files readable | Passed |
| All analytical files non-empty | Passed |
| All CSV tables readable and non-empty | Passed |
| No CSV parsing problems | Passed |
| PNG dimensions acceptable | Passed |
| PNG resolution metadata near 300 DPI | Passed |
| No files at or above 50 MiB | Passed |
| Evidence file references valid | Passed |
| Recommendation references valid | Passed |

All 14 automated quality checks passed successfully.

No analytical files were identified as requiring automated review.

### 24.4 Storage and Image Resolution

The combined analytical output size was approximately 11.13 MiB.

The largest individual analytical output was approximately 0.804 MiB.

The executive summary visualization had dimensions of 7,200 by 4,800 pixels and was exported at 300 DPI.

The executive summary was manually inspected in an external image viewer and demonstrated a readable four-panel layout without visible title or label overlap.

Automated quality checks verify technical file properties but cannot guarantee the visual readability of every chart. Manual inspection of the remaining visualizations should therefore form part of the final submission review.

Supporting outputs:

- [EDA Output Inventory](../Outputs/EDA/EDA_Output_Inventory.csv)
- [EDA Quality Checks](../Outputs/EDA/EDA_Quality_Checks.csv)



## 25. Reproducibility and Deliverables

### 25.1 Repository Structure

    Telecom-Customer-Churn-Prediction/
    |
    |-- Dataset/
    |   `-- Cleaned_Data.csv
    |
    |-- R_Scripts/
    |   `-- 05_Exploratory_Data_Analysis.R
    |
    |-- Outputs/
    |   `-- EDA/
    |       |-- 44 CSV files
    |       `-- 61 PNG files
    |
    `-- Report/
        `-- Member5_EDA_Report.md

The structure above represents the files relevant to the Member 5 contribution.

Other group members' files are not shown.

### 25.2 Reproducing the Analysis

To reproduce the analysis:

1. Clone or obtain the project repository.
2. Open the project directory in RStudio.
3. Ensure the working directory is the repository root.
4. Ensure the cleaned dataset exists in the Dataset directory.
5. Install the required R packages if they are missing.
6. Source the exploratory data analysis script.

The following R command can be executed from the repository root:

    source("R_Scripts/05_Exploratory_Data_Analysis.R")

The script regenerates the analytical outputs and quality assurance summaries in the Outputs/EDA directory.

The original cleaned dataset and existing modelling datasets are not overwritten by this analysis.

A clean-session reproducibility check is required before final submission.

### 25.3 Individual Contribution Files

The primary Member 5 deliverables are:

- [Exploratory Data Analysis Script](../R_Scripts/05_Exploratory_Data_Analysis.R)
- [EDA Output Directory](../Outputs/EDA/)
- [Output Inventory](../Outputs/EDA/EDA_Output_Inventory.csv)
- [Key Findings](../Outputs/EDA/EDA_Key_Findings.csv)
- [Business Recommendations](../Outputs/EDA/EDA_Business_Recommendations.csv)
- [Analytical Limitations](../Outputs/EDA/EDA_Limitations.csv)
- [Quality Assurance Results](../Outputs/EDA/EDA_Quality_Checks.csv)
- This individual EDA report.

The individual contribution is maintained on the exploratory-data-analysis Git branch for review and integration into the group project.



## 26. Conclusion and References

### 26.1 Conclusion

The exploratory data analysis provided a comprehensive investigation of customer churn within the IBM Telco Customer Churn Dataset.

The analysis established an overall churn rate of 26.54% and identified meaningful relationships involving contract type, customer tenure, payment arrangements, internet services and additional service subscriptions.

Contract type demonstrated the strongest categorical association, while customer tenure demonstrated the largest standardized numerical mean difference.

The multivariate analysis highlighted overlapping customer segments with observed churn rates exceeding 50%, particularly customers with month-to-month contracts, shorter tenure, electronic check payments and selected fiber optic charge arrangements.

Statistical testing supported 18 of the 20 primary categorical associations and three of the four numerical comparisons.

Effect size analysis demonstrated that statistical significance should not be interpreted independently of practical association strength.

The nonlinear TotalServices findings further demonstrated the importance of combining categorical, numerical and visualization-based analytical methods.

The final contribution generated 105 organized output files, supported by automated quality assurance and reproducible R code.

Overall, the analysis provides evidence for customer retention investigations and contextual interpretation of the group prediction models while preserving the existing preprocessing, feature engineering, model training and evaluation workflows.

The findings should be interpreted as exploratory associations rather than causal relationships.

### 26.2 References

1. IBM. Telco Customer Churn Dataset. Dataset source used by the group project.

2. R Core Team. R: A Language and Environment for Statistical Computing. R Foundation for Statistical Computing.

3. Wickham, H. (2016). ggplot2: Elegant Graphics for Data Analysis. Springer.

4. Benjamini, Y., and Hochberg, Y. (1995). Controlling the False Discovery Rate: A Practical and Powerful Approach to Multiple Testing. Journal of the Royal Statistical Society: Series B, 57(1), 289-300.

5. Shapiro, S. S., and Wilk, M. B. (1965). An Analysis of Variance Test for Normality (Complete Samples). Biometrika, 52(3/4), 591-611.

6. Welch, B. L. (1947). The Generalization of Student's Problem When Several Different Population Variances Are Involved. Biometrika, 34(1/2), 28-35.

7. Mann, H. B., and Whitney, D. R. (1947). On a Test of Whether One of Two Random Variables Is Stochastically Larger than the Other. Annals of Mathematical Statistics, 18(1), 50-60.

8. Brown, M. B., and Forsythe, A. B. (1974). Robust Tests for the Equality of Variances. Journal of the American Statistical Association, 69(346), 364-367.

9. Hedges, L. V., and Olkin, I. (1985). Statistical Methods for Meta-Analysis. Academic Press.

10. Telecom Customer Churn Prediction Group Project. Internal preprocessing, feature engineering and exploratory data analysis deliverables.

### 26.3 Project Resources

- [Group GitHub Repository](https://github.com/DewminiCparindi/Telecom-Customer-Churn-Prediction)
- [R Project](https://www.r-project.org/)
- [CRAN Package Repository](https://cran.r-project.org/)
- [ggplot2 Documentation](https://ggplot2.tidyverse.org/)



