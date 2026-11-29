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
  lwd = 3
)

abline(a = 0, b = 1, lty = 2, col = "gray")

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
logistic_coefficients <- as.data.frame(
  coef(summary(logistic_model$finalModel))
)

logistic_coefficients$Predictor <- rownames(logistic_coefficients)

significant_predictors <- subset(
  logistic_coefficients,
  `Pr(>|z|)` < 0.05
)

print(significant_predictors)

write.csv(
  significant_predictors,
  "Outputs/Logistic_Regression_Significant_Predictors.csv",
  row.names = FALSE
)

# SECTION 9 - Threshold analysis
thresholds <- c(0.50, 0.40, 0.30)

threshold_results <- data.frame()

for (threshold in thresholds) {
  
  threshold_predictions <- factor(
    ifelse(
      logistic_probabilities$Yes >= threshold,
      "Yes",
      "No"
    ),
    levels = levels(testing_data$Churn)
  )
  
  cm <- caret::confusionMatrix(
    data = threshold_predictions,
    reference = testing_data$Churn,
    positive = "Yes"
  )
  
  result <- data.frame(
    Threshold = threshold,
    Accuracy = as.numeric(cm$overall["Accuracy"]),
    Precision = as.numeric(cm$byClass["Pos Pred Value"]),
    Recall = as.numeric(cm$byClass["Sensitivity"]),
    F1_Score = as.numeric(cm$byClass["F1"]),
    Specificity = as.numeric(cm$byClass["Specificity"])
  )
  
  threshold_results <- rbind(threshold_results, result)
}

print(threshold_results)

write.csv(
  threshold_results,
  "Outputs/Logistic_Regression_Threshold_Results.csv",
  row.names = FALSE
)

# SECTION 10 - Model diagnostics
cat("\nModel Converged:",
    logistic_model$finalModel$converged, "\n")

cat("Model Rank:",
    logistic_model$finalModel$rank, "\n")

cat("Missing Coefficients:",
    sum(is.na(coef(logistic_model$finalModel))), "\n")

# SECTION 11 - Validate outputs
output_files <- c(
  "Outputs/Logistic_Regression_ROC.png",
  "Outputs/Logistic_Regression_Results.csv",
  "Outputs/Logistic_Regression_Significant_Predictors.csv",
  "Outputs/Logistic_Regression_Threshold_Results.csv"
)

print(file.exists(output_files))

cat("\nMember 4 Logistic Regression Evaluation Completed!\n")