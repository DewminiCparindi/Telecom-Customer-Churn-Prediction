# Member 4 – Logistic Regression Evaluation

## PUSL2076 Group Assessment
**Project:** Telecom Customer Churn Prediction

### 1. Objective

The objective of this component is to evaluate the Logistic Regression model developed by Member 3, investigate significant predictors of customer churn, optimize the classification threshold, and assess model reliability.

### 2. Evaluation Methodology

The previously trained Logistic Regression model was imported from the saved RDS file without retraining.

The model was developed using repeated 5-fold cross-validation with two repetitions. The independent testing dataset contained 1,407 observations.

The evaluation metrics included accuracy, precision, recall, specificity, F1 score, balanced accuracy and the Area Under the ROC Curve (AUC).

### 3. Classification Threshold Optimization

Seventeen classification thresholds ranging from 0.10 to 0.90, with increments of 0.05, were evaluated using saved out-of-fold training predictions.

The threshold that maximized the cross-validation F1 score was selected. This approach avoided using the testing dataset for threshold selection.

The selected classification threshold was **0.35**.

### 4. Model Performance

| Metric | Default Threshold (0.50) | Optimized Threshold (0.35) |
|---|---:|---:|
| Accuracy | 80.60% | 78.54% |
| Precision | 66.78% | 57.67% |
| Recall | 53.35% | 71.58% |
| Specificity | 90.43% | 81.04% |
| F1 Score | 59.31% | 63.88% |
| Balanced Accuracy | 71.89% | 76.31% |
| AUC | 0.844119 | 0.844119 |

The optimized threshold improved recall by approximately 18.23 percentage points and F1 score by 4.57 percentage points.

Although accuracy, precision and specificity decreased, the optimized threshold identified a greater proportion of customers at risk of churn. This may support customer retention strategies where missing potential churners is costly.

### 5. ROC Curve Analysis

The Logistic Regression model achieved an AUC of 0.844119, indicating good discrimination between churn and non-churn customers.

The ROC curve was generated using the false positive rate and true positive rate, with a diagonal reference line and the calculated AUC.

The AUC remained unchanged because threshold optimization changes the classification decision rather than the underlying predicted probabilities.

### 6. Significant Predictor Analysis

Regression coefficients, standard errors, Z-statistics, P-values, odds ratios and 95% Wald confidence intervals were extracted.

Predictors with P-values below 0.05 were identified as statistically significant, excluding the intercept.

Predictors associated with lower churn odds included:

- Two-year contracts
- Customer tenure
- One-year contracts
- Technical support
- Online security
- Online backup

Predictors associated with higher churn odds included:

- Paperless billing
- Electronic check payment
- Senior citizen status
- Total charges
- The engineered tenure group indicator for 49 or more months

These associations are conditional on the other predictors included in the model.

### 7. Model Validation

Validation checks were implemented to verify:

- Model convergence
- Finite regression coefficients
- Correct testing prediction count
- Absence of missing predictions
- Valid probability ranges
- Probability totals
- Valid optimized classification threshold
- Successful generation of output files

### 8. Generated Outputs

- Logistic_Regression_Results.csv
- Logistic_Regression_ROC.png
- Logistic_Regression_All_Coefficients.csv
- Logistic_Regression_Significant_Predictors.csv
- Logistic_Regression_Threshold_Results.csv
- Logistic_Regression_Optimized_Results.csv

### 9. Limitations

The model uses transformed and scaled predictors. Therefore, odds ratios must be interpreted according to the processed predictor units.

Statistical significance indicates association rather than causation. The significance results should be treated as exploratory.

The optimized threshold increases churn detection but also increases false positive classifications. Its suitability depends on the business costs of missed churners and unnecessary retention interventions.

### 10. Conclusion

The Logistic Regression model demonstrated good predictive discrimination with an AUC of 0.844119.

Cross-validation-based threshold optimization improved recall, F1 score and balanced accuracy. The selected threshold of 0.35 provides an alternative to the default threshold when identifying potential churners is a higher priority than minimizing false positives.

The evaluation provides useful statistical and predictive insights for the final model comparison and customer retention recommendations.