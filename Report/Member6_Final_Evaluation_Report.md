# Member 6 – Final Model Evaluation Report

## 1. Introduction

Customer churn is an important issue for telecommunications companies because losing customers can affect their business and revenue. Therefore, identifying customers who are more likely to leave is useful when planning customer retention strategies.

In this project, three machine learning models were evaluated to predict customer churn: Logistic Regression, Decision Tree, and Random Forest. Their performance was compared using different evaluation measures to understand how well each model identifies customers who may leave the service.

In addition to the classification models, the existing K-Means clustering results were also analysed. This helped us understand different customer groups and identify which groups have a higher risk of churn.

## 2. Purpose of the Evaluation

The main purpose of this evaluation was to compare the developed models and understand which one performs better in predicting customer churn.

The main tasks included:

- Comparing the performance of Logistic Regression, Decision Tree, and Random Forest.
- Evaluating the models using accuracy, precision, recall, specificity, F1-score, and balanced accuracy.
- Comparing the ROC-AUC and Precision-Recall AUC results.
- Checking how the optimized Logistic Regression threshold affects prediction results.
- Analysing the existing K-Means clustering results.
- Identifying customer groups with higher churn rates.
- Providing recommendations that could help improve customer retention.

## 3. Dataset and Evaluation Methodology

For this project, we used the IBM Telco Customer Churn dataset. The classification models were evaluated using the existing testing dataset, which contained 1,407 customer records.

Among these customers:

- 1,034 customers did not churn.
- 373 customers churned.

For the evaluation, **Churn = Yes** was treated as the positive class.

The prediction results exported by the previous team members were used for this evaluation. The existing testing dataset was reused to verify the actual churn values and evaluate model performance. No new data splitting, model training or model modification was performed.

The evaluation focused on three classification models:

1. Logistic Regression
2. Decision Tree
3. Random Forest

Confusion matrices, classification performance measures, ROC curves, ROC-AUC, and Precision-Recall curves were used to compare the models.

## 4. Classification Model Performance Comparison

The three models were evaluated using the same testing dataset. The results are shown below.

| Model | Accuracy | Precision | Recall | Specificity | F1-Score | Balanced Accuracy |
|---|---:|---:|---:|---:|---:|---:|
| Logistic Regression | 0.8060 | 0.6678 | 0.5335 | 0.9043 | 0.5931 | 0.7189 |
| Decision Tree | 0.7875 | 0.6468 | 0.4370 | 0.9139 | 0.5216 | 0.6755 |
| Random Forest | 0.7910 | 0.6837 | 0.3941 | 0.9342 | 0.5000 | 0.6642 |

### 4.1 Comparison of Results

According to the results, Logistic Regression performed best in terms of accuracy, recall, F1-score, and balanced accuracy.

Random Forest achieved the highest precision and specificity. This means it was better at correctly identifying predicted churners and customers who would stay, based on these particular measures.

Decision Tree recorded the lowest accuracy, precision, ROC-AUC and PR-AUC, while Random Forest recorded the lowest recall, F1-score and balanced accuracy.

Overall, Logistic Regression provided the best balance of performance among the three models. However, accuracy alone is not enough to judge a churn prediction model because the dataset contains more customers who did not churn than customers who did.

## 5. ROC Curve and AUC Evaluation

ROC curves were created to compare how well the three models could distinguish between customers who churned and those who stayed.

The AUC results are shown below.

| Model | ROC-AUC |
|---|---:|
| Logistic Regression | 0.8441 |
| Decision Tree | 0.7192 |
| Random Forest | 0.8249 |

### 5.1 Discussion

Logistic Regression achieved the highest ROC-AUC value of 0.8441. This indicates that it had the strongest ability to distinguish between churn and non-churn customers among the three models.

Random Forest also performed well, with an AUC value of 0.8249. Decision Tree recorded the lowest value of 0.7192.

Based on these results, Logistic Regression showed the strongest ROC performance.

## 6. Precision-Recall Curve Evaluation

Precision-Recall curves were also used to compare the models. This evaluation is useful for our project because identifying customers who are likely to leave is one of the main goals of churn prediction.

The PR-AUC results were:

| Model | PR-AUC |
|---|---:|
| Logistic Regression | 0.6666 |
| Decision Tree | 0.5680 |
| Random Forest | 0.6235 |

### 6.1 Discussion

Logistic Regression achieved the highest PR-AUC value of 0.6666. Random Forest followed with 0.6235, while Decision Tree recorded 0.5680.

These results show that Logistic Regression provided the best overall precision-recall performance among the three models.

This is important because a churn prediction model should not only identify customers correctly but should also help the company find customers who may need attention before they leave.

## 7. Logistic Regression Threshold Comparison

In addition to the default classification threshold of 0.50, we also examined the optimized threshold of 0.35 for Logistic Regression.

The optimized threshold had already been selected using cross-validation predictions by the previous team member. It was not selected by adjusting the threshold using the testing results.

The comparison is shown below.

| Metric | Default Threshold (0.50) | Optimized Threshold (0.35) |
|---|---:|---:|
| Accuracy | 0.8060 | 0.7854 |
| Precision | 0.6678 | 0.5767 |
| Recall | 0.5335 | 0.7158 |
| Specificity | 0.9043 | 0.8104 |
| F1-Score | 0.5931 | 0.6388 |
| Balanced Accuracy | 0.7189 | 0.7631 |
| ROC-AUC | 0.8441 | 0.8441 |

