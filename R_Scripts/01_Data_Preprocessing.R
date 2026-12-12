data <- read.csv("Dataset/WA_Fn-UseC_-Telco-Customer-Churn.csv")

if (interactive()) {
  View(data)
}
head(data)
dim(data)
names(data)
str(data)
summary(data)

colSums(is.na(data))
sum(is.na(data))
sum(trimws(data$TotalCharges)=="",na.rm=TRUE)
sum(duplicated(data))
sum(duplicated(data$customerID))

unique(data$gender)
unique(data$SeniorCitizen)
unique(data$Contract)
unique(data$InternetService)
unique(data$PaymentMethod)
unique(data$Churn)

table(data$Churn)
prop.table(table(data$Churn)) * 100

data[is.na(data$TotalCharges),
     c("customerID", "tenure", "MonthlyCharges", "TotalCharges")]

unique(data$tenure[is.na(data$TotalCharges)])

summary(data$tenure)
summary(data$MonthlyCharges)
summary(data$TotalCharges)

#Customer Tenure boxplot
boxplot(data$tenure,main = "Customer Tenure",ylab = "Months",col = "lightblue")

# Monthly charges boxplot
boxplot(data$MonthlyCharges,main = "Monthly Charges", ylab = "Charges",col = "lightgreen")

# Total charges boxplot
boxplot(data$TotalCharges,main = "Total Charges",ylab = "Charges",col = "lightpink")

unique(data$tenure[is.na(data$TotalCharges)])

# A copy of the original dataset
clean_data <- data

clean_data$TotalCharges[
  is.na(clean_data$TotalCharges) &
    clean_data$tenure == 0
] <- 0


colSums(is.na(clean_data))

sum(is.na(clean_data))

dim(clean_data)
str(clean_data)

#Converting numerical variables
clean_data$tenure <- as.integer(clean_data$tenure)
clean_data$MonthlyCharges <- as.numeric(clean_data$MonthlyCharges)
clean_data$TotalCharges <- as.numeric(clean_data$TotalCharges)

#Converting categorical variables into factors
clean_data$gender <- as.factor(clean_data$gender)
clean_data$SeniorCitizen <- as.factor(clean_data$SeniorCitizen)
clean_data$Partner <- as.factor(clean_data$Partner)
clean_data$Dependents <- as.factor(clean_data$Dependents)

clean_data$PhoneService <- as.factor(clean_data$PhoneService)
clean_data$MultipleLines <- as.factor(clean_data$MultipleLines)
clean_data$InternetService <- as.factor(clean_data$InternetService)
clean_data$OnlineSecurity <- as.factor(clean_data$OnlineSecurity)
clean_data$OnlineBackup <- as.factor(clean_data$OnlineBackup)
clean_data$DeviceProtection <- as.factor(clean_data$DeviceProtection)
clean_data$TechSupport <- as.factor(clean_data$TechSupport)
clean_data$StreamingTV <- as.factor(clean_data$StreamingTV)
clean_data$StreamingMovies <- as.factor(clean_data$StreamingMovies)

clean_data$Contract <- as.factor(clean_data$Contract)
clean_data$PaperlessBilling <- as.factor(clean_data$PaperlessBilling)
clean_data$PaymentMethod <- as.factor(clean_data$PaymentMethod)

clean_data$Churn <- as.factor(clean_data$Churn)

str(clean_data)
length(boxplot.stats(clean_data$tenure)$out)
length(boxplot.stats(clean_data$MonthlyCharges)$out)
length(boxplot.stats(clean_data$TotalCharges)$out)

sum(is.na(clean_data))
# Checking duplicated records
sum(duplicated(clean_data))

# Checking duplicated customer IDs
sum(duplicated(clean_data$customerID))

# Checking dataset dimensions
dim(clean_data)

# Final statistical summary
summary(clean_data)

# Checking the churn distribution
table(clean_data$Churn)

# Export new cleaned dataset
write.csv(clean_data,"Dataset/Cleaned_Data.csv",row.names = FALSE)
file.exists("Dataset/Cleaned_Data.csv")


