project_root <- getwd()

cat("Project directory:", project_root, "\n")

required_folders <- c(
  "Dataset",
  "Models",
  "Outputs",
  "Outputs/Clustering",
  "R_Scripts",
  "Report"
)
missing_folders <- required_folders[
  !dir.exists(required_folders)
]

if (length(missing_folders) > 0) {
  stop(
    "Missing project folders: ",
    paste(missing_folders, collapse = ", ")
  )
}

evaluation_folder <- "Outputs/Evaluation"

if (!dir.exists(evaluation_folder)) {
  dir.create(evaluation_folder)
}

cat("Project setup completed successfully.\n")

#load packages and project data

cat("\nLoading packages...\n")

library(ggplot2)
library(pROC)
library(PRROC)
library(dplyr)
library(caret)

cat("Packages loaded successfully.\n")

#load existing prediction data
predictions <- read.csv(
  "Outputs/Model_Predictions.csv"
)

#load existing testing data
testing_data <- readRDS(
  "Dataset/Testing_Data.rds"
)

#load existing clustering results
clustering_metrics <- read.csv(
  "Outputs/Clustering/Clustering_Metrics.csv"
)

cluster_profiles <- read.csv(
  "Outputs/Clustering/Cluster_Profile.csv"
)


#display dataset information
cat("\nPrediction data:", dim(predictions), "\n")

cat("Testing data:", dim(testing_data), "\n")

cat("Clustering metrics:", dim(clustering_metrics), "\n")

cat("Cluster profiles:", dim(cluster_profiles), "\n")

cat("\nData loading completed successfully.\n")

#prepare data for model evaluation
actual_churn <- factor(
  predictions$Actual_Churn,
  levels = c("No", "Yes")
)

logistic_pred <- factor(
  predictions$Logistic_Prediction,
  levels = c("No", "Yes")
)

tree_pred <- factor(
  predictions$Tree_Prediction,
  levels = c("No", "Yes")
)

random_forest_pred <- factor(
  predictions$Random_Forest_Prediction,
  levels = c("No", "Yes")
)
#display prepared data
cat("\nActual churn values:\n")
print(table(actual_churn))

cat("\nLogistic Regression predictions:\n")
print(table(logistic_pred))

cat("\nDecision Tree predictions:\n")
print(table(tree_pred))

cat("\nRandom Forest predictions:\n")
print(table(random_forest_pred))

cat("\nEvaluation data preparation completed.\n")

#logistic regression
logistic_cm <- confusionMatrix(
  logistic_pred,
  actual_churn,
  positive = "Yes"
)

#decision Tree
tree_cm <- confusionMatrix(
  tree_pred,
  actual_churn,
  positive = "Yes"
)

#random Forest
random_forest_cm <- confusionMatrix(
  random_forest_pred,
  actual_churn,
  positive = "Yes"
)

#create model comparison table
model_comparison <- data.frame(
  Model = c(
    "Logistic Regression",
    "Decision Tree",
    "Random Forest"
  ),

  Accuracy = c(
    logistic_cm$overall["Accuracy"],
    tree_cm$overall["Accuracy"],
    random_forest_cm$overall["Accuracy"]
  ),

  Precision = c(
    logistic_cm$byClass["Pos Pred Value"],
    tree_cm$byClass["Pos Pred Value"],
    random_forest_cm$byClass["Pos Pred Value"]
  ),

  Recall = c(
    logistic_cm$byClass["Sensitivity"],
    tree_cm$byClass["Sensitivity"],
    random_forest_cm$byClass["Sensitivity"]
  ),

  Specificity = c(
    logistic_cm$byClass["Specificity"],
    tree_cm$byClass["Specificity"],
    random_forest_cm$byClass["Specificity"]
  ),

  F1_Score = c(
    logistic_cm$byClass["F1"],
    tree_cm$byClass["F1"],
    random_forest_cm$byClass["F1"]
  ),

  Balanced_Accuracy = c(
    logistic_cm$byClass["Balanced Accuracy"],
    tree_cm$byClass["Balanced Accuracy"],
    random_forest_cm$byClass["Balanced Accuracy"]
  )
)

