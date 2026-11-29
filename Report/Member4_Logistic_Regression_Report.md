# Member 4 – Logistic Regression Model Evaluation Report

## 1. Introduction

This report presents the evaluation of the Logistic Regression model developed for the Telecom Customer Churn Prediction project. The objective is to assess the model's ability to predict whether a customer will leave the telecom service.

The model was evaluated using a testing dataset containing 1,407 customer records.

## 2. Model Evaluation

The Logistic Regression model was evaluated using the following performance metrics:

- Accuracy
- Precision
- Recall (Sensitivity)
- Specificity
- F1-score
- Area Under the ROC Curve (AUC)

### 2.1 Model Performance Results

| Evaluation Metric | Result |
|---|---:|
| Accuracy | 80.60% |
| Precision | 66.78% |
| Recall (Sensitivity) | 53.35% |
| Specificity | 90.43% |
| F1-score | 59.31% |
| Balanced Accuracy | 71.89% |
| ROC-AUC | 0.8441 |

The model achieved an accuracy of 80.60%, indicating that approximately 81% of test observations were classified correctly.

The ROC-AUC value of 0.8441 indicates good discrimination between customers who churn and customers who do not churn.

However, the recall of 53.35% shows that the model misses a considerable proportion of customers who actually churn.

## 3. Confusion Matrix

The confusion matrix obtained from the testing dataset is shown below.

| Predicted / Actual | Churn: Yes | Churn: No |
|---|---:|---:|
| Predicted: Yes | 199 | 99 |
| Predicted: No | 174 | 935 |

The model correctly identified 199 customers who churned and 935 customers who did not churn.

However, 174 customers who actually churned were incorrectly predicted as non-churners.

## 4. ROC Curve Analysis

The Receiver Operating Characteristic (ROC) curve was generated to evaluate the model's classification performance across different decision thresholds.

The model achieved an AUC of 0.8441, suggesting good predictive discrimination.

![Logistic Regression ROC Curve](../Outputs/Logistic_Regression_ROC.png)

## 5. Significant Predictors

Statistical significance was examined using the Logistic Regression model coefficients and their associated p-values.

Predictors with p-values below 0.05 were considered statistically significant.

The analysis identified several significant predictors, including:

- Tenure
- Total Charges
- Senior Citizen status
- Online Security
- Online Backup
- Tech Support
- Contract Type
- Paperless Billing
- Payment Method

These results suggest that customer tenure, service subscriptions, contract arrangements, and billing characteristics are associated with customer churn.

The detailed results are available in:

`Outputs/Logistic_Regression_Significant_Predictors.csv`

## 6. Classification Threshold Analysis

Different probability thresholds were evaluated to examine the trade-off between precision, recall, and overall accuracy.

| Threshold | Accuracy | Precision | Recall | F1-score | Specificity |
|---|---:|---:|---:|---:|---:|
| 0.5 | 80.60% | 66.78% | 53.35% | 59.31% | 90.43% |
| 0.4 | 79.10% | 59.75% | 64.88% | 62.21% | 84.24% |
| 0.3 | 76.19% | 53.61% | 75.60% | 62.74% | 76.40% |

Reducing the classification threshold increased recall but reduced accuracy and specificity.

For customer retention applications, a lower threshold may be useful when identifying more potential churners is more important than minimizing false-positive predictions.

The threshold of 0.3 achieved the highest recall among the three tested thresholds.

## 7. Model Diagnostics

The following diagnostic checks were performed:

| Diagnostic | Result |
|---|---|
| Model convergence | TRUE |
| Model rank | 28 |
| Missing coefficients | 0 |

The model converged successfully, and no missing coefficients were detected.

## 8. Business Implications

The Logistic Regression model can support telecom customer retention strategies by identifying customers who may be at risk of leaving.

The findings suggest that the company could:

- Prioritize retention campaigns for customers predicted to churn.
- Examine customer tenure and contract arrangements when developing retention strategies.
- Investigate whether service support and billing experiences contribute to churn risk.
- Consider a lower classification threshold when the business objective is to identify a larger proportion of potential churners.

These recommendations should be evaluated alongside the costs of retention campaigns and false-positive predictions.

## 9. Conclusion

The Logistic Regression model achieved an accuracy of 80.60% and an ROC-AUC of 0.8441 on the testing dataset.

Although the model demonstrated good overall classification performance, its recall at the default threshold was relatively low.

Threshold analysis showed that recall could be improved by reducing the classification threshold.

Overall, Logistic Regression provides a useful baseline for telecom customer churn prediction and offers interpretable insights into factors associated with churn.

## 10. Output Files

The following files were generated during the evaluation:

1. `R_Scripts/04_Logistic_Regression_Evaluation.R`
2. `Outputs/Logistic_Regression_ROC.png`
3. `Outputs/Logistic_Regression_Results.csv`
4. `Outputs/Logistic_Regression_Significant_Predictors.csv`
5. `Outputs/Logistic_Regression_Threshold_Results.csv`

**Member 4 – Logistic Regression Evaluation Completed.**