# ==========================================
# Section 1: Project Header
# PUSL2076 Group Assessment
# Member 3 - Machine Learning Model Development
# ==========================================

# ==========================================
# Section 2: Load Packages
# ==========================================
library(caret)
library(dplyr)
library(ggplot2)
library(rpart)
library(rpart.plot)
library(randomForest)
library(pROC)

# Verify working directory
stopifnot(file.exists("Dataset/Training_Data.rds"))
stopifnot(file.exists("Dataset/Testing_Data.rds"))

dir.create("Models", showWarnings = FALSE)
dir.create("Outputs", showWarnings = FALSE)

# ==========================================
# Section 3: Import Training and Testing Data
# ==========================================
training_data <- readRDS("Dataset/Training_Data.rds")
testing_data  <- readRDS("Dataset/Testing_Data.rds")

cat("Training dimensions:", dim(training_data), "\n")
cat("Testing dimensions:", dim(testing_data), "\n")

str(training_data)
summary(training_data)

# ==========================================
# Section 4: Prepare Target Variable
# ==========================================
# Set "Yes" as the positive class (first level) for caret ROC calculation
training_data$Churn <- factor(training_data$Churn, levels = c("Yes", "No"))
testing_data$Churn  <- factor(testing_data$Churn, levels = c("Yes", "No"))

stopifnot(!any(is.na(training_data$Churn)))
stopifnot(!any(is.na(testing_data$Churn)))

print(levels(training_data$Churn))

# ==========================================
# Section 5: Check Predictor Compatibility
# ==========================================
predictor_names <- setdiff(names(training_data), "Churn")

for (column in predictor_names) {
  if (is.factor(training_data[[column]])) {
    testing_data[[column]] <- factor(
      testing_data[[column]],
      levels = levels(training_data[[column]])
    )
  }
}

cat("\nMissing values in training_data:\n")
print(colSums(is.na(training_data)))

cat("\nMissing values in testing_data:\n")
print(colSums(is.na(testing_data)))

# ==========================================
# Section 6: Configure Cross-Validation
# ==========================================
set.seed(42)

control <- trainControl(
  method = "repeatedcv",
  number = 5,
  repeats = 2,
  classProbs = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

# ==========================================
# Section 7: Model 1 - Logistic Regression
# ==========================================
set.seed(42)

logistic_model <- train(
  Churn ~ .,
  data = training_data,
  method = "glm",
  family = binomial(),
  metric = "ROC",
  trControl = control,
  preProcess = c("center", "scale")
)

print(logistic_model)

# ==========================================
# Section 8: Model 2 - Decision Tree
# ==========================================
set.seed(42)

decision_tree_model <- train(
  Churn ~ .,
  data = training_data,
  method = "rpart",
  metric = "ROC",
  trControl = control,
  tuneLength = 10
)

print(decision_tree_model)

# Plot in RStudio Plots pane
rpart.plot(
  decision_tree_model$finalModel,
  type = 2,
  extra = 104,
  fallen.leaves = TRUE,
  main = "Telecom Customer Churn Decision Tree"
)

# Save Decision Tree visual
png("Outputs/Decision_Tree.png", width = 1200, height = 900)
rpart.plot(
  decision_tree_model$finalModel,
  type = 2,
  extra = 104,
  fallen.leaves = TRUE,
  main = "Telecom Customer Churn Decision Tree"
)
dev.off()

# ==========================================
# Section 9: Model 3 - Random Forest
# ==========================================
set.seed(42)

random_forest_model <- train(
  Churn ~ .,
  data = training_data,
  method = "rf",
  metric = "ROC",
  trControl = control,
  tuneLength = 5,
  ntree = 500,
  importance = TRUE
)

print(random_forest_model)

# ==========================================
# Section 10: Model Tuning Summaries
# ==========================================
cat("\n--- Cross-Validation Results (Training Set Only) ---\n")
print(logistic_model$results)
print(decision_tree_model$results)
print(random_forest_model$results)

cat("\n--- Best Tuning Parameters ---\n")
print(logistic_model$bestTune)
print(decision_tree_model$bestTune)
print(random_forest_model$bestTune)

# ==========================================
# Section 11: Feature Importance
# ==========================================
importance_values <- varImp(random_forest_model, scale = TRUE)
print(importance_values)

imp_plot <- plot(
  importance_values,
  top = 15,
  main = "Random Forest - Feature Importance"
)
print(imp_plot)

# Save Feature Importance visual (print() is required for lattice plots)
png("Outputs/Random_Forest_Feature_Importance.png", width = 1200, height = 900)
print(imp_plot)
dev.off()

# ==========================================
# Section 12: Save Trained Models
# ==========================================
saveRDS(logistic_model, "Models/Logistic_Regression.rds")
saveRDS(decision_tree_model, "Models/Decision_Tree.rds")
saveRDS(random_forest_model, "Models/Random_Forest.rds")

# ==========================================
# Section 13: Generate Testing Predictions
# ==========================================
logistic_predictions   <- predict(logistic_model, newdata = testing_data)
logistic_probabilities <- predict(logistic_model, newdata = testing_data, type = "prob")

tree_predictions   <- predict(decision_tree_model, newdata = testing_data)
tree_probabilities <- predict(decision_tree_model, newdata = testing_data, type = "prob")

rf_predictions   <- predict(random_forest_model, newdata = testing_data)
rf_probabilities <- predict(random_forest_model, newdata = testing_data, type = "prob")

# ==========================================
# Section 14: Export Prediction Results
# ==========================================
prediction_results <- data.frame(
  Actual_Churn                    = testing_data$Churn,
  Logistic_Prediction             = logistic_predictions,
  Logistic_Churn_Probability      = logistic_probabilities$Yes,
  Tree_Prediction                 = tree_predictions,
  Tree_Churn_Probability          = tree_probabilities$Yes,
  Random_Forest_Prediction        = rf_predictions,
  Random_Forest_Churn_Probability = rf_probabilities$Yes
)

head(prediction_results)

write.csv(
  prediction_results,
  "Outputs/Model_Predictions.csv",
  row.names = FALSE
)

cat("\nAll Member 3 models, visuals, and predictions exported successfully.\n")