print(model_comparison)

cat("\nClassification evaluation completed.\n")

write.csv(
  model_comparison,
  "Outputs/Evaluation/Model_Comparison.csv",
  row.names = FALSE
)

cat("\nModel comparison results saved successfully.\n")
# Create model performance comparison graph

performance_data <- stack(
  model_comparison[, c(
    "Accuracy",
    "Precision",
    "Recall",
    "Specificity",
    "F1_Score",
    "Balanced_Accuracy"
  )]
)

names(performance_data) <- c("Score", "Metric")

performance_data$Model <- rep(
  model_comparison$Model,
  times = 6
)

performance_plot <- ggplot(
  performance_data,
  aes(x = Metric, y = Score, fill = Model)
) +
  geom_col(
    position = position_dodge(width = 0.9),
    width = 0.8
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    labels = scales::percent_format(accuracy = 1)
  ) +
  scale_fill_manual(
    values = c(
      "Logistic Regression" = "#2563EB",
      "Decision Tree" = "#F59E0B",
      "Random Forest" = "#16A34A"
    )
  ) +
  labs(
    title = "Classification Model Performance Comparison",
    subtitle = "Evaluation using the held-out testing dataset",
    x = "Evaluation Metric",
    y = "Performance",
    fill = "Model"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 30, hjust = 1),
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

ggsave(
  "Outputs/Evaluation/Model_Performance_Comparison.png",
  plot = performance_plot,
  width = 12,
  height = 7,
  dpi = 300
)

cat("\nModel performance comparison graph saved successfully.\n")
#calculate ROC for each model
logistic_roc <- roc(
  actual_churn,
  predictions$Logistic_Churn_Probability,
  levels = c("No", "Yes"),
  direction = "<",
  quiet = TRUE
)

tree_roc <- roc(
  actual_churn,
  predictions$Tree_Churn_Probability,
  levels = c("No", "Yes"),
  direction = "<",
  quiet = TRUE
)

random_forest_roc <- roc(
  actual_churn,
  predictions$Random_Forest_Churn_Probability,
  levels = c("No", "Yes"),
  direction = "<",
  quiet = TRUE
)
#display AUC values
auc_results <- data.frame(
  Model = c(
    "Logistic Regression",
    "Decision Tree",
    "Random Forest"
  ),
  AUC = c(
    as.numeric(auc(logistic_roc)),
    as.numeric(auc(tree_roc)),
    as.numeric(auc(random_forest_roc))
  )
)

print(auc_results)

cat("\nROC and AUC evaluation completed.\n")

#creating combined ROC curve
plot(
  logistic_roc,
  col = "blue",
  lwd = 2,
  main = "ROC Curve Comparison"
)

plot(
  tree_roc,
  col = "red",
  lwd = 2,
  add = TRUE
)

plot(
  random_forest_roc,
  col = "green",
  lwd = 2,
  add = TRUE
)

abline(
  a = 1,
  b = -1,
  lty = 2,
  col = "gray"
)

legend(
  "bottomright",
  legend = c(
    paste("Logistic Regression - AUC:", round(auc(logistic_roc), 3)),
    paste("Decision Tree - AUC:", round(auc(tree_roc), 3)),
    paste("Random Forest - AUC:", round(auc(random_forest_roc), 3))
  ),
  col = c("blue", "red", "green"),
  lwd = 2
)

#save graph
png(
  "Outputs/Evaluation/Combined_ROC_Curves.png",
  width = 2400,
  height = 1800,
  res = 300
)

plot(
  logistic_roc,
  col = "blue",
  lwd = 2,
  main = "ROC Curve Comparison"
)

plot(tree_roc, col = "red", lwd = 2, add = TRUE)

plot(random_forest_roc, col = "green", lwd = 2, add = TRUE)

abline(a = 1, b = -1, lty = 2, col = "gray")
legend(
  "bottomright",
  legend = c(
    paste("Logistic Regression - AUC:", round(auc(logistic_roc), 3)),
    paste("Decision Tree - AUC:", round(auc(tree_roc), 3)),
    paste("Random Forest - AUC:", round(auc(random_forest_roc), 3))
  ),
  col = c("blue", "red", "green"),
  lwd = 2
)

