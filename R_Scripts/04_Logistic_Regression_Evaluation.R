# ============================================================
# MEMBER 4 - LOGISTIC REGRESSION EVALUATION
# Telecom Customer Churn Prediction
# ============================================================

# SECTION 1 - Load packages
library(caret)
library(pROC)

# SECTION 2 - Load saved model and testing data
logistic_model <- readRDS("Models/Logistic_Regression.rds")
testing_data <- readRDS("Dataset/Testing_Data.rds")

# SECTION 3 - Generate predictions
logistic_predictions <- predict(
  logistic_model,
  newdata = testing_data
)
# Match prediction factor levels with actual churn levels
logistic_predictions <- factor(
  as.character(logistic_predictions),
  levels = levels(testing_data$Churn)
)
logistic_probabilities <- predict(
  logistic_model,
  newdata = testing_data,
  type = "prob"
)

# SECTION 4 - Confusion matrix
logistic_cm <- caret::confusionMatrix(
  data = logistic_predictions,
  reference = testing_data$Churn,
  positive = "Yes"
)

print(logistic_cm)

# SECTION 5 - ROC curve and AUC
logistic_roc <- pROC::roc(
  response = testing_data$Churn,
  predictor = logistic_probabilities$Yes,
  levels = c("No", "Yes"),
  direction = "<",
  quiet = TRUE
)

logistic_auc <- pROC::auc(logistic_roc)

print(logistic_auc)

# SECTION 6 - Save ROC curve

# Generate corrected ROC curve

png(
  "Outputs/Logistic_Regression_ROC.png",
  width = 1200,
  height = 900,
  res = 150
)

plot(
  logistic_roc,
  main = "ROC Curve - Logistic Regression",
  col = "blue",
  lwd = 3,
  legacy.axes = TRUE,
  xlab = "False Positive Rate (1 - Specificity)",
  ylab = "True Positive Rate (Sensitivity)",
  print.auc = TRUE,
  print.auc.cex = 1.2,
  identity = TRUE,
  identity.col = "gray",
  identity.lty = 2
)

dev.off()

# SECTION 7 - Evaluation results
logistic_results <- data.frame(
  Model = "Logistic Regression",
  Accuracy = as.numeric(logistic_cm$overall["Accuracy"]),
  Sensitivity = as.numeric(logistic_cm$byClass["Sensitivity"]),
  Specificity = as.numeric(logistic_cm$byClass["Specificity"]),
  Precision = as.numeric(logistic_cm$byClass["Pos Pred Value"]),
  F1_Score = as.numeric(logistic_cm$byClass["F1"]),
  Balanced_Accuracy = as.numeric(
    logistic_cm$byClass["Balanced Accuracy"]
  ),
  AUC = as.numeric(logistic_auc)
)

print(logistic_results)

write.csv(
  logistic_results,
  "Outputs/Logistic_Regression_Results.csv",
  row.names = FALSE
)

# SECTION 8 - Significant predictors
# Extract model coefficients
logistic_coefficients <- as.data.frame(
  coef(summary(logistic_model$finalModel))
)

logistic_coefficients$Predictor <-
  rownames(logistic_coefficients)

# Verify outcome coding
training_data <- readRDS("Dataset/Training_Data.rds")

coding_table <- table(
  training_data$Churn,
  logistic_model$finalModel$y
)

stopifnot(
  all(c("0", "1") %in% colnames(coding_table)),
  sum(coding_table[, "1"] > 0) == 1,
  sum(coding_table[, "0"] > 0) == 1
)

event_class <- rownames(coding_table)[
  which.max(coding_table[, "1"])
]

# Convert coefficients to represent churn
direction <- ifelse(event_class == "Yes", 1, -1)

logistic_coefficients$Churn_Coefficient <-
  direction * logistic_coefficients$Estimate

# Calculate odds ratios
logistic_coefficients$Odds_Ratio <-
  exp(logistic_coefficients$Churn_Coefficient)

# Calculate 95% Wald confidence intervals
logistic_coefficients$CI_Lower <- exp(
  logistic_coefficients$Churn_Coefficient -
    1.96 * logistic_coefficients$`Std. Error`
)

logistic_coefficients$CI_Upper <- exp(
  logistic_coefficients$Churn_Coefficient +
    1.96 * logistic_coefficients$`Std. Error`
)

# Interpret direction of association
logistic_coefficients$Interpretation <- ifelse(
  logistic_coefficients$Odds_Ratio > 1,
  "Higher churn odds",
  ifelse(
    logistic_coefficients$Odds_Ratio < 1,
    "Lower churn odds",
    "No change in churn odds"
  )
)

# Select statistically significant predictors
significant_predictors <- subset(
  logistic_coefficients,
  `Pr(>|z|)` < 0.05 &
    Predictor != "(Intercept)"
)

# Sort by statistical significance
significant_predictors <- significant_predictors[
  order(significant_predictors$`Pr(>|z|)`),
]

print(significant_predictors)

# Export all coefficients
write.csv(
  logistic_coefficients,
  "Outputs/Logistic_Regression_All_Coefficients.csv",
  row.names = FALSE
)

# Export significant predictors
write.csv(
  significant_predictors,
  "Outputs/Logistic_Regression_Significant_Predictors.csv",
  row.names = FALSE
)
# SECTION 9 - Threshold analysis
# SECTION - Cross-Validation Threshold Analysis

