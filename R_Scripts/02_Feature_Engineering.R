

getwd()
file.exists("Dataset/Cleaned_Data.csv")
list.files("R_Scripts")
# PUSL2076 - Telecom Customer Churn Prediction
# Member 2 - Feature Engineering

library(dplyr)
library(caret)

# Import cleaned dataset
data <- read.csv(
  "Dataset/Cleaned_Data.csv",
  stringsAsFactors = FALSE
)

# Check dataset
dim(data)
names(data)

# Remove customer ID
data <- data %>% select(-customerID)

# Convert categorical variables
categorical_columns <- c(
  "gender", "SeniorCitizen", "Partner",
  "Dependents", "PhoneService", "MultipleLines",
  "InternetService", "OnlineSecurity",
  "OnlineBackup", "DeviceProtection",
  "TechSupport", "StreamingTV", "StreamingMovies",
  "Contract", "PaperlessBilling", "PaymentMethod"
)

data[categorical_columns] <- lapply(
  data[categorical_columns], factor
)

data$Churn <- factor(data$Churn, levels = c("No", "Yes"))

# Feature 1: TenureGroup
data$TenureGroup <- cut(
  data$tenure,
  breaks = c(-Inf, 12, 24, 48, Inf),
  labels = c("0-12 Months", "13-24 Months",
             "25-48 Months", "49+ Months")
)

# Feature 2: TotalServices
service_columns <- c(
  "PhoneService", "MultipleLines", "OnlineSecurity",
  "OnlineBackup", "DeviceProtection", "TechSupport",
  "StreamingTV", "StreamingMovies"
)

data$TotalServices <- rowSums(
  data[service_columns] == "Yes"
) + as.integer(data$InternetService != "No")

# Feature 3: AutomaticPayment
data$AutomaticPayment <- factor(
  ifelse(
    data$PaymentMethod %in% c(
      "Bank transfer (automatic)",
      "Credit card (automatic)"
    ),
    "Yes", "No"
  )
)

# Feature 4: FamilyStatus
data$FamilyStatus <- factor(
  case_when(
    data$Partner == "No" & data$Dependents == "No" ~
      "No Partner or Dependents",
    data$Partner == "Yes" & data$Dependents == "No" ~
      "Partner Only",
    data$Partner == "No" & data$Dependents == "Yes" ~
      "Dependents Only",
    data$Partner == "Yes" & data$Dependents == "Yes" ~
      "Partner and Dependents",
    TRUE ~ NA_character_
  )
)

# Validate engineered features
print(dim(data))
print(summary(data))
print(table(data$TenureGroup))
print(table(data$TotalServices))
print(table(data$AutomaticPayment))
print(table(data$FamilyStatus))

# Stratified 80:20 split
set.seed(42)

train_index <- createDataPartition(
  data$Churn,
  p = 0.80,
  list = FALSE
)

training_data <- data[train_index, ]
testing_data <- data[-train_index, ]

# Check dimensions
print(dim(training_data))
print(dim(testing_data))

# Export CSV files
write.csv(data, "Dataset/Engineered_Data.csv", row.names = FALSE)
write.csv(training_data, "Dataset/Training_Data.csv", row.names = FALSE)
write.csv(testing_data, "Dataset/Testing_Data.csv", row.names = FALSE)

# Export RDS files
saveRDS(training_data, "Dataset/Training_Data.rds")
saveRDS(testing_data, "Dataset/Testing_Data.rds")

print("FEATURE ENGINEERING COMPLETED!")
categorical_columns <- c(
  "gender", "SeniorCitizen", "Partner", "Dependents",
  "PhoneService", "MultipleLines", "InternetService",
  "OnlineSecurity", "OnlineBackup", "DeviceProtection",
  "TechSupport", "StreamingTV", "StreamingMovies",
  "Contract", "PaperlessBilling", "PaymentMethod"
)

data[categorical_columns] <- lapply(
  data[categorical_columns],
  factor
)

data$Churn <- factor(data$Churn, levels = c("No", "Yes"))
# Feature 1: TenureGroup

data$TenureGroup <- cut(
  data$tenure,
  breaks = c(-Inf, 12, 24, 48, Inf),
  labels = c(
    "0-12 Months",
    "13-24 Months",
    "25-48 Months",
    "49+ Months"
  )
)

# Check output

table(data$TenureGroup)
# Feature 2: TotalServices

service_columns <- c(
  "PhoneService",
  "MultipleLines",
  "OnlineSecurity",
  "OnlineBackup",
  "DeviceProtection",
  "TechSupport",
  "StreamingTV",
  "StreamingMovies"
)

data$TotalServices <- rowSums(
  data[service_columns] == "Yes"
) + as.integer(data$InternetService != "No")

# Check output

summary(data$TotalServices)

table(data$TotalServices)
# Feature 3: AutomaticPayment

data$AutomaticPayment <- ifelse(
  data$PaymentMethod %in% c(
    "Bank transfer (automatic)",
    "Credit card (automatic)"
  ),
  "Yes",
  "No"
)

data$AutomaticPayment <- factor(
  data$AutomaticPayment,
  levels = c("No", "Yes")
)

# Check output

table(data$AutomaticPayment)
# Feature 4: FamilyStatus

library(dplyr)

data$FamilyStatus <- case_when(
  data$Partner == "No" &
    data$Dependents == "No" ~
    "No Partner or Dependents",
  
  data$Partner == "Yes" &
    data$Dependents == "No" ~
    "Partner Only",
  
  data$Partner == "No" &
    data$Dependents == "Yes" ~
    "Dependents Only",
  
  data$Partner == "Yes" &
    data$Dependents == "Yes" ~
    "Partner and Dependents",
  
  TRUE ~ NA_character_
)

data$FamilyStatus <- factor(data$FamilyStatus)