dev.off()

cat("\nCombined ROC graph saved successfully.\n")

#precision Recall evaluation

positive_customers <- actual_churn == "Yes"
negative_customers <- actual_churn == "No"

#logistic Regression
logistic_pr <- pr.curve(
  scores.class0 = predictions$Logistic_Churn_Probability[positive_customers],
  scores.class1 = predictions$Logistic_Churn_Probability[negative_customers],
  curve = TRUE
)

#decision Tree
tree_pr <- pr.curve(
  scores.class0 = predictions$Tree_Churn_Probability[positive_customers],
  scores.class1 = predictions$Tree_Churn_Probability[negative_customers],
  curve = TRUE
)

#random Forest
random_forest_pr <- pr.curve(
  scores.class0 = predictions$Random_Forest_Churn_Probability[positive_customers],
  scores.class1 = predictions$Random_Forest_Churn_Probability[negative_customers],
  curve = TRUE
)

#create comparison table
pr_results <- data.frame(
  Model = c(
    "Logistic Regression",
    "Decision Tree",
    "Random Forest"
  ),

  PR_AUC = c(
    logistic_pr$auc.integral,
    tree_pr$auc.integral,
    random_forest_pr$auc.integral
  )
)

print(pr_results)

cat("\nPrecision Recall evaluation completed.\n")

#Precision Recall graph
png(
  "Outputs/Evaluation/Precision_Recall_Comparison.png",
  width = 2400,
  height = 1800,
  res = 300
)

plot(
  logistic_pr$curve[, 1],
  logistic_pr$curve[, 2],
  type = "l",
  col = "blue",
  lwd = 2,
  xlab = "Recall",
  ylab = "Precision",
  main = "Precision-Recall Curve Comparison",
  xlim = c(0, 1),
  ylim = c(0, 1)
)

lines(
  tree_pr$curve[, 1],
  tree_pr$curve[, 2],
  col = "red",
  lwd = 2
)

lines(
  random_forest_pr$curve[, 1],
  random_forest_pr$curve[, 2],
  col = "green",
  lwd = 2
)

legend(
  "topright",
  legend = c(
    paste("Logistic Regression - PR-AUC:", round(logistic_pr$auc.integral, 3)),
    paste("Decision Tree - PR-AUC:", round(tree_pr$auc.integral, 3)),
    paste("Random Forest - PR-AUC:", round(random_forest_pr$auc.integral, 3))
  ),
  col = c("blue", "red", "green"),
  lwd = 2
)

dev.off()

cat("\nPrecision-Recall graph saved successfully.\n")

#save recall metrics
write.csv(
  pr_results,
  "Outputs/Evaluation/Precision_Recall_Metrics.csv",
  row.names = FALSE
)

cat("\nPrecision-Recall metrics saved successfully.\n")

#display clustering metrics
cat("\nK-Means Clustering Metrics:\n")
print(clustering_metrics)

#display customer segment profiles
cat("\nCustomer Segment Profiles:\n")
print(cluster_profiles)

#calculate total customers
total_customers <- sum(cluster_profiles$Customers)

#calculate overall churned customers
total_churned <- sum(cluster_profiles$Churned_Customers)

#calculate overall retained customers
total_retained <- sum(cluster_profiles$Retained_Customers)

#calculate overall churn rate
overall_churn_rate <- (
  total_churned / total_customers
) * 100

cat("\nTotal customers:", total_customers, "\n")
cat("Churned customers:", total_churned, "\n")
cat("Retained customers:", total_retained, "\n")
cat("Overall churn rate:", round(overall_churn_rate, 2), "%\n")

cat("\nClustering evaluation preparation completed.\n")

#save clustering evaluation summary
#find the cluster with the highest churn rate
highest_risk_cluster <- cluster_profiles[
  which.max(cluster_profiles$Churn_Rate),
]