### 7.1 Discussion

When the threshold was reduced from 0.50 to 0.35, recall increased from 0.5335 to 0.7158. The F1-score and balanced accuracy also improved.

However, precision decreased from 0.6678 to 0.5767, and specificity decreased from 0.9043 to 0.8104.

In simple terms, the lower threshold helped the model identify more customers who were actually going to churn. However, it also increased the number of customers incorrectly identified as potential churners.

For a telecommunications company, this lower threshold could be useful when the priority is to identify as many potential churners as possible. However, the company should also consider the additional cost of contacting customers who may not actually leave.

The ROC-AUC remained the same because changing the classification threshold does not change the predicted probabilities used to calculate the ROC curve.

## 8. K-Means Clustering Evaluation

Apart from predicting customer churn, we also examined the existing K-Means clustering results to understand the different types of customers in the dataset.

The clustering process identified four customer segments from a total of 7,043 customers.

The main clustering results are shown below.

| Evaluation Measure | Result |
|---|---:|
| Optimal Number of Clusters | 4 |
| Total Customers | 7,043 |
| Silhouette Score | 0.4725 |
| Explained Variation | 80.37% |
| Overall Churn Rate | 26.54% |

The silhouette score of 0.4725 suggests a moderate level of separation between the customer groups.

### 8.1 Customer Segment Analysis

The four customer segments had different customer characteristics and churn rates.

| Cluster | Customer Segment | Customers | Churn Rate | Retention Priority |
|---|---|---:|---:|---|
| 1 | Short-tenure low-spending | 1,703 | 24.66% | Medium |
| 2 | Long-tenure low-spending | 1,157 | 5.01% | Low |
| 3 | Short-tenure high-spending | 2,274 | 48.24% | High |
| 4 | Long-tenure high-spending | 1,909 | 15.40% | Low |

### 8.2 Discussion

One of the most important findings is that Cluster 3 has the highest churn rate of 48.24%. This group contains short-tenure, high-spending customers, with 2,274 customers in total.

This suggests that customers who have recently joined and spend more may need additional attention from the company.

Cluster 1 also deserves attention because its churn rate is 24.66%, which is relatively close to the overall churn rate of 26.54%.

Cluster 2 has the lowest churn rate of 5.01%. These customers have longer tenure and lower monthly spending, suggesting that they are a relatively stable customer group.

Cluster 4 consists of long-tenure, high-spending customers and has a churn rate of 15.40%.

Overall, the clustering results help us understand that different customer groups have different levels of churn risk.

## 9. Business Recommendations

Based on the classification and clustering results, several actions could help the company improve customer retention.

1. **Give more attention to Cluster 3:** Since this group has the highest churn rate of 48.24%, the company should prioritize retention activities for these customers.

2. **Improve the experience of new customers:** The company could provide better onboarding, customer support, and early engagement activities to build stronger relationships with new customers.

3. **Monitor Cluster 1:** Customers in this group also show a noticeable churn rate. Suitable offers and improvements to their service experience may help retain them.

4. **Maintain relationships with long-term customers:** The company should continue providing good service and loyalty benefits to customers in Clusters 2 and 4.

5. **Use Logistic Regression to identify potential churners:** Since Logistic Regression achieved the strongest overall classification results, it could be considered as the main model for identifying customers who may leave.

6. **Consider using the optimized threshold:** The 0.35 threshold may be useful when the company wants to identify more potential churners. However, the cost of additional false positive predictions should also be considered.

These recommendations are based on the evaluation findings. The company should monitor the results of any retention activities to understand whether they are effective.

## 10. Limitations

Although the evaluation provided useful findings, there are some limitations to consider.

- The classification models were evaluated using one existing testing dataset.
- The dataset represents a particular telecommunications customer dataset and may not represent every telecom company.
- The dataset contains more non-churning customers than churning customers, which creates class imbalance.
- A lower classification threshold can identify more churners, but it can also produce more false positive predictions.
- K-Means clustering helps identify customer groups, but it does not directly predict whether an individual customer will churn.
- The relationships identified by the models do not prove that particular customer characteristics cause churn.
- Customer behaviour may change over time, so the models should be checked and evaluated regularly.

## 11. Conclusion and Final Model Selection

After comparing the three classification models, Logistic Regression was identified as the best overall model based on the evaluation results.

It achieved the highest accuracy of 0.8060, F1-score of 0.5931, balanced accuracy of 0.7189, ROC-AUC of 0.8441, and PR-AUC of 0.6666.

Random Forest achieved the highest precision and specificity, so it may also be useful when the company wants to reduce false positive churn predictions.

The optimized Logistic Regression threshold of 0.35 improved recall to 0.7158 and F1-score to 0.6388. This could be a better option when the company wants to identify more customers who may leave, although it comes with a reduction in precision and specificity.

The K-Means results also highlighted Cluster 3, short-tenure high-spending customers, as the highest-risk segment, with a churn rate of 48.24%.

Overall, this evaluation shows that Logistic Regression can help identify potential churners, while K-Means clustering provides a better understanding of different customer groups. Using both findings can help a telecommunications company plan more targeted retention activities and make better decisions to reduce customer churn.