# Check output

table(data$FamilyStatus)
# Feature Validation

# Check dataset dimensions

dim(data)

# Check column names

names(data)

# Check new features

summary(data[c(
  "TenureGroup",
  "TotalServices",
  "AutomaticPayment",
  "FamilyStatus"
)])

# Check missing values

colSums(is.na(data))

# Check data types

sapply(
  data[c(
    "TenureGroup",
    "TotalServices",
    "AutomaticPayment",
    "FamilyStatus"
  )],
  class
)
# ============================================
# MEMBER 2 - FEATURE ENGINEERING
# ============================================

library(dplyr)
library(caret)
library(ggplot2)

# 1. CREATE TENURE GROUP

data$TenureGroup <- cut(
  data$tenure,
  breaks = c(-Inf, 12, 24, 48, Inf),
  labels = c(
    "0-12 Months",
    "13-24 Months",
    "25-48 Months",
    "49+ Months"
  )
)

# 2. CREATE TOTAL SERVICES

service_columns <- c(
  "PhoneService",
  "MultipleLines",
  "OnlineSecurity",
  "OnlineBackup",
  "DeviceProtection",
  "TechSupport",
  "StreamingTV",
  "StreamingMovies"
)

data$TotalServices <- rowSums(
  data[service_columns] == "Yes"
) + as.integer(data$InternetService != "No")

# 3. CREATE AUTOMATIC PAYMENT

data$AutomaticPayment <- ifelse(
  data$PaymentMethod %in% c(
    "Bank transfer (automatic)",
    "Credit card (automatic)"
  ),
  "Yes",
  "No"
)

data$AutomaticPayment <- factor(
  data$AutomaticPayment,
  levels = c("No", "Yes")
)

# 4. CREATE FAMILY STATUS

data$FamilyStatus <- case_when(
  data$Partner == "No" &
    data$Dependents == "No" ~
    "No Partner or Dependents",
  
  data$Partner == "Yes" &
    data$Dependents == "No" ~
    "Partner Only",
  
  data$Partner == "No" &
    data$Dependents == "Yes" ~
    "Dependents Only",
  
  data$Partner == "Yes" &
    data$Dependents == "Yes" ~
    "Partner and Dependents",
  
  TRUE ~ NA_character_
)

data$FamilyStatus <- factor(data$FamilyStatus)

# 5. FEATURE VALIDATION

stopifnot(
  nrow(data) == 7043,
  ncol(data) == 24,
  !anyNA(data),
  all(data$TotalServices >= 0),
  all(data$TotalServices <= 9)
)

print(dim(data))
print(summary(data))
print("Feature Engineering Completed!")

# 6. STRATIFIED 80:20 SPLIT

set.seed(42)

train_index <- createDataPartition(
  data$Churn,
  p = 0.80,
  list = FALSE
)

training_data <- data[train_index, ]
testing_data <- data[-train_index, ]

print(dim(training_data))
print(dim(testing_data))

# 7. CREATE OUTPUT FOLDER

dir.create(
  "Outputs",
  showWarnings = FALSE
)

# 8. CREATE VISUALIZATIONS

p1 <- ggplot(
  training_data,
  aes(x = TenureGroup, fill = Churn)
) +
  geom_bar(position = "fill") +
  labs(
    title = "Churn by Tenure Group",
    x = "Tenure Group",
    y = "Proportion"
  ) +
  theme_minimal()

p2 <- ggplot(
  training_data,
  aes(x = Churn, y = TotalServices, fill = Churn)
) +
  geom_boxplot() +
  labs(
    title = "Total Services by Churn",
    x = "Churn",
    y = "Total Services"
  ) +
  theme_minimal()

p3 <- ggplot(
  training_data,
  aes(x = AutomaticPayment, fill = Churn)
) +
  geom_bar(position = "fill") +
  labs(
    title = "Churn by Automatic Payment",
    x = "Automatic Payment",
    y = "Proportion"
  ) +
  theme_minimal()

p4 <- ggplot(
  training_data,
  aes(x = FamilyStatus, fill = Churn)
) +
  geom_bar(position = "fill") +
  labs(
    title = "Churn by Family Status",
    x = "Family Status",
    y = "Proportion"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 30,
      hjust = 1
    )
  )

# 9. SAVE VISUALIZATIONS

ggsave("Outputs/TenureGroup_Churn.png", p1, width = 8, height = 5)
ggsave("Outputs/TotalServices_Churn.png", p2, width = 8, height = 5)
ggsave("Outputs/AutomaticPayment_Churn.png", p3, width = 8, height = 5)
ggsave("Outputs/FamilyStatus_Churn.png", p4, width = 8, height = 5)

# 10. EXPORT CSV FILES

write.csv(
  data,
  "Dataset/Engineered_Data.csv",
  row.names = FALSE
)

write.csv(
  training_data,
  "Dataset/Training_Data.csv",
  row.names = FALSE
)

write.csv(
  testing_data,
  "Dataset/Testing_Data.csv",
  row.names = FALSE
)

# 11. EXPORT RDS FILES

saveRDS(
  training_data,
  "Dataset/Training_Data.rds"
)

saveRDS(
  testing_data,
  "Dataset/Testing_Data.rds"
)

# 12. VERIFY EXPORTED FILES

train_check <- readRDS(
  "Dataset/Training_Data.rds"
)

test_check <- readRDS(
  "Dataset/Testing_Data.rds"
)

stopifnot(
  identical(train_check, training_data),
  identical(test_check, testing_data)
)

# 13. FINAL RESULTS

print("================================")
print("MEMBER 2 TASK COMPLETED")
print("================================")

print(dim(data))
print(dim(training_data))
print(dim(testing_data))

print(list.files("Dataset"))
print(list.files("Outputs"))