#summary table
clustering_summary <- data.frame(
  Metric = c(
    "Optimal Number of Clusters",
    "Total Customers",
    "Silhouette Score",
    "Explained Variation (%)",
    "Overall Churn Rate (%)",
    "Highest Risk Cluster",
    "Highest Risk Customer Segment",
    "Highest Risk Cluster Churn Rate (%)",
    "Highest Risk Cluster Customers"
  ),

  Value = c(
    clustering_metrics$Optimal_K,
    total_customers,
    clustering_metrics$Silhouette_Score,
    clustering_metrics$Explained_Variation_Percentage,
    round(overall_churn_rate, 2),
    highest_risk_cluster$Cluster,
    highest_risk_cluster$Segment,
    round(highest_risk_cluster$Churn_Rate, 2),
    highest_risk_cluster$Customers
  )
)
#save the summary
write.csv(
  clustering_summary,
  "Outputs/Evaluation/Clustering_Evaluation_Summary.csv",
  row.names = FALSE
)
#display and confirm
print(clustering_summary)
cat(
  "\nClustering summary saved:",
  file.exists("Outputs/Evaluation/Clustering_Evaluation_Summary.csv"),
  "\n")

#customer retention priorities graph
retention_plot <- ggplot(
  cluster_profiles,
  aes(
    x = Segment,
    y = Churn_Rate,
    fill = Retention_Priority
  )
) +
  geom_col(width = 0.7) +
  geom_text(
    aes(label = paste0(round(Churn_Rate, 2), "%")),
    hjust = -0.15
  ) +
  coord_flip() +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Customer Segment Retention Priorities",
    x = "Customer Segment",
    y = "Churn Rate (%)",
    fill = "Retention Priority"
  ) +
  theme_minimal()

#display the graph
print(retention_plot)

#save the graph
ggsave(
  "Outputs/Evaluation/Customer_Segment_Retention_Priorities.png",
  plot = retention_plot,
  width = 10,
  height = 7,
  dpi = 300
)

cat(
  "\nRetention priorities graph saved:",
  file.exists("Outputs/Evaluation/Customer_Segment_Retention_Priorities.png"),
  "\n"
)

#confusion matrix comparison graph
#calculate confusion matrices
logistic_cm <- confusionMatrix(
  logistic_pred,
  actual_churn,
  positive = "Yes"
)

tree_cm <- confusionMatrix(
  tree_pred,
  actual_churn,
  positive = "Yes"
)

random_forest_cm <- confusionMatrix(
  random_forest_pred,
  actual_churn,
  positive = "Yes"
)

#confusion matrix data
confusion_data <- data.frame(
  Model = rep(
    c("Logistic Regression", "Decision Tree", "Random Forest"),
    each = 4
  ),
  Prediction = rep(
    c("True Negative", "False Positive",
      "False Negative", "True Positive"),
    times = 3
  ),
  Count = c(
    as.numeric(logistic_cm$table["No", "No"]),
    as.numeric(logistic_cm$table["Yes", "No"]),
    as.numeric(logistic_cm$table["No", "Yes"]),
    as.numeric(logistic_cm$table["Yes", "Yes"]),

    as.numeric(tree_cm$table["No", "No"]),
    as.numeric(tree_cm$table["Yes", "No"]),
    as.numeric(tree_cm$table["No", "Yes"]),
    as.numeric(tree_cm$table["Yes", "Yes"]),

    as.numeric(random_forest_cm$table["No", "No"]),
    as.numeric(random_forest_cm$table["Yes", "No"]),
    as.numeric(random_forest_cm$table["No", "Yes"]),
    as.numeric(random_forest_cm$table["Yes", "Yes"])
  )
)

#create graph
confusion_plot <- ggplot(
  confusion_data,
  aes(x = Prediction, y = Model, fill = Count)
) +
  geom_tile(color = "white") +
  geom_text(aes(label = Count), size = 5) +
  labs(
    title = "Confusion Matrix Comparison",
    x = "Prediction Result",
    y = "Classification Model",
    fill = "Customers"
  ) +
  theme_minimal()

#display graph
print(confusion_plot)

#save graph
ggsave(
  "Outputs/Evaluation/Confusion_Matrix_Comparison.png",
  plot = confusion_plot,
  width = 10,
  height = 5,
  dpi = 300
)

