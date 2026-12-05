# K-Means Clustering and Customer Segmentation

**Module:** PUSL2076  
**Project:** Telecom Customer Churn Prediction  
**Contributor:** Member 1

## 1. Objective

The objective of this analysis is to apply unsupervised machine learning to identify meaningful customer segments based on customer tenure and spending behaviour.

K-Means clustering complements the existing supervised classification models by providing additional insights into customer characteristics and retention opportunities.

## 2. Dataset and Feature Selection

The cleaned IBM Telco Customer Churn dataset contains 7,043 customer records and 21 variables.

Three numerical features were selected:

- tenure
- MonthlyCharges
- TotalCharges

The Churn variable was excluded from clustering inputs and used only for subsequent customer segment interpretation.

All selected features were standardized using Z-score standardization to prevent differences in measurement scales from dominating Euclidean distances.

## 3. Methodology

K-Means clustering was implemented in R using the Lloyd algorithm, 25 random initializations, a maximum of 300 iterations and a reproducible random seed of 42.

The Elbow Method evaluated K values from 1 to 10. Silhouette analysis evaluated K values from 2 to 10 using a reproducible sample of 2,000 customers to reduce computational requirements.

Candidate clustering models were fitted using all 7,043 customers.

## 4. Optimal Number of Clusters

Four clusters were selected because K = 4 achieved the highest observed average Silhouette Score of approximately 0.4725.

The Elbow Plot also demonstrated diminishing improvements in within-cluster sum of squares around K = 4–5.

Although K = 2 achieved a similar Silhouette Score, four clusters provide more detailed customer segmentation.

## 5. Clustering Evaluation

| Metric | Result |
|---|---:|
| Optimal K | 4 |
| Total customers | 7,043 |
| Average sampled Silhouette Score | 0.472484 |
| Within-cluster sum of squares | 4,147.89 |
| Between-cluster sum of squares | 16,978.11 |
| Between-cluster variation | 80.37% |

The Silhouette Score indicates moderate cluster separation. The between-cluster variation indicates that approximately 80.37% of the total variation in the standardized feature space is represented by differences between cluster centres.

## 6. Customer Segment Analysis

| Cluster | Customers | Average tenure | Average monthly charges | Churn rate |
|---|---:|---:|---:|---:|
| 1 | 1,703 | 10.21 | 31.78 | 24.66% |
| 2 | 1,157 | 53.57 | 34.82 | 5.01% |
| 3 | 2,274 | 15.41 | 80.77 | 48.24% |
| 4 | 1,909 | 59.49 | 93.27 | 15.40% |

Cluster 1 represents short-tenure customers with relatively low monthly spending.

Cluster 2 represents long-tenure customers with relatively low monthly spending and the lowest observed churn rate.

Cluster 3 represents short-tenure customers with relatively high monthly spending and the highest observed churn rate.

Cluster 4 represents long-tenure customers with high monthly spending.

## 7. Principal Component Analysis

PCA was applied to visualize the customer clusters in two dimensions.

- PC1 explained approximately 72.69% of the variance.
- PC2 explained approximately 25.33% of the variance.
- Together, the first two components explained approximately 98.01% of the total variance.

PCA was used for visualization rather than as an input transformation for the final clustering model.

## 8. Feature Sensitivity Analysis

Correlation analysis identified a strong positive correlation of approximately 0.826 between tenure and TotalCharges.

A sensitivity analysis was therefore conducted by excluding TotalCharges and fitting another four-cluster model.

| Feature set | Silhouette Score |
|---|---:|
| Three features | 0.472484 |
| Two features | 0.473868 |

The reduced-feature model produced a marginally higher score. However, these scores were calculated in different feature spaces and cannot establish that one model is definitively superior.

The three-feature model was retained for its customer spending interpretation, while acknowledging potential feature redundancy.

## 9. Business Recommendations

- Cluster 1: Improve onboarding and early customer engagement.
- Cluster 2: Maintain customer satisfaction through affordable service plans and loyalty benefits.
- Cluster 3: Prioritize retention campaigns, personalized offers and proactive customer support.
- Cluster 4: Maintain premium service quality and reward long-term customer loyalty.

These recommendations are exploratory and require further business validation.

## 10. Limitations

K-Means is sensitive to feature selection, correlated variables, outliers and initial cluster centres.

Silhouette analysis was performed on a reproducible sample rather than the complete dataset.

The observed cluster-wise churn rates are descriptive associations and do not establish causation or future predictive performance.

The clustering model was developed using the complete cleaned dataset for exploratory segmentation. Its results should not be interpreted as independent test-set classification performance.

## 11. Conclusion

K-Means clustering successfully identified four customer segments with different tenure, spending and observed churn characteristics.

Cluster 3 demonstrated the highest observed churn rate of 48.24%, making it a potential priority for customer retention initiatives.

The clustering analysis complements the supervised classification models and provides additional business insights for customer relationship management.