# Use saved out-of-fold training predictions
cv_predictions <- logistic_model$pred

# Define candidate classification thresholds
thresholds <- seq(0.10, 0.90, by = 0.05)

threshold_results <- data.frame()

# Evaluate each threshold using CV predictions
for (threshold in thresholds) {
  
  predicted_class <- factor(
    ifelse(cv_predictions$Yes >= threshold,
           "Yes", "No"),
    levels = levels(cv_predictions$obs)
  )
  
  cm <- caret::confusionMatrix(
    data = predicted_class,
    reference = cv_predictions$obs,
    positive = "Yes"
  )
  
  result <- data.frame(
    Threshold = threshold,
    Accuracy = as.numeric(cm$overall["Accuracy"]),
    Precision = as.numeric(cm$byClass["Pos Pred Value"]),
    Recall = as.numeric(cm$byClass["Sensitivity"]),
    F1_Score = as.numeric(cm$byClass["F1"]),
    Specificity = as.numeric(cm$byClass["Specificity"]),
    Balanced_Accuracy = as.numeric(
      cm$byClass["Balanced Accuracy"]
    )
  )
  
  threshold_results <- rbind(
    threshold_results,
    result
  )
}

# Select the threshold with the highest F1 score
best_threshold <- threshold_results$Threshold[
  which.max(threshold_results$F1_Score)
]

# Display threshold results
print(threshold_results)

cat("Optimal CV threshold:", best_threshold, "\n")

# Export cross-validation threshold results
write.csv(
  threshold_results,
  "Outputs/Logistic_Regression_Threshold_Results.csv",
  row.names = FALSE
)
# Evaluate the selected threshold on testing data

optimized_predictions <- factor(
  ifelse(
    logistic_probabilities$Yes >= best_threshold,
    "Yes", "No"
  ),
  levels = levels(testing_data$Churn)
)

optimized_cm <- caret::confusionMatrix(
  data = optimized_predictions,
  reference = testing_data$Churn,
  positive = "Yes"
)

print(optimized_cm)

optimized_results <- data.frame(
  Model = "Logistic Regression",
  Threshold = best_threshold,
  Accuracy = as.numeric(
    optimized_cm$overall["Accuracy"]
  ),
  Precision = as.numeric(
    optimized_cm$byClass["Pos Pred Value"]
  ),
  Recall = as.numeric(
    optimized_cm$byClass["Sensitivity"]
  ),
  F1_Score = as.numeric(
    optimized_cm$byClass["F1"]
  ),
  Specificity = as.numeric(
    optimized_cm$byClass["Specificity"]
  ),
  Balanced_Accuracy = as.numeric(
    optimized_cm$byClass["Balanced Accuracy"]
  ),
  AUC = as.numeric(logistic_auc)
)

print(optimized_results)

write.csv(
  optimized_results,
  "Outputs/Logistic_Regression_Optimized_Results.csv",
  row.names = FALSE
)
# SECTION 10 - Model diagnostics
cat("\nModel Converged:",
    logistic_model$finalModel$converged, "\n")

cat("Model Rank:",
    logistic_model$finalModel$rank, "\n")

cat("Missing Coefficients:",
    sum(is.na(coef(logistic_model$finalModel))), "\n")

# SECTION 11 - Output Validation

# Validate testing predictions
stopifnot(
  length(logistic_predictions) == nrow(testing_data),
  nrow(logistic_probabilities) == nrow(testing_data),
  sum(is.na(logistic_predictions)) == 0,
  sum(is.na(logistic_probabilities$Yes)) == 0,
  all(logistic_probabilities$Yes >= 0),
  all(logistic_probabilities$Yes <= 1)
)

# Validate probability totals
stopifnot(
  all(abs(rowSums(logistic_probabilities) - 1) < 1e-8)
)

# Validate model convergence
stopifnot(
  logistic_model$finalModel$converged,
  all(is.finite(coef(logistic_model$finalModel)))
)

# Validate optimized predictions
stopifnot(
  length(optimized_predictions) == nrow(testing_data),
  sum(is.na(optimized_predictions)) == 0
)

# Validate selected threshold
stopifnot(
  length(best_threshold) == 1,
  best_threshold %in% thresholds
)

# Validate generated output files
required_outputs <- c(
  "Outputs/Logistic_Regression_Results.csv",
  "Outputs/Logistic_Regression_ROC.png",
  "Outputs/Logistic_Regression_All_Coefficients.csv",
  "Outputs/Logistic_Regression_Significant_Predictors.csv",
  "Outputs/Logistic_Regression_Threshold_Results.csv",
  "Outputs/Logistic_Regression_Optimized_Results.csv"
)

stopifnot(all(file.exists(required_outputs)))

cat("\nAll validation checks passed successfully.\n")

# SECTION 11 - Validate outputs
output_files <- c(
  "Outputs/Logistic_Regression_ROC.png",
  "Outputs/Logistic_Regression_Results.csv",
  "Outputs/Logistic_Regression_Significant_Predictors.csv",
  "Outputs/Logistic_Regression_Threshold_Results.csv"
)

print(file.exists(output_files))

cat("\nMember 4 Logistic Regression Evaluation Completed!\n")