cat(
  "\nConfusion matrix graph saved:",
  file.exists("Outputs/Evaluation/Confusion_Matrix_Comparison.png"),
  "\n"
)

#create logistic threshold comparison
#default Logistic Regression results
default_logistic <- model_comparison[
  model_comparison$Model == "Logistic Regression",
]

#optimized logistic regression results
# Load Member 4's optimized Logistic Regression results
threshold_results <- read.csv(
  "Outputs/Logistic_Regression_Optimized_Results.csv"
)

# Validate the optimized threshold results
stopifnot(
  nrow(threshold_results) == 1,
  all(c(
    "Threshold", "Accuracy", "Precision",
    "Recall", "F1_Score", "Specificity",
    "Balanced_Accuracy", "AUC"
  ) %in% names(threshold_results)),
  isTRUE(all.equal(threshold_results$Threshold[1], 0.35)),
  !anyNA(threshold_results)
)

optimized_logistic_results <- threshold_results

cat("\nOptimized Logistic Regression results loaded successfully.\n")

#creating comparison table
threshold_comparison <- data.frame(
  Threshold = c(0.50, 0.35),
  Accuracy = c(
    default_logistic$Accuracy,
    optimized_logistic_results$Accuracy[1]
  ),
  Precision = c(
    default_logistic$Precision,
    optimized_logistic_results$Precision[1]
  ),
  Recall = c(
    default_logistic$Recall,
    optimized_logistic_results$Recall[1]
  ),
  F1_Score = c(
    default_logistic$F1_Score,
    optimized_logistic_results$F1_Score[1]
  ),
  Specificity = c(
    default_logistic$Specificity,
    optimized_logistic_results$Specificity[1]
  ),
  Balanced_Accuracy = c(
    default_logistic$Balanced_Accuracy,
    optimized_logistic_results$Balanced_Accuracy[1]
  ),
  AUC = c(
    auc_results$AUC[
      auc_results$Model == "Logistic Regression"
    ],
    optimized_logistic_results$AUC[1]
  )
)

#display comparison
print(threshold_comparison)

#save CSV
write.csv(
  threshold_comparison,
  "Outputs/Evaluation/Logistic_Threshold_Comparison.csv",
  row.names = FALSE
)

cat(
  "\nThreshold comparison saved:",
  file.exists("Outputs/Evaluation/Logistic_Threshold_Comparison.csv"),
  "\n"
)

#final model selection summary

#combine default model results
final_model_summary <- merge(
  model_comparison,
  auc_results,
  by = "Model"
)

final_model_summary <- merge(
  final_model_summary,
  pr_results,
  by = "Model"
)

#add default threshold information
final_model_summary$Threshold <- "Default (0.50)"

#create optimized logistic regression
optimized_logistic <- data.frame(
  Model = "Logistic Regression (Optimized)",
  Accuracy = threshold_results$Accuracy[1],
  Precision = threshold_results$Precision[1],
  Recall = threshold_results$Recall[1],
  Specificity = threshold_results$Specificity[1],
  F1_Score = threshold_results$F1_Score[1],
  Balanced_Accuracy = threshold_results$Balanced_Accuracy[1],
  AUC = threshold_results$AUC[1],
  PR_AUC = pr_results$PR_AUC[
    pr_results$Model == "Logistic Regression"
  ],
  Threshold = "0.35 (CV-selected)"
)

#add optimized results
final_model_summary <- rbind(
  final_model_summary,
  optimized_logistic
)

#arrange columns
final_model_summary <- final_model_summary[
  ,
  c(
    "Model",
    "Threshold",
    "Accuracy",
    "Precision",
    "Recall",
    "Specificity",
    "F1_Score",
    "Balanced_Accuracy",
    "AUC",
    "PR_AUC"
  )
]

#display results
print(final_model_summary)

#final model selection
write.csv(
  final_model_summary,
  "Outputs/Evaluation/Final_Model_Selection.csv",
  row.names = FALSE
)

cat(
  "\nFinal model selection saved:",
  file.exists("Outputs/Evaluation/Final_Model_Selection.csv"),
  "\n"
)

#check required output files
required_files <- c(
  "Outputs/Evaluation/Model_Comparison.csv",
  "Outputs/Evaluation/Model_Performance_Comparison.png",
  "Outputs/Evaluation/Combined_ROC_Curves.png",
  "Outputs/Evaluation/Confusion_Matrix_Comparison.png",
  "Outputs/Evaluation/Logistic_Threshold_Comparison.csv",
  "Outputs/Evaluation/Precision_Recall_Comparison.png",
  "Outputs/Evaluation/Precision_Recall_Metrics.csv",
  "Outputs/Evaluation/Clustering_Evaluation_Summary.csv",
  "Outputs/Evaluation/Customer_Segment_Retention_Priorities.png",
  "Outputs/Evaluation/Final_Model_Selection.csv"
)

#create quality checks
quality_checks <- data.frame(
  Check = c(
    "Prediction data has 1407 rows",
    "Testing data has 1407 rows",
    "Actual churn values match testing data",
    "No missing prediction values",
    "Prediction probabilities are between 0 and 1",
    "Three classification models evaluated",
    "Four final model selection results available",
    "Three PR-AUC results available",
    "Cluster customer total equals 7043",
    "All required evaluation files exist"
  ),

  Passed = c(
    nrow(predictions) == 1407,
    nrow(testing_data) == 1407,
    all(
      as.character(testing_data$Churn) ==
        as.character(predictions$Actual_Churn)
    ),
    all(!is.na(predictions)),
    all(
      unlist(predictions[
        c(
          "Logistic_Churn_Probability",
          "Tree_Churn_Probability",
          "Random_Forest_Churn_Probability"
        )
      ]) >= 0 &
        unlist(predictions[
          c(
            "Logistic_Churn_Probability",
            "Tree_Churn_Probability",
            "Random_Forest_Churn_Probability"
          )
        ]) <= 1
    ),
    nrow(model_comparison) == 3,
    nrow(final_model_summary) == 4,
    nrow(pr_results) == 3,
    sum(cluster_profiles$Customers) == 7043,
    all(file.exists(required_files))
  )
)
# Treat missing validation results as failures
quality_checks$Passed[is.na(quality_checks$Passed)] <- FALSE

#PASS or FAIL status
quality_checks$Status <- ifelse(
  quality_checks$Passed,
  "PASS",
  "FAIL"
)

#display results
print(quality_checks)

#quality checks
write.csv(
  quality_checks,
  "Outputs/Evaluation/Evaluation_Quality_Checks.csv",
  row.names = FALSE
)
cat(
  "\nQuality checks saved:",
  file.exists("Outputs/Evaluation/Evaluation_Quality_Checks.csv"),
  "\n"
)
cat(
  "\nTotal passed:",
  sum(quality_checks$Passed),
  "out of",
  nrow(quality_checks),
  "\n"
)

#verify final evaluation files
evaluation_files <- list.files(
  "Outputs/Evaluation"
)

cat("\nFinal Evaluation Files:\n")

print(evaluation_files)

cat(
  "\nTotal files:",
  length(evaluation_files),
  "\n"
)

cat(
  "\nRequired files check:",
  all(file.exists(required_files)),
  "\n"
)

# Final validation of all evaluation outputs

all_required_files <- c(
  required_files,
  "Outputs/Evaluation/Evaluation_Quality_Checks.csv"
)

stopifnot(length(all_required_files) == 11)

if (!isTRUE(all(quality_checks$Passed))) {
  stop("Evaluation failed: One or more quality checks failed.")
}

if (!all(file.exists(all_required_files))) {
  stop("Evaluation failed: Required output files are missing.")
}

if (!isTRUE(all(file.info(all_required_files)$size > 0))) {
  stop("Evaluation failed: One or more output files are empty.")
}

cat("\n========================================\n")
cat("ALL FINAL EVALUATION QUALITY CHECKS PASSED\n")
cat("All 11 required evaluation files verified.\n")
cat("FINAL MODEL EVALUATION COMPLETED SUCCESSFULLY\n")
cat("========================================\n")