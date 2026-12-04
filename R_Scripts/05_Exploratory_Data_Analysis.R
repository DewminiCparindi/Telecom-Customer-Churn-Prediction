#1.project setup

#Check whether the cleaned dataset is available

if (!file.exists("Dataset/Cleaned_Data.csv")) {
  stop("Incorrect working directory or cleaned dataset missing.")
}

#set the dataset location

data_path <- "Dataset/Cleaned_Data.csv"

#set the folder to save EDA outputs

output_dir <- "Outputs/EDA"

#create the output folder if it's not already there

if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

#make sure the output folder is created

stopifnot(dir.exists(output_dir))

#print setup details

cat("Project setup completed successfully.\n")
cat("Working directory:", getwd(), "\n")
cat("Input dataset:", data_path, "\n")
cat("Output directory:", output_dir, "\n")


#2.require packages

#list the packages needed for EDA

required_packages <- c(
  "ggplot2",
  "dplyr",
  "tidyr",
  "readr",
  "scales",
  "corrplot",
  "patchwork",
  "effectsize",
  "broom",
  "forcats",
  "png"
)

#check if any packages are missing

missing_packages <- setdiff(
  required_packages,
  rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  stop(
    "Please install the following packages: ",
    paste(missing_packages, collapse = ", ")
  )
}

#stop here if some packages are not installed

library(ggplot2)
library(dplyr)
library(tidyr)
library(readr)
library(scales)
library(corrplot)
library(patchwork)
library(effectsize)
library(broom)
library(forcats)

#Load all the required packages

cat("\nAll required EDA packages loaded successfully.\n")


#3.data import and validation


# Read the cleaned dataset
telco_data <- read_csv(
  data_path,
  show_col_types = FALSE
)

cat("\nCleaned dataset imported successfully.\n")

#check the number of rows and columns
cat("\nDataset dimensions:\n")
cat("Number of records:", nrow(telco_data), "\n")
cat("Number of variables:", ncol(telco_data), "\n")

stopifnot(
  nrow(telco_data) == 7043,
  ncol(telco_data) == 21
)

#check for missing values in each column
missing_values <- colSums(is.na(telco_data))

cat("\nMissing values by variable:\n")
print(missing_values)

#get the total number of missing values
total_missing <- sum(missing_values)

cat("\nTotal missing values:", total_missing, "\n")

#check for duplicate rows
duplicate_records <- sum(duplicated(telco_data))

cat("Duplicate records:", duplicate_records, "\n")

#check whether any customer IDs are repeated
duplicate_ids <- sum(duplicated(telco_data$customerID))

cat("Duplicate customer IDs:", duplicate_ids, "\n")

#check the available Churn categories
cat("\nUnique values in Churn:\n")
print(unique(telco_data$Churn))

#make sure Churn contains only Yes and No
valid_churn <- setequal(
  unique(telco_data$Churn),
  c("Yes", "No")
)

cat("Valid churn categories:", valid_churn, "\n")

#check whether the main numerical columns have the correct data type
numeric_variables <- c(
  "tenure",
  "MonthlyCharges",
  "TotalCharges"
)

numeric_check <- sapply(
  telco_data[numeric_variables],
  is.numeric
)

cat("\nNumerical variable validation:\n")
print(numeric_check)

# Make sure all validation checks pass
stopifnot(
  total_missing == 0,
  duplicate_records == 0,
  duplicate_ids == 0,
  valid_churn,
  all(numeric_check)
)

cat("\nDataset validation completed successfully.\n")
cat("The cleaned dataset is ready for EDA.\n")


#4.dataset structure and variable clarification

#check the dataset size
cat("\nDataset dimensions:\n")
print(dim(telco_data))

#view all column names
cat("\nDataset variable names:\n")
print(names(telco_data))

#check the data types and structure
cat("\nDataset structure:\n")
str(telco_data)

#get a quick overview of the dataset
cat("\nDataset overview:\n")
glimpse(telco_data)

#select the numerical columns
numeric_variables <- c(
  "tenure",
  "MonthlyCharges",
  "TotalCharges"
)

#select the categorical columns
categorical_variables <- c(
  "gender",
  "SeniorCitizen",
  "Partner",
  "Dependents",
  "PhoneService",
  "MultipleLines",
  "InternetService",
  "OnlineSecurity",
  "OnlineBackup",
  "DeviceProtection",
  "TechSupport",
  "StreamingTV",
  "StreamingMovies",
  "Contract",
  "PaperlessBilling",
  "PaymentMethod"
)

#set the target and customer ID columns
target_variable <- "Churn"
identifier_variable <- "customerID"

#create a table with details about each variable
variable_information <- data.frame(
  Variable = names(telco_data),
  
  Data_Type = sapply(
    telco_data,
    function(x) paste(class(x), collapse = ", ")
  ),
  
  Unique_Values = sapply(
    telco_data,
    dplyr::n_distinct
  ),
  
  Missing_Values = colSums(is.na(telco_data)),
  
  row.names = NULL
)

#add the role of each variable
variable_information$Analytical_Role <- case_when(
  variable_information$Variable %in% numeric_variables ~
    "Numerical Predictor",
  
  variable_information$Variable %in% categorical_variables ~
    "Categorical Predictor",
  
  variable_information$Variable == target_variable ~
    "Target Variable",
  
  variable_information$Variable == identifier_variable ~
    "Customer Identifier",
  
  TRUE ~ "Unclassified"
)

#display the variable details
cat("\nVariable information table:\n")
print(variable_information)

#check whether all variables are correctly classified
stopifnot(
  length(numeric_variables) == 3,
  length(categorical_variables) == 16,
  nrow(variable_information) == 21,
  !any(variable_information$Analytical_Role == "Unclassified")
)

#save the variable information table
write_csv(
  variable_information,
  file.path(output_dir, "Variable_Information.csv")
)

#print the final summary
cat("\nDataset structure inspection completed successfully.\n")

cat("Numerical predictors:",
    length(numeric_variables), "\n")

cat("Categorical predictors:",
    length(categorical_variables), "\n")

cat("Target variable:", target_variable, "\n")

cat("Identifier variable:", identifier_variable, "\n")

cat("Variable information table exported successfully.\n")

#descriptive statical analysis

#get summary statistics for numerical columns
numerical_summary <- telco_data %>%
  select(all_of(numeric_variables)) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Value"
  ) %>%
  group_by(Variable) %>%
  summarise(
    Count = n(),
    Mean = mean(Value),
    Median = median(Value),
    SD = sd(Value),
    Minimum = min(Value),
    Q1 = quantile(Value, 0.25),
    Q3 = quantile(Value, 0.75),
    Maximum = max(Value),
    Range = max(Value) - min(Value),
    IQR = IQR(Value),
    .groups = "drop"
  )

#round the values to make the table easier to read
numerical_summary <- numerical_summary %>%
  mutate(
    across(
      -c(Variable, Count),
      ~ round(.x, 2)
    )
  )

#show the numerical summary
cat("\nNumerical descriptive statistics:\n")

print(
  numerical_summary,
  n = Inf,
  width = Inf
)

#save the numerical summary
write_csv(
  numerical_summary,
  file.path(
    output_dir,
    "Numerical_Descriptive_Statistics.csv"
  )
)

#count the values in each categorical column
categorical_summary <- telco_data %>%
  select(all_of(categorical_variables)) %>%
  mutate(across(everything(), as.character)) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Category"
  ) %>%
  group_by(Variable, Category) %>%
  summarise(
    Frequency = n(),
    .groups = "drop"
  ) %>%
  group_by(Variable) %>%
  mutate(
    Percentage = Frequency / sum(Frequency) * 100
  ) %>%
  ungroup() %>%
  arrange(Variable, desc(Frequency))

#show the categorical summary
cat("\nCategorical descriptive statistics:\n")

print(
  categorical_summary %>%
    mutate(Percentage = round(Percentage, 2)),
  n = Inf,
  width = Inf
)

#check whether the frequencies and percentages are correct
categorical_validation <- categorical_summary %>%
  group_by(Variable) %>%
  summarise(
    Total_Frequency = sum(Frequency),
    Total_Percentage = sum(Percentage),
    .groups = "drop"
  )

cat("\nCategorical summary validation:\n")
print(categorical_validation, n = Inf)

#make sure all summary results are correct
stopifnot(
  nrow(numerical_summary) == 3,
  all(numerical_summary$Count == nrow(telco_data)),
  nrow(categorical_validation) == 16,
  all(categorical_validation$Total_Frequency ==
        nrow(telco_data)),
  all(abs(categorical_validation$Total_Percentage -
            100) < 0.000001)
)

# Round percentages before saving the table
categorical_summary <- categorical_summary %>%
  mutate(Percentage = round(Percentage, 2))

#save the categorical summary
write_csv(
  categorical_summary,
  file.path(
    output_dir,
    "Categorical_Descriptive_Statistics.csv"
  )
)

#print the final summary
cat("\nDescriptive statistical analysis completed.\n")

cat("Numerical variables summarized:",
    nrow(numerical_summary), "\n")

cat("Categorical variables summarized:",
    n_distinct(categorical_summary$Variable), "\n")

cat("Numerical and categorical summary tables exported.\n")


# 6. customer churn distribution and class imbalance

#set colours for churn and non-churn customers

churn_colours <- c(
  "No" = "#0072B2",
  "Yes" = "#D55E00"
)

#set a common theme for all charts

eda_theme <- theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 16
    ),
    plot.subtitle = element_text(
      size = 11,
      colour = "grey35"
    ),
    axis.title = element_text(
      face = "bold"
    ),
    axis.text = element_text(
      colour = "grey20"
    ),
    legend.title = element_text(
      face = "bold"
    ),
    legend.position = "bottom",
    panel.grid.minor = element_blank(),
    plot.caption = element_text(
      size = 9,
      colour = "grey40",
      hjust = 0
    ),
    plot.background = element_rect(
      fill = "white",
      colour = NA
    )
  )

#find the number of churned and retained customers

churn_summary <- telco_data %>%
  count(Churn, name = "Frequency") %>%
  mutate(
    Percentage = Frequency / sum(Frequency) * 100
  )

cat("\nCustomer churn distribution:\n")
print(churn_summary)

#get the total number of churned and retained customers

total_customers <- nrow(telco_data)

churned_customers <- sum(
  telco_data$Churn == "Yes"
)

retained_customers <- sum(
  telco_data$Churn == "No"
)

#calculate churn and retention percentages

overall_churn_rate <- (
  churned_customers / total_customers
) * 100

retention_rate <- (
  retained_customers / total_customers
) * 100

#check the difference between the two customer groups

class_imbalance_ratio <- max(
  churn_summary$Frequency
) / min(churn_summary$Frequency)

#print the main churn statistics

cat("\nOverall churn statistics:\n")

cat("Total customers:",
    total_customers, "\n")

cat("Churned customers:",
    churned_customers, "\n")

cat("Retained customers:",
    retained_customers, "\n")

cat("Overall churn rate:",
    round(overall_churn_rate, 2), "%\n")

cat("Retention rate:",
    round(retention_rate, 2), "%\n")

cat("Majority-to-minority class ratio:",
    round(class_imbalance_ratio, 2), ": 1\n")

#make sure the churn calculations are correct

stopifnot(
  nrow(churn_summary) == 2,
  sum(churn_summary$Frequency) == total_customers,
  churned_customers + retained_customers ==
    total_customers,
  abs(sum(churn_summary$Percentage) - 100) <
    0.000001
)

#save the churn summary table

write_csv(
  churn_summary %>%
    mutate(Percentage = round(Percentage, 2)),
  file.path(output_dir, "Churn_Summary.csv")
)

#create a chart to compare churned and retained customers

churn_plot <- ggplot(
  churn_summary,
  aes(
    x = factor(Churn, levels = c("No", "Yes")),
    y = Frequency,
    fill = Churn
  )
) +
  geom_col(
    width = 0.6
  ) +
  geom_text(
    aes(
      label = paste0(
        scales::comma(Frequency),
        "\n(",
        sprintf("%.2f", Percentage),
        "%)"
      )
    ),
    vjust = -0.5,
    size = 4.5,
    fontface = "bold",
    lineheight = 0.95
  ) +
  scale_fill_manual(
    values = churn_colours
  ) +
  scale_x_discrete(
    labels = c(
      "No" = "Retained (No)",
      "Yes" = "Churned (Yes)"
    )
  ) +
  scale_y_continuous(
    labels = scales::label_comma(),
    expand = expansion(mult = c(0, 0.20))
  ) +
  labs(
    title = "Customer Churn Distribution",
    subtitle = paste(
      "Total customers:",
      scales::comma(total_customers)
    ),
    x = "Customer churn status",
    y = "Number of customers",
    caption = paste(
      "Source: IBM Telco Customer Churn",
      "Dataset (Cleaned Data)"
    )
  ) +
  eda_theme +
  theme(
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

#show the churn distribution chart

print(churn_plot)

#save the chart as a high quality image

ggsave(
  filename = file.path(
    output_dir,
    "Churn_Distribution.png"
  ),
  plot = churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)

#check whether both output files were saved

stopifnot(
  file.exists(
    file.path(output_dir, "Churn_Summary.csv")
  ),
  file.exists(
    file.path(output_dir, "Churn_Distribution.png")
  )
)

#print a message when everything is done

cat("\nCustomer churn analysis completed successfully.\n")
cat("Churn summary exported as CSV.\n")
cat("Churn distribution chart exported at 300 DPI.\n")


# 7. demographic characteristics and churn

# function to calculate churn rates for each group

calculate_group_churn <- function(data, variable) {
  
  data %>%
    group_by(Category = .data[[variable]]) %>%
    summarise(
      Total_Customers = n(),
      Churned_Customers = sum(Churn == "Yes"),
      Retained_Customers = sum(Churn == "No"),
      
      Churn_Rate =
        Churned_Customers / Total_Customers * 100,
      
      Retention_Rate =
        Retained_Customers / Total_Customers * 100,
      
      .groups = "drop"
    ) %>%
    arrange(desc(Churn_Rate))
}


# function to create churn rate charts

create_churn_rate_plot <- function(
    summary_data,
    plot_title,
    x_label
) {
  
  ggplot(
    summary_data,
    aes(
      x = reorder(Category, -Churn_Rate),
      y = Churn_Rate
    )
  ) +
    
    geom_col(
      fill = churn_colours[["Yes"]],
      width = 0.6
    ) +
    
    geom_hline(
      yintercept = overall_churn_rate,
      linetype = "dashed",
      colour = "grey35",
      linewidth = 0.8
    ) +
    
    geom_text(
      aes(
        label = sprintf("%.2f%%", Churn_Rate)
      ),
      vjust = -0.5,
      fontface = "bold",
      size = 4
    ) +
    
    scale_y_continuous(
      labels = scales::label_number(suffix = "%"),
      limits = c(0, 100),
      expand = expansion(mult = c(0, 0.08))
    ) +
    
    labs(
      title = plot_title,
      subtitle = paste0(
        "Dashed line: overall churn rate (",
        round(overall_churn_rate, 2),
        "%)"
      ),
      x = x_label,
      y = "Customer churn rate (%)",
      caption = "Source: IBM Telco Customer Churn Dataset"
    ) +
    
    eda_theme +
    
    theme(
      panel.grid.major.x = element_blank(),
      axis.text.x = element_text(
        angle = 0,
        hjust = 0.5
      )
    )
}


# check churn rates for male and female customers

gender_churn_summary <- calculate_group_churn(
  telco_data,
  "gender"
)

cat("\nGender and churn summary:\n")

print(
  gender_churn_summary,
  width = Inf
)


# prepare senior citizen categories for analysis
# use a temporary dataset without changing the original data

senior_analysis_data <- telco_data %>%
  mutate(
    SeniorCitizen = case_when(
      as.character(SeniorCitizen) == "0" ~
        "Non-senior citizen",
      
      as.character(SeniorCitizen) == "1" ~
        "Senior citizen",
      
      TRUE ~ NA_character_
    )
  )

# check whether all values are correctly labelled

stopifnot(
  !any(is.na(senior_analysis_data$SeniorCitizen))
)


# check churn rates based on senior citizen status

senior_churn_summary <- calculate_group_churn(
  senior_analysis_data,
  "SeniorCitizen"
)

cat("\nSenior citizen and churn summary:\n")

print(
  senior_churn_summary,
  width = Inf
)


# make sure the demographic summaries are correct

stopifnot(
  sum(gender_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(senior_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(gender_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(senior_churn_summary$Churned_Customers) ==
    churned_customers,
  
  all(abs(
    gender_churn_summary$Churn_Rate +
      gender_churn_summary$Retention_Rate - 100
  ) < 0.000001),
  
  all(abs(
    senior_churn_summary$Churn_Rate +
      senior_churn_summary$Retention_Rate - 100
  ) < 0.000001)
)


# compare churn rate differences between groups

gender_churn_difference <- diff(
  range(gender_churn_summary$Churn_Rate)
)

senior_churn_difference <- diff(
  range(senior_churn_summary$Churn_Rate)
)

cat("\nDemographic churn rate differences:\n")

cat(
  "Gender difference:",
  round(gender_churn_difference, 2),
  "percentage points\n"
)

cat(
  "Senior citizen difference:",
  round(senior_churn_difference, 2),
  "percentage points\n"
)


# save the gender churn summary

write_csv(
  gender_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  
  file.path(
    output_dir,
    "Gender_Churn_Summary.csv"
  )
)


# save the senior citizen churn summary

write_csv(
  senior_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  
  file.path(
    output_dir,
    "Senior_Citizen_Churn_Summary.csv"
  )
)


# create a chart for gender and churn

gender_churn_plot <- create_churn_rate_plot(
  gender_churn_summary,
  "Customer Churn by Gender",
  "Gender"
)

print(gender_churn_plot)


# create a chart for senior citizen status and churn

senior_churn_plot <- create_churn_rate_plot(
  senior_churn_summary,
  "Customer Churn by Senior Citizen Status",
  "Senior citizen status"
)

print(senior_churn_plot)


# combine both demographic charts

demographic_churn_plot <- (
  gender_churn_plot | senior_churn_plot
) +
  
  plot_annotation(
    title = "Demographic Characteristics and Customer Churn",
    subtitle = "Comparison of group-specific customer churn rates",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(demographic_churn_plot)


# save the gender churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Gender_Churn.png"
  ),
  plot = gender_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the senior citizen churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Senior_Citizen_Churn.png"
  ),
  plot = senior_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined demographic chart

ggsave(
  filename = file.path(
    output_dir,
    "Demographic_Churn.png"
  ),
  plot = demographic_churn_plot,
  width = 14,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all output files were saved

demographic_files <- c(
  "Gender_Churn_Summary.csv",
  "Senior_Citizen_Churn_Summary.csv",
  "Gender_Churn.png",
  "Senior_Citizen_Churn.png",
  "Demographic_Churn.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, demographic_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nDemographic churn analysis completed successfully.\n")
cat("Gender and senior citizen summaries exported.\n")
cat("Three demographic visualizations exported at 300 DPI.\n")


# 8. partner and dependent status against churn

# check churn rates based on partner status

partner_churn_summary <- calculate_group_churn(
  telco_data,
  "Partner"
)

cat("\nPartner status and churn summary:\n")
print(partner_churn_summary, width = Inf)


# check churn rates based on dependent status

dependent_churn_summary <- calculate_group_churn(
  telco_data,
  "Dependents"
)

cat("\nDependent status and churn summary:\n")
print(dependent_churn_summary, width = Inf)


# make sure the churn calculations are correct

stopifnot(
  sum(partner_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(dependent_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(partner_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(dependent_churn_summary$Churned_Customers) ==
    churned_customers,
  
  all(abs(
    partner_churn_summary$Churn_Rate +
      partner_churn_summary$Retention_Rate - 100
  ) < 0.000001),
  
  all(abs(
    dependent_churn_summary$Churn_Rate +
      dependent_churn_summary$Retention_Rate - 100
  ) < 0.000001)
)


# compare churn rates between the groups

partner_churn_difference <- diff(
  range(partner_churn_summary$Churn_Rate)
)

dependent_churn_difference <- diff(
  range(dependent_churn_summary$Churn_Rate)
)

cat("\nFamily-related churn rate differences:\n")

cat(
  "Partner status difference:",
  round(partner_churn_difference, 2),
  "percentage points\n"
)

cat(
  "Dependent status difference:",
  round(dependent_churn_difference, 2),
  "percentage points\n"
)


# save the partner churn summary

write_csv(
  partner_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Partner_Churn_Summary.csv"
  )
)


# save the dependent churn summary

write_csv(
  dependent_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Dependents_Churn_Summary.csv"
  )
)


# create a chart showing churn by partner status

partner_churn_plot <- create_churn_rate_plot(
  partner_churn_summary,
  "Customer Churn by Partner Status",
  "Has a partner"
)

print(partner_churn_plot)


# create a chart showing churn by dependent status

dependent_churn_plot <- create_churn_rate_plot(
  dependent_churn_summary,
  "Customer Churn by Dependent Status",
  "Has dependents"
)

print(dependent_churn_plot)


# combine both charts for comparison

family_churn_plot <- (
  partner_churn_plot | dependent_churn_plot
) +
  plot_annotation(
    title = "Family Characteristics and Customer Churn",
    subtitle = "Comparison of group-specific churn rates",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(family_churn_plot)


# save the partner churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Partner_Churn.png"
  ),
  plot = partner_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the dependent churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Dependents_Churn.png"
  ),
  plot = dependent_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined family characteristics chart

ggsave(
  filename = file.path(
    output_dir,
    "Family_Characteristics_Churn.png"
  ),
  plot = family_churn_plot,
  width = 14,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all output files are available

family_files <- c(
  "Partner_Churn_Summary.csv",
  "Dependents_Churn_Summary.csv",
  "Partner_Churn.png",
  "Dependents_Churn.png",
  "Family_Characteristics_Churn.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, family_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nPartner and dependent churn analysis completed successfully.\n")

cat("Two family characteristics summary tables exported.\n")

cat("Three family characteristics visualizations exported at 300 DPI.\n")


# 9. customer tenure and churn

# calculate tenure statistics for churned and retained customers

tenure_churn_summary <- telco_data %>%
  group_by(Churn) %>%
  summarise(
    Total_Customers = n(),
    Mean_Tenure = mean(tenure),
    Median_Tenure = median(tenure),
    SD_Tenure = sd(tenure),
    Minimum_Tenure = min(tenure),
    Q1_Tenure = quantile(tenure, 0.25),
    Q3_Tenure = quantile(tenure, 0.75),
    Maximum_Tenure = max(tenure),
    IQR_Tenure = IQR(tenure),
    .groups = "drop"
  )

cat("\nCustomer tenure statistics by churn status:\n")

print(
  tenure_churn_summary,
  width = Inf
)


# compare the average tenure between both groups

tenure_mean_difference <- diff(
  range(tenure_churn_summary$Mean_Tenure)
)

cat(
  "\nMean tenure difference:",
  round(tenure_mean_difference, 2),
  "months\n"
)


# calculate churn rates for each tenure month

tenure_monthly_summary <- calculate_group_churn(
  telco_data,
  "tenure"
) %>%
  rename(Tenure = Category) %>%
  arrange(Tenure)

cat("\nChurn rates by customer tenure:\n")

print(
  tenure_monthly_summary,
  n = Inf,
  width = Inf
)


# check whether the tenure calculations are correct

stopifnot(
  nrow(tenure_churn_summary) == 2,
  
  sum(tenure_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(tenure_monthly_summary$Total_Customers) ==
    total_customers,
  
  sum(tenure_monthly_summary$Churned_Customers) ==
    churned_customers,
  
  all(tenure_monthly_summary$Churn_Rate >= 0),
  
  all(tenure_monthly_summary$Churn_Rate <= 100)
)


# save the tenure summary table

write_csv(
  tenure_churn_summary %>%
    mutate(
      across(
        -c(Churn, Total_Customers),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Tenure_Churn_Summary.csv"
  )
)


# save the monthly churn summary

write_csv(
  tenure_monthly_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Tenure_Monthly_Churn_Summary.csv"
  )
)


# show tenure distribution for both customer groups

tenure_histogram <- ggplot(
  telco_data,
  aes(
    x = tenure,
    fill = Churn
  )
) +
  geom_histogram(
    binwidth = 6,
    boundary = 0,
    closed = "left",
    colour = "white",
    linewidth = 0.3
  ) +
  facet_wrap(
    ~ Churn,
    labeller = as_labeller(
      c(
        "No" = "Retained customers",
        "Yes" = "Churned customers"
      )
    )
  ) +
  scale_fill_manual(
    values = churn_colours
  ) +
  scale_x_continuous(
    breaks = seq(0, 72, 12)
  ) +
  scale_y_continuous(
    labels = scales::label_comma()
  ) +
  labs(
    title = "Customer Tenure Distribution by Churn",
    subtitle = "Comparison of customer counts using six-month bins",
    x = "Customer tenure (months)",
    y = "Number of customers",
    caption = "Source: IBM Telco Customer Churn Dataset"
  ) +
  eda_theme +
  theme(
    legend.position = "none",
    strip.text = element_text(
      face = "bold"
    )
  )

print(tenure_histogram)


# compare tenure using a boxplot

tenure_boxplot <- ggplot(
  telco_data,
  aes(
    x = factor(Churn, levels = c("No", "Yes")),
    y = tenure,
    fill = Churn
  )
) +
  geom_boxplot(
    width = 0.5,
    alpha = 0.85,
    outlier.alpha = 0.3
  ) +
  stat_summary(
    fun = mean,
    geom = "point",
    shape = 23,
    size = 3,
    fill = "white",
    colour = "black"
  ) +
  scale_fill_manual(
    values = churn_colours
  ) +
  scale_x_discrete(
    labels = c(
      "No" = "Retained",
      "Yes" = "Churned"
    )
  ) +
  scale_y_continuous(
    breaks = seq(0, 72, 12)
  ) +
  labs(
    title = "Customer Tenure by Churn Status",
    subtitle = "Horizontal lines show medians; diamonds show means",
    x = "Customer churn status",
    y = "Customer tenure (months)",
    caption = "Source: IBM Telco Customer Churn Dataset"
  ) +
  eda_theme +
  theme(
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

print(tenure_boxplot)


# show how churn rates change with customer tenure

tenure_churn_line <- ggplot(
  tenure_monthly_summary,
  aes(
    x = Tenure,
    y = Churn_Rate
  )
) +
  geom_line(
    colour = churn_colours[["Yes"]],
    linewidth = 0.8
  ) +
  geom_point(
    aes(size = Total_Customers),
    colour = churn_colours[["Yes"]],
    alpha = 0.8
  ) +
  geom_hline(
    yintercept = overall_churn_rate,
    linetype = "dashed",
    colour = "grey35",
    linewidth = 0.8
  ) +
  scale_x_continuous(
    breaks = seq(0, 72, 6)
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    labels = scales::label_number(
      suffix = "%"
    )
  ) +
  scale_size_continuous(
    range = c(1.5, 4)
  ) +
  labs(
    title = "Customer Churn Rate by Tenure",
    subtitle = paste0(
      "Dashed line: overall churn rate (",
      round(overall_churn_rate, 2),
      "%)"
    ),
    x = "Customer tenure (months)",
    y = "Customer churn rate (%)",
    size = "Group size",
    caption = paste(
      "Each rate uses customers within that tenure month.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  eda_theme

print(tenure_churn_line)


# save the tenure distribution chart

ggsave(
  filename = file.path(
    output_dir,
    "Tenure_Distribution.png"
  ),
  plot = tenure_histogram,
  width = 10,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the tenure boxplot

ggsave(
  filename = file.path(
    output_dir,
    "Tenure_Boxplot.png"
  ),
  plot = tenure_boxplot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the monthly churn rate chart

ggsave(
  filename = file.path(
    output_dir,
    "Tenure_Churn_Rate.png"
  ),
  plot = tenure_churn_line,
  width = 11,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all output files were saved

tenure_files <- c(
  "Tenure_Churn_Summary.csv",
  "Tenure_Monthly_Churn_Summary.csv",
  "Tenure_Distribution.png",
  "Tenure_Boxplot.png",
  "Tenure_Churn_Rate.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, tenure_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nCustomer tenure analysis completed successfully.\n")

cat("Two tenure summary tables exported.\n")

cat("Three tenure visualizations exported at 300 DPI.\n")


# 10. monthly charges and total charges against churn

# calculate financial statistics for churned and retained customers

charges_churn_summary <- telco_data %>%
  select(Churn, MonthlyCharges, TotalCharges) %>%
  pivot_longer(
    cols = c(MonthlyCharges, TotalCharges),
    names_to = "Variable",
    values_to = "Charge"
  ) %>%
  group_by(Variable, Churn) %>%
  summarise(
    Total_Customers = n(),
    Mean = mean(Charge),
    Median = median(Charge),
    SD = sd(Charge),
    Minimum = min(Charge),
    Q1 = quantile(Charge, 0.25),
    Q3 = quantile(Charge, 0.75),
    Maximum = max(Charge),
    IQR = IQR(Charge),
    .groups = "drop"
  )

cat("\nFinancial statistics by churn status:\n")

print(
  charges_churn_summary,
  n = Inf,
  width = Inf
)


# calculate the differences between both customer groups

charges_difference <- charges_churn_summary %>%
  select(Variable, Churn, Mean, Median) %>%
  pivot_wider(
    names_from = Churn,
    values_from = c(Mean, Median)
  ) %>%
  mutate(
    Mean_Difference = Mean_Yes - Mean_No,
    Median_Difference = Median_Yes - Median_No
  )

cat("\nFinancial differences: churned minus retained:\n")

print(
  charges_difference,
  width = Inf
)


# check whether the financial calculations are correct

stopifnot(
  nrow(charges_churn_summary) == 4,
  
  sum(charges_churn_summary$Total_Customers) ==
    total_customers * 2,
  
  all(
    charges_churn_summary$Total_Customers[
      charges_churn_summary$Churn == "Yes"
    ] == churned_customers
  ),
  
  all(
    charges_churn_summary$Total_Customers[
      charges_churn_summary$Churn == "No"
    ] == retained_customers
  )
)


# save the financial summary table

write_csv(
  charges_churn_summary %>%
    mutate(
      across(
        -c(Variable, Churn, Total_Customers),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Charges_Churn_Summary.csv"
  )
)


# save the table showing the differences

write_csv(
  charges_difference %>%
    mutate(
      across(where(is.numeric), ~ round(.x, 2))
    ),
  file.path(
    output_dir,
    "Charges_Group_Differences.csv"
  )
)


# create a function to make charge boxplots

create_charge_boxplot <- function(
    data,
    variable,
    plot_title,
    y_label
) {
  
  ggplot(
    data,
    aes(
      x = factor(Churn, levels = c("No", "Yes")),
      y = .data[[variable]],
      fill = Churn
    )
  ) +
    
    geom_boxplot(
      width = 0.5,
      alpha = 0.85,
      outlier.alpha = 0.3
    ) +
    
    stat_summary(
      fun = mean,
      geom = "point",
      shape = 23,
      size = 3,
      fill = "white",
      colour = "black"
    ) +
    
    scale_fill_manual(
      values = churn_colours
    ) +
    
    scale_x_discrete(
      labels = c(
        "No" = "Retained",
        "Yes" = "Churned"
      )
    ) +
    
    scale_y_continuous(
      labels = scales::label_comma()
    ) +
    
    labs(
      title = plot_title,
      subtitle = "Lines show medians; diamonds show means",
      x = "Customer churn status",
      y = y_label,
      caption = "Source: IBM Telco Customer Churn Dataset"
    ) +
    
    eda_theme +
    
    theme(
      legend.position = "none",
      panel.grid.major.x = element_blank()
    )
}


# create and display the monthly charges boxplot

monthly_charges_boxplot <- create_charge_boxplot(
  telco_data,
  "MonthlyCharges",
  "Monthly Charges by Churn Status",
  "Monthly charges"
)

print(monthly_charges_boxplot)


# create and display the total charges boxplot

total_charges_boxplot <- create_charge_boxplot(
  telco_data,
  "TotalCharges",
  "Total Charges by Churn Status",
  "Total charges"
)

print(total_charges_boxplot)


# create a function to make charge density plots

create_charge_density <- function(
    data,
    variable,
    plot_title,
    x_label
) {
  
  ggplot(
    data,
    aes(
      x = .data[[variable]],
      fill = Churn,
      colour = Churn
    )
  ) +
    
    geom_density(
      alpha = 0.25,
      linewidth = 0.9,
      bounds = c(0, Inf)
    ) +
    
    scale_fill_manual(
      values = churn_colours,
      labels = c(
        "No" = "Retained",
        "Yes" = "Churned"
      )
    ) +
    
    scale_colour_manual(
      values = churn_colours,
      labels = c(
        "No" = "Retained",
        "Yes" = "Churned"
      )
    ) +
    
    scale_x_continuous(
      labels = scales::label_comma()
    ) +
    
    labs(
      title = plot_title,
      subtitle = "Comparison of normalized charge distributions",
      x = x_label,
      y = "Density",
      fill = "Churn status",
      colour = "Churn status",
      caption = "Source: IBM Telco Customer Churn Dataset"
    ) +
    
    eda_theme
}


# create and display the monthly charges density plot

monthly_charges_density <- create_charge_density(
  telco_data,
  "MonthlyCharges",
  "Monthly Charges Distribution by Churn",
  "Monthly charges"
)

print(monthly_charges_density)


# create and display the total charges density plot

total_charges_density <- create_charge_density(
  telco_data,
  "TotalCharges",
  "Total Charges Distribution by Churn",
  "Total charges"
)

print(total_charges_density)


# create temporary monthly charge ranges for the analysis

# these ranges are only used for descriptive EDA.
# the original dataset and modelling data remain unchanged.

stopifnot(
  all(telco_data$MonthlyCharges >= 0)
)

charge_analysis_data <- telco_data %>%
  mutate(
    MonthlyChargeRange = cut(
      MonthlyCharges,
      breaks = c(0, 20, 40, 60, 80, 100, Inf),
      labels = c(
        "Under 20",
        "20 to <40",
        "40 to <60",
        "60 to <80",
        "80 to <100",
        "100 and above"
      ),
      right = FALSE,
      include.lowest = TRUE
    )
  )

stopifnot(
  !any(is.na(charge_analysis_data$MonthlyChargeRange))
)


# calculate churn rates for each monthly charge range

monthly_charge_range_summary <- calculate_group_churn(
  charge_analysis_data,
  "MonthlyChargeRange"
) %>%
  arrange(Category)

cat("\nChurn rates by monthly charge range:\n")

print(
  monthly_charge_range_summary,
  width = Inf
)


# check whether the monthly charge range calculations are correct

stopifnot(
  sum(monthly_charge_range_summary$Total_Customers) ==
    total_customers,
  
  sum(monthly_charge_range_summary$Churned_Customers) ==
    churned_customers,
  
  all(abs(
    monthly_charge_range_summary$Churn_Rate +
      monthly_charge_range_summary$Retention_Rate - 100
  ) < 0.000001)
)


# save the monthly charge range summary

write_csv(
  monthly_charge_range_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Monthly_Charge_Range_Churn_Summary.csv"
  )
)


# create a chart showing churn rates by monthly charge range

monthly_charge_range_plot <- ggplot(
  monthly_charge_range_summary,
  aes(
    x = Category,
    y = Churn_Rate
  )
) +
  
  geom_col(
    fill = churn_colours[["Yes"]],
    width = 0.65
  ) +
  
  geom_hline(
    yintercept = overall_churn_rate,
    linetype = "dashed",
    colour = "grey35",
    linewidth = 0.8
  ) +
  
  geom_text(
    aes(
      label = paste0(
        sprintf("%.2f%%", Churn_Rate),
        "\n(n = ",
        scales::comma(Total_Customers),
        ")"
      )
    ),
    vjust = -0.5,
    size = 3.5
  ) +
  
  scale_y_continuous(
    limits = c(0, 100),
    labels = scales::label_number(suffix = "%"),
    expand = expansion(mult = c(0, 0.08))
  ) +
  
  labs(
    title = "Customer Churn by Monthly Charge Range",
    subtitle = paste0(
      "Dashed line: overall churn rate (",
      round(overall_churn_rate, 2),
      "%)"
    ),
    x = "Monthly charge range",
    y = "Customer churn rate (%)",
    caption = paste(
      "n represents the number of customers in each range.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank(),
    axis.text.x = element_text(
      angle = 20,
      hjust = 1
    )
  )

print(monthly_charge_range_plot)


# combine both financial boxplots into one chart

financial_churn_plot <- (
  monthly_charges_boxplot | total_charges_boxplot
) +
  
  plot_annotation(
    title = "Financial Characteristics and Customer Churn",
    subtitle = "Comparison of monthly and accumulated charges",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(financial_churn_plot)


# save the monthly charges boxplot

ggsave(
  filename = file.path(
    output_dir,
    "Monthly_Charges_Boxplot.png"
  ),
  plot = monthly_charges_boxplot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the total charges boxplot

ggsave(
  filename = file.path(
    output_dir,
    "Total_Charges_Boxplot.png"
  ),
  plot = total_charges_boxplot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the monthly charges density plot

ggsave(
  filename = file.path(
    output_dir,
    "Monthly_Charges_Distribution.png"
  ),
  plot = monthly_charges_density,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the total charges density plot

ggsave(
  filename = file.path(
    output_dir,
    "Total_Charges_Distribution.png"
  ),
  plot = total_charges_density,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the monthly charge range churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Monthly_Charge_Range_Churn.png"
  ),
  plot = monthly_charge_range_plot,
  width = 11,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined financial chart

ggsave(
  filename = file.path(
    output_dir,
    "Financial_Characteristics_Churn.png"
  ),
  plot = financial_churn_plot,
  width = 14,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all financial output files were saved

financial_files <- c(
  "Charges_Churn_Summary.csv",
  "Charges_Group_Differences.csv",
  "Monthly_Charge_Range_Churn_Summary.csv",
  "Monthly_Charges_Boxplot.png",
  "Total_Charges_Boxplot.png",
  "Monthly_Charges_Distribution.png",
  "Total_Charges_Distribution.png",
  "Monthly_Charge_Range_Churn.png",
  "Financial_Characteristics_Churn.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, financial_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nFinancial churn analysis completed successfully.\n")

cat("Three financial summary tables exported.\n")

cat("Six financial visualizations exported at 300 DPI.\n")


# 11. contract type and customer churn

# calculate churn rates for each contract type

contract_churn_summary <- calculate_group_churn(
  telco_data,
  "Contract"
)

cat("\nContract type and churn summary:\n")

print(
  contract_churn_summary,
  width = Inf
)


# check whether the contract calculations are correct

stopifnot(
  nrow(contract_churn_summary) == 3,
  
  sum(contract_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(contract_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(contract_churn_summary$Retained_Customers) ==
    retained_customers,
  
  all(abs(
    contract_churn_summary$Churn_Rate +
      contract_churn_summary$Retention_Rate - 100
  ) < 0.000001)
)


# find the difference between the highest and lowest churn rates

contract_churn_difference <- diff(
  range(contract_churn_summary$Churn_Rate)
)

cat(
  "\nHighest and lowest contract churn rate difference:",
  round(contract_churn_difference, 2),
  "percentage points\n"
)


# calculate how much each contract type contributes to total churn

contract_churn_summary <- contract_churn_summary %>%
  mutate(
    Share_of_All_Churn =
      Churned_Customers / churned_customers * 100
  )

cat("\nContract churn contribution:\n")

print(
  contract_churn_summary,
  width = Inf
)

stopifnot(
  abs(
    sum(contract_churn_summary$Share_of_All_Churn) -
      100
  ) < 0.000001
)


# save the contract churn summary

write_csv(
  contract_churn_summary %>%
    mutate(
      across(
        c(
          Churn_Rate,
          Retention_Rate,
          Share_of_All_Churn
        ),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Contract_Churn_Summary.csv"
  )
)


# create a chart showing churn rates by contract type

contract_churn_plot <- create_churn_rate_plot(
  contract_churn_summary,
  "Customer Churn by Contract Type",
  "Contract type"
)

print(contract_churn_plot)


# prepare the data for a percentage stacked bar chart

contract_distribution <- telco_data %>%
  count(
    Contract,
    Churn,
    name = "Frequency"
  ) %>%
  group_by(Contract) %>%
  mutate(
    Percentage = Frequency / sum(Frequency) * 100
  ) %>%
  ungroup() %>%
  mutate(
    Contract = factor(
      Contract,
      levels = c(
        "Month-to-month",
        "One year",
        "Two year"
      )
    )
  )


# check whether the contract distribution is correct

contract_validation <- contract_distribution %>%
  group_by(Contract) %>%
  summarise(
    Total_Percentage = sum(Percentage),
    .groups = "drop"
  )

stopifnot(
  sum(contract_distribution$Frequency) ==
    total_customers,
  
  all(abs(
    contract_validation$Total_Percentage - 100
  ) < 0.000001)
)


# save the contract distribution table

write_csv(
  contract_distribution %>%
    mutate(
      Percentage = round(Percentage, 2)
    ),
  file.path(
    output_dir,
    "Contract_Churn_Distribution.csv"
  )
)


# create a stacked bar chart to compare churn and retention

contract_stacked_plot <- ggplot(
  contract_distribution,
  aes(
    x = Contract,
    y = Percentage,
    fill = Churn
  )
) +
  
  geom_col(
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = sprintf("%.1f%%", Percentage)
    ),
    position = position_stack(vjust = 0.5),
    colour = "white",
    fontface = "bold",
    size = 3.5
  ) +
  
  scale_fill_manual(
    values = churn_colours,
    labels = c(
      "No" = "Retained",
      "Yes" = "Churned"
    )
  ) +
  
  scale_y_continuous(
    labels = scales::label_number(suffix = "%"),
    breaks = seq(0, 100, 20),
    expand = expansion(mult = c(0, 0.02))
  ) +
  
  labs(
    title = "Retention and Churn by Contract Type",
    subtitle = "Percentage distribution within each contract category",
    x = "Contract type",
    y = "Percentage of customers",
    fill = "Customer status",
    caption = "Source: IBM Telco Customer Churn Dataset"
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank()
  )

print(contract_stacked_plot)


# show the number of churned customers in each contract type

contract_churn_count_plot <- ggplot(
  contract_churn_summary,
  aes(
    x = reorder(Category, -Churned_Customers),
    y = Churned_Customers
  )
) +
  
  geom_col(
    fill = churn_colours[["Yes"]],
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = paste0(
        scales::comma(Churned_Customers),
        "\n(",
        sprintf("%.1f", Share_of_All_Churn),
        "%)"
      )
    ),
    vjust = -0.5,
    fontface = "bold",
    size = 4
  ) +
  
  scale_y_continuous(
    labels = scales::label_comma(),
    expand = expansion(mult = c(0, 0.20))
  ) +
  
  labs(
    title = "Contribution to Total Customer Churn",
    subtitle = "Number and share of all churned customers by contract",
    x = "Contract type",
    y = "Number of churned customers",
    caption = paste(
      "Percentages use all churned customers",
      "as the denominator."
    )
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank()
  )

print(contract_churn_count_plot)


# combine the contract charts into one visualization

contract_analysis_plot <- (
  contract_churn_plot | contract_stacked_plot
) +
  
  plot_annotation(
    title = "Contract Characteristics and Customer Churn",
    subtitle = "Comparison of churn and retention across contract types",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(contract_analysis_plot)


# save the contract churn rate chart

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Churn.png"
  ),
  plot = contract_churn_plot,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the stacked bar chart

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Churn_Stacked.png"
  ),
  plot = contract_stacked_plot,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the chart showing each contract type's share of churn

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Churn_Contribution.png"
  ),
  plot = contract_churn_count_plot,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined contract chart

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Analysis.png"
  ),
  plot = contract_analysis_plot,
  width = 16,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all contract output files were saved

contract_files <- c(
  "Contract_Churn_Summary.csv",
  "Contract_Churn_Distribution.csv",
  "Contract_Churn.png",
  "Contract_Churn_Stacked.png",
  "Contract_Churn_Contribution.png",
  "Contract_Analysis.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, contract_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nContract churn analysis completed successfully.\n")

cat("Two contract summary tables exported.\n")

cat("Four contract visualizations exported at 300 DPI.\n")


# 12. payment methods and paperless billing against churn

# calculate churn rates for each payment method

payment_churn_summary <- calculate_group_churn(
  telco_data,
  "PaymentMethod"
)

cat("\nPayment method and churn summary:\n")

print(
  payment_churn_summary,
  width = Inf
)


# calculate churn rates for paperless billing

paperless_churn_summary <- calculate_group_churn(
  telco_data,
  "PaperlessBilling"
)

cat("\nPaperless billing and churn summary:\n")

print(
  paperless_churn_summary,
  width = Inf
)


# check whether the churn calculations are correct

stopifnot(
  nrow(payment_churn_summary) == 4,
  
  nrow(paperless_churn_summary) == 2,
  
  sum(payment_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(paperless_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(payment_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(paperless_churn_summary$Churned_Customers) ==
    churned_customers,
  
  all(abs(
    payment_churn_summary$Churn_Rate +
      payment_churn_summary$Retention_Rate - 100
  ) < 0.000001),
  
  all(abs(
    paperless_churn_summary$Churn_Rate +
      paperless_churn_summary$Retention_Rate - 100
  ) < 0.000001)
)


# find the difference between the highest and lowest churn rates

payment_churn_difference <- diff(
  range(payment_churn_summary$Churn_Rate)
)

paperless_churn_difference <- diff(
  range(paperless_churn_summary$Churn_Rate)
)

cat("\nPayment and billing churn rate differences:\n")

cat(
  "Payment method difference:",
  round(payment_churn_difference, 2),
  "percentage points\n"
)

cat(
  "Paperless billing difference:",
  round(paperless_churn_difference, 2),
  "percentage points\n"
)


# calculate how much each group contributes to total churn

payment_churn_summary <- payment_churn_summary %>%
  mutate(
    Share_of_All_Churn =
      Churned_Customers / churned_customers * 100
  )

paperless_churn_summary <- paperless_churn_summary %>%
  mutate(
    Share_of_All_Churn =
      Churned_Customers / churned_customers * 100
  )

stopifnot(
  abs(sum(payment_churn_summary$Share_of_All_Churn) -
        100) < 0.000001,
  
  abs(sum(paperless_churn_summary$Share_of_All_Churn) -
        100) < 0.000001
)


# save the payment method churn summary

write_csv(
  payment_churn_summary %>%
    mutate(
      across(
        c(
          Churn_Rate,
          Retention_Rate,
          Share_of_All_Churn
        ),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Payment_Method_Churn_Summary.csv"
  )
)


# save the paperless billing churn summary

write_csv(
  paperless_churn_summary %>%
    mutate(
      across(
        c(
          Churn_Rate,
          Retention_Rate,
          Share_of_All_Churn
        ),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Paperless_Billing_Churn_Summary.csv"
  )
)


# create a chart showing churn rates by payment method

payment_churn_plot <- create_churn_rate_plot(
  payment_churn_summary,
  "Customer Churn by Payment Method",
  "Payment method"
) +
  scale_x_discrete(
    labels = function(x) {
      gsub(" \\(", "\n(", x)
    }
  ) +
  theme(
    axis.text.x = element_text(
      size = 10,
      angle = 0,
      hjust = 0.5
    )
  )

print(payment_churn_plot)


# create a chart showing churn rates by paperless billing

paperless_churn_plot <- create_churn_rate_plot(
  paperless_churn_summary,
  "Customer Churn by Paperless Billing",
  "Uses paperless billing"
)

print(paperless_churn_plot)


# prepare the data for the payment method distribution chart

payment_distribution <- telco_data %>%
  count(
    PaymentMethod,
    Churn,
    name = "Frequency"
  ) %>%
  group_by(PaymentMethod) %>%
  mutate(
    Percentage = Frequency / sum(Frequency) * 100
  ) %>%
  ungroup()


# check whether the payment distribution calculations are correct

payment_validation <- payment_distribution %>%
  group_by(PaymentMethod) %>%
  summarise(
    Total_Percentage = sum(Percentage),
    .groups = "drop"
  )

stopifnot(
  sum(payment_distribution$Frequency) ==
    total_customers,
  
  all(abs(
    payment_validation$Total_Percentage - 100
  ) < 0.000001)
)


# create a stacked bar chart for payment methods

payment_stacked_plot <- ggplot(
  payment_distribution,
  aes(
    x = PaymentMethod,
    y = Percentage,
    fill = Churn
  )
) +
  
  geom_col(
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = sprintf("%.1f%%", Percentage)
    ),
    position = position_stack(vjust = 0.5),
    colour = "white",
    fontface = "bold",
    size = 3.5
  ) +
  
  scale_fill_manual(
    values = churn_colours,
    labels = c(
      "No" = "Retained",
      "Yes" = "Churned"
    )
  ) +
  
  scale_x_discrete(
    labels = function(x) {
      gsub(" \\(", "\n(", x)
    }
  ) +
  
  scale_y_continuous(
    breaks = seq(0, 100, 20),
    labels = scales::label_number(suffix = "%"),
    expand = expansion(mult = c(0, 0.02))
  ) +
  
  labs(
    title = "Retention and Churn by Payment Method",
    subtitle = "Percentage distribution within each payment category",
    x = "Payment method",
    y = "Percentage of customers",
    fill = "Customer status",
    caption = "Source: IBM Telco Customer Churn Dataset"
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank()
  )

print(payment_stacked_plot)


# combine the payment and billing charts

payment_billing_plot <- (
  payment_churn_plot | paperless_churn_plot
) +
  
  plot_layout(
    widths = c(1.5, 1)
  ) +
  
  plot_annotation(
    title = "Payment and Billing Characteristics and Churn",
    subtitle = "Comparison of group-specific churn rates",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(payment_billing_plot)


# save the payment method churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Payment_Method_Churn.png"
  ),
  plot = payment_churn_plot,
  width = 11,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the paperless billing churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Paperless_Billing_Churn.png"
  ),
  plot = paperless_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the stacked payment method chart

ggsave(
  filename = file.path(
    output_dir,
    "Payment_Method_Churn_Stacked.png"
  ),
  plot = payment_stacked_plot,
  width = 11,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined payment and billing chart

ggsave(
  filename = file.path(
    output_dir,
    "Payment_Billing_Churn.png"
  ),
  plot = payment_billing_plot,
  width = 18,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all payment and billing output files were saved

payment_billing_files <- c(
  "Payment_Method_Churn_Summary.csv",
  "Paperless_Billing_Churn_Summary.csv",
  "Payment_Method_Churn.png",
  "Paperless_Billing_Churn.png",
  "Payment_Method_Churn_Stacked.png",
  "Payment_Billing_Churn.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, payment_billing_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nPayment and billing churn analysis completed successfully.\n")

cat("Two payment and billing summary tables exported.\n")

cat("Four payment and billing visualizations exported at 300 DPI.\n")


# 13. internet service and phone service against churn

# calculate churn rates for each internet service type

internet_churn_summary <- calculate_group_churn(
  telco_data,
  "InternetService"
)

cat("\nInternet service and churn summary:\n")

print(
  internet_churn_summary,
  width = Inf
)


# calculate churn rates for phone service

phone_churn_summary <- calculate_group_churn(
  telco_data,
  "PhoneService"
)

cat("\nPhone service and churn summary:\n")

print(
  phone_churn_summary,
  width = Inf
)


# calculate churn rates based on multiple lines status

multiple_lines_churn_summary <- calculate_group_churn(
  telco_data,
  "MultipleLines"
)

cat("\nMultiple lines and churn summary:\n")

print(
  multiple_lines_churn_summary,
  width = Inf
)


# check whether all churn calculations are correct

stopifnot(
  nrow(internet_churn_summary) == 3,
  
  nrow(phone_churn_summary) == 2,
  
  nrow(multiple_lines_churn_summary) == 3,
  
  sum(internet_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(phone_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(multiple_lines_churn_summary$Total_Customers) ==
    total_customers,
  
  sum(internet_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(phone_churn_summary$Churned_Customers) ==
    churned_customers,
  
  sum(multiple_lines_churn_summary$Churned_Customers) ==
    churned_customers,
  
  all(abs(
    internet_churn_summary$Churn_Rate +
      internet_churn_summary$Retention_Rate - 100
  ) < 0.000001),
  
  all(abs(
    phone_churn_summary$Churn_Rate +
      phone_churn_summary$Retention_Rate - 100
  ) < 0.000001),
  
  all(abs(
    multiple_lines_churn_summary$Churn_Rate +
      multiple_lines_churn_summary$Retention_Rate - 100
  ) < 0.000001)
)


# find the difference between the highest and lowest churn rates

internet_churn_difference <- diff(
  range(internet_churn_summary$Churn_Rate)
)

phone_churn_difference <- diff(
  range(phone_churn_summary$Churn_Rate)
)

multiple_lines_churn_difference <- diff(
  range(multiple_lines_churn_summary$Churn_Rate)
)

cat("\nService-related churn rate differences:\n")

cat(
  "Internet service difference:",
  round(internet_churn_difference, 2),
  "percentage points\n"
)

cat(
  "Phone service difference:",
  round(phone_churn_difference, 2),
  "percentage points\n"
)

cat(
  "Multiple lines difference:",
  round(multiple_lines_churn_difference, 2),
  "percentage points\n"
)


# save the internet service churn summary

write_csv(
  internet_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Internet_Service_Churn_Summary.csv"
  )
)


# save the phone service churn summary

write_csv(
  phone_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Phone_Service_Churn_Summary.csv"
  )
)


# save the multiple lines churn summary

write_csv(
  multiple_lines_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Multiple_Lines_Churn_Summary.csv"
  )
)


# create a chart showing churn rates by internet service

internet_churn_plot <- create_churn_rate_plot(
  internet_churn_summary,
  "Customer Churn by Internet Service",
  "Internet service type"
) +
  scale_x_discrete(
    labels = c(
      "DSL" = "DSL",
      "Fiber optic" = "Fiber optic",
      "No" = "No internet\nservice"
    )
  )

print(internet_churn_plot)


# create a chart showing churn rates by phone service

phone_churn_plot <- create_churn_rate_plot(
  phone_churn_summary,
  "Customer Churn by Phone Service",
  "Has phone service"
)

print(phone_churn_plot)


# create a chart showing churn rates by multiple lines status

multiple_lines_churn_plot <- create_churn_rate_plot(
  multiple_lines_churn_summary,
  "Customer Churn by Multiple Lines",
  "Telephone line status"
) +
  scale_x_discrete(
    labels = c(
      "Yes" = "Multiple lines",
      "No" = "Single line",
      "No phone service" = "No phone\nservice"
    )
  )

print(multiple_lines_churn_plot)


# prepare the data for the internet service distribution chart

internet_distribution <- telco_data %>%
  count(
    InternetService,
    Churn,
    name = "Frequency"
  ) %>%
  group_by(InternetService) %>%
  mutate(
    Percentage = Frequency / sum(Frequency) * 100
  ) %>%
  ungroup()


# check whether the internet distribution calculations are correct

internet_validation <- internet_distribution %>%
  group_by(InternetService) %>%
  summarise(
    Total_Percentage = sum(Percentage),
    .groups = "drop"
  )

stopifnot(
  sum(internet_distribution$Frequency) ==
    total_customers,
  
  all(abs(
    internet_validation$Total_Percentage - 100
  ) < 0.000001)
)


# create a stacked bar chart for internet service

internet_stacked_plot <- ggplot(
  internet_distribution,
  aes(
    x = InternetService,
    y = Percentage,
    fill = Churn
  )
) +
  
  geom_col(
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = sprintf("%.1f%%", Percentage)
    ),
    position = position_stack(vjust = 0.5),
    colour = "white",
    fontface = "bold",
    size = 3.5
  ) +
  
  scale_fill_manual(
    values = churn_colours,
    labels = c(
      "No" = "Retained",
      "Yes" = "Churned"
    )
  ) +
  
  scale_x_discrete(
    labels = c(
      "DSL" = "DSL",
      "Fiber optic" = "Fiber optic",
      "No" = "No internet service"
    )
  ) +
  
  scale_y_continuous(
    breaks = seq(0, 100, 20),
    labels = scales::label_number(suffix = "%"),
    expand = expansion(mult = c(0, 0.02))
  ) +
  
  labs(
    title = "Retention and Churn by Internet Service",
    subtitle = "Percentage distribution within each service category",
    x = "Internet service type",
    y = "Percentage of customers",
    fill = "Customer status",
    caption = "Source: IBM Telco Customer Churn Dataset"
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank()
  )

print(internet_stacked_plot)


# combine the three service churn charts

service_churn_plot <- (
  internet_churn_plot |
    phone_churn_plot |
    multiple_lines_churn_plot
) +
  
  plot_annotation(
    title = "Telecommunication Services and Customer Churn",
    subtitle = "Comparison of group-specific churn rates",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(service_churn_plot)


# save the internet service churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Internet_Service_Churn.png"
  ),
  plot = internet_churn_plot,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the phone service churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Phone_Service_Churn.png"
  ),
  plot = phone_churn_plot,
  width = 8,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the multiple lines churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Multiple_Lines_Churn.png"
  ),
  plot = multiple_lines_churn_plot,
  width = 9,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the stacked internet service chart

ggsave(
  filename = file.path(
    output_dir,
    "Internet_Service_Churn_Stacked.png"
  ),
  plot = internet_stacked_plot,
  width = 10,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined service churn chart

ggsave(
  filename = file.path(
    output_dir,
    "Telecommunication_Services_Churn.png"
  ),
  plot = service_churn_plot,
  width = 24,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all service output files were saved

service_files <- c(
  "Internet_Service_Churn_Summary.csv",
  "Phone_Service_Churn_Summary.csv",
  "Multiple_Lines_Churn_Summary.csv",
  "Internet_Service_Churn.png",
  "Phone_Service_Churn.png",
  "Multiple_Lines_Churn.png",
  "Internet_Service_Churn_Stacked.png",
  "Telecommunication_Services_Churn.png"
)

stopifnot(
  all(
    file.exists(
      file.path(output_dir, service_files)
    )
  )
)


# print a message when the analysis is complete

cat("\nTelecommunication service churn analysis completed successfully.\n")

cat("Three service summary tables exported.\n")

cat("Five service visualizations exported at 300 DPI.\n")


# 14. additional services and customer churn

# list the additional services to analyse

additional_service_variables <- c(
  "OnlineSecurity",
  "OnlineBackup",
  "DeviceProtection",
  "TechSupport",
  "StreamingTV",
  "StreamingMovies"
)


# set simple names for each service

additional_service_labels <- c(
  "OnlineSecurity" = "Online Security",
  "OnlineBackup" = "Online Backup",
  "DeviceProtection" = "Device Protection",
  "TechSupport" = "Technical Support",
  "StreamingTV" = "Streaming TV",
  "StreamingMovies" = "Streaming Movies"
)


# set file names for the service charts

additional_service_filenames <- c(
  "OnlineSecurity" = "Online_Security",
  "OnlineBackup" = "Online_Backup",
  "DeviceProtection" = "Device_Protection",
  "TechSupport" = "Tech_Support",
  "StreamingTV" = "Streaming_TV",
  "StreamingMovies" = "Streaming_Movies"
)


# create lists to keep the summaries and charts

additional_service_summaries <- list()

additional_service_plots <- list()

additional_service_files <- character()


# analyse each service and create its churn chart

for (service in additional_service_variables) {
  
  # calculate churn rates for each service category
  
  service_summary <- calculate_group_churn(
    telco_data,
    service
  )
  
  # check whether the results are correct
  
  stopifnot(
    nrow(service_summary) == 3,
    
    setequal(
      service_summary$Category,
      c("Yes", "No", "No internet service")
    ),
    
    sum(service_summary$Total_Customers) ==
      total_customers,
    
    sum(service_summary$Churned_Customers) ==
      churned_customers,
    
    sum(service_summary$Retained_Customers) ==
      retained_customers,
    
    all(abs(
      service_summary$Churn_Rate +
        service_summary$Retention_Rate - 100
    ) < 0.000001)
  )
  
  # keep the summary for later use
  
  additional_service_summaries[[service]] <-
    service_summary
  
  # display the service summary
  
  cat(
    "\n",
    additional_service_labels[[service]],
    "and churn summary:\n"
  )
  
  print(
    service_summary,
    width = Inf
  )
  
  # create a chart showing churn rates for this service
  
  individual_service_plot <- create_churn_rate_plot(
    service_summary,
    paste(
      "Customer Churn by",
      additional_service_labels[[service]]
    ),
    "Subscription status"
  ) +
    scale_x_discrete(
      labels = c(
        "Yes" = "Subscribed",
        "No" = "Not subscribed",
        "No internet service" = "No internet\nservice"
      )
    )
  
  # keep the chart in the list
  
  additional_service_plots[[service]] <-
    individual_service_plot
  
  # display the chart
  
  print(individual_service_plot)
  
  # set the file name for the chart
  
  service_plot_filename <- paste0(
    additional_service_filenames[[service]],
    "_Churn.png"
  )
  
  # save the chart
  
  ggsave(
    filename = file.path(
      output_dir,
      service_plot_filename
    ),
    plot = individual_service_plot,
    width = 9,
    height = 6,
    units = "in",
    dpi = 300,
    bg = "white"
  )
  
  # add the file name to the list
  
  additional_service_files <- c(
    additional_service_files,
    service_plot_filename
  )
}


# combine all six service summaries into one table

additional_services_churn_summary <- bind_rows(
  additional_service_summaries,
  .id = "Service"
) %>%
  mutate(
    Service_Label = unname(
      additional_service_labels[Service]
    )
  ) %>%
  select(
    Service,
    Service_Label,
    everything()
  )

cat("\nCombined additional services churn summary:\n")

print(
  additional_services_churn_summary,
  n = Inf,
  width = Inf
)


# check whether the combined summary has all six services

stopifnot(
  nrow(additional_services_churn_summary) == 18,
  
  sum(
    additional_services_churn_summary$Total_Customers
  ) == total_customers * 6,
  
  sum(
    additional_services_churn_summary$Churned_Customers
  ) == churned_customers * 6
)


# calculate the total number of customers with internet service

internet_customer_count <- sum(
  telco_data$InternetService != "No"
)

internet_churned_count <- sum(
  telco_data$InternetService != "No" &
    telco_data$Churn == "Yes"
)

internet_customer_churn_rate <- (
  internet_churned_count / internet_customer_count
) * 100

cat(
  "\nInternet customers:",
  internet_customer_count,
  "\n"
)

cat(
  "Churned internet customers:",
  internet_churned_count,
  "\n"
)

cat(
  "Overall churn rate among internet customers:",
  round(internet_customer_churn_rate, 2),
  "%\n"
)


# compare customers who subscribe and do not subscribe to each service

# leave out customers who do not have internet service

additional_services_comparison <- 
  additional_services_churn_summary %>%
  filter(
    Category %in% c("Yes", "No")
  ) %>%
  select(
    Service,
    Service_Label,
    Category,
    Total_Customers,
    Churned_Customers,
    Churn_Rate
  ) %>%
  pivot_wider(
    names_from = Category,
    values_from = c(
      Total_Customers,
      Churned_Customers,
      Churn_Rate
    )
  ) %>%
  mutate(
    Churn_Rate_Difference =
      Churn_Rate_No - Churn_Rate_Yes
  ) %>%
  arrange(
    desc(Churn_Rate_Difference)
  )

cat("\nAdditional service subscription comparison:\n")

print(
  additional_services_comparison,
  n = Inf,
  width = Inf
)


# check whether the internet-only comparison is correct

stopifnot(
  nrow(additional_services_comparison) == 6,
  
  all(
    additional_services_comparison$Total_Customers_No +
      additional_services_comparison$Total_Customers_Yes ==
      internet_customer_count
  ),
  
  all(
    additional_services_comparison$Churned_Customers_No +
      additional_services_comparison$Churned_Customers_Yes ==
      internet_churned_count
  )
)


# save the combined additional services summary

write_csv(
  additional_services_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Additional_Services_Churn_Summary.csv"
  )
)


# save the comparison between subscribed and non-subscribed customers

write_csv(
  additional_services_comparison %>%
    mutate(
      across(
        starts_with("Churn_Rate"),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Additional_Services_Churn_Comparison.csv"
  )
)


# combine all six service charts into one figure

additional_services_combined_plot <- wrap_plots(
  additional_service_plots,
  ncol = 2
) +
  
  plot_annotation(
    title = "Additional Internet Services and Customer Churn",
    subtitle = "Comparison of group-specific churn rates",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 20
      )
    )
  )

print(additional_services_combined_plot)


# save the combined additional services chart

ggsave(
  filename = file.path(
    output_dir,
    "Additional_Services_Churn.png"
  ),
  plot = additional_services_combined_plot,
  width = 16,
  height = 18,
  units = "in",
  dpi = 300,
  bg = "white"
)


# prepare the data to compare internet customers only

additional_services_comparison_data <-
  additional_services_churn_summary %>%
  filter(
    Category %in% c("Yes", "No")
  ) %>%
  mutate(
    Subscription_Status = factor(
      Category,
      levels = c("No", "Yes"),
      labels = c("Not subscribed", "Subscribed")
    ),
    
    Service_Label = factor(
      Service_Label,
      levels =
        additional_services_comparison$Service_Label
    )
  )


# create a chart comparing churn rates by subscription status

additional_services_comparison_plot <- ggplot(
  additional_services_comparison_data,
  aes(
    x = Service_Label,
    y = Churn_Rate,
    fill = Subscription_Status
  )
) +
  
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  
  geom_text(
    aes(
      label = sprintf("%.1f%%", Churn_Rate)
    ),
    position = position_dodge(width = 0.8),
    vjust = -0.5,
    size = 3.5
  ) +
  
  geom_hline(
    yintercept = internet_customer_churn_rate,
    linetype = "dashed",
    colour = "grey35",
    linewidth = 0.8
  ) +
  
  scale_fill_manual(
    values = c(
      "Not subscribed" = "#CC79A7",
      "Subscribed" = "#009E73"
    )
  ) +
  
  scale_y_continuous(
    limits = c(0, 100),
    labels = scales::label_number(suffix = "%"),
    expand = expansion(mult = c(0, 0.08))
  ) +
  
  labs(
    title = "Additional Service Subscriptions and Churn",
    subtitle = paste0(
      "Internet customers only | Dashed line: ",
      round(internet_customer_churn_rate, 2),
      "% churn"
    ),
    x = "Additional internet service",
    y = "Customer churn rate (%)",
    fill = "Subscription status",
    caption = paste(
      "Customers without internet service are excluded.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.x = element_blank(),
    axis.text.x = element_text(
      angle = 25,
      hjust = 1
    )
  )

print(additional_services_comparison_plot)


# save the additional services comparison chart

ggsave(
  filename = file.path(
    output_dir,
    "Additional_Services_Churn_Comparison.png"
  ),
  plot = additional_services_comparison_plot,
  width = 13,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all additional service output files were saved

additional_service_files <- c(
  additional_service_files,
  "Additional_Services_Churn_Summary.csv",
  "Additional_Services_Churn_Comparison.csv",
  "Additional_Services_Churn.png",
  "Additional_Services_Churn_Comparison.png"
)

stopifnot(
  length(additional_service_files) == 10,
  
  all(
    file.exists(
      file.path(
        output_dir,
        additional_service_files
      )
    )
  )
)


# print a message when the analysis is complete

cat("\nAdditional services churn analysis completed successfully.\n")

cat("Six additional service variables analyzed.\n")

cat("Two additional service summary tables exported.\n")

cat("Eight additional service visualizations exported at 300 DPI.\n")


# 15. numerical correlation analysis

# prepare the data for correlation analysis

correlation_data <- telco_data %>%
  select(
    tenure,
    MonthlyCharges,
    TotalCharges,
    Churn
  ) %>%
  mutate(
    Churn_Binary = if_else(
      Churn == "Yes",
      1,
      0
    )
  ) %>%
  select(-Churn)


# check whether the correlation data is correct

stopifnot(
  nrow(correlation_data) == total_customers,
  
  ncol(correlation_data) == 4,
  
  all(
    sapply(correlation_data, is.numeric)
  ),
  
  !anyNA(correlation_data),
  
  all(
    correlation_data$Churn_Binary %in% c(0, 1)
  ),
  
  sum(correlation_data$Churn_Binary) ==
    churned_customers,
  
  all(
    sapply(correlation_data, sd) > 0
  )
)

cat("\nCorrelation data prepared successfully.\n")

print(
  head(correlation_data)
)


# calculate the Pearson correlation matrix

pearson_correlation <- cor(
  correlation_data,
  method = "pearson",
  use = "everything"
)

cat("\nPearson correlation matrix:\n")

print(
  round(pearson_correlation, 4)
)


# calculate the Spearman correlation matrix

spearman_correlation <- cor(
  correlation_data,
  method = "spearman",
  use = "everything"
)

cat("\nSpearman correlation matrix:\n")

print(
  round(spearman_correlation, 4)
)


# check whether both correlation matrices are valid

stopifnot(
  all(dim(pearson_correlation) == c(4, 4)),
  
  all(dim(spearman_correlation) == c(4, 4)),
  
  isSymmetric(pearson_correlation),
  
  isSymmetric(spearman_correlation),
  
  all(abs(
    diag(pearson_correlation) - 1
  ) < 0.000001),
  
  all(abs(
    diag(spearman_correlation) - 1
  ) < 0.000001),
  
  all(
    abs(pearson_correlation) <= 1.000001
  ),
  
  all(
    abs(spearman_correlation) <= 1.000001
  )
)


# compare the correlations of numerical variables with churn

churn_correlation_summary <- tibble(
  Variable = numeric_variables,
  
  Pearson_Correlation = as.numeric(
    pearson_correlation[
      numeric_variables,
      "Churn_Binary"
    ]
  ),
  
  Spearman_Correlation = as.numeric(
    spearman_correlation[
      numeric_variables,
      "Churn_Binary"
    ]
  )
) %>%
  mutate(
    Direction = case_when(
      Pearson_Correlation > 0 ~ "Positive",
      Pearson_Correlation < 0 ~ "Negative",
      TRUE ~ "Zero"
    ),
    
    Absolute_Pearson = abs(
      Pearson_Correlation
    )
  ) %>%
  arrange(
    desc(Absolute_Pearson)
  )

cat("\nNumerical predictor correlations with churn:\n")

print(
  churn_correlation_summary,
  width = Inf
)


# find numerical predictors with high correlations

predictor_correlation <- pearson_correlation[
  numeric_variables,
  numeric_variables
]

high_correlation_indices <- which(
  abs(predictor_correlation) >= 0.70 &
    upper.tri(predictor_correlation),
  arr.ind = TRUE
)

high_correlation_pairs <- tibble(
  Variable_1 = rownames(
    predictor_correlation
  )[high_correlation_indices[, 1]],
  
  Variable_2 = colnames(
    predictor_correlation
  )[high_correlation_indices[, 2]],
  
  Pearson_Correlation = as.numeric(
    predictor_correlation[
      high_correlation_indices
    ]
  )
)

cat("\nNumerical predictor pairs with absolute correlation >= 0.70:\n")

print(
  high_correlation_pairs,
  width = Inf
)


# save the Pearson correlation matrix

pearson_correlation_table <- as.data.frame(
  round(pearson_correlation, 4)
) %>%
  tibble::rownames_to_column(
    var = "Variable"
  )

write_csv(
  pearson_correlation_table,
  file.path(
    output_dir,
    "Pearson_Correlation_Matrix.csv"
  )
)


# save the Spearman correlation matrix

spearman_correlation_table <- as.data.frame(
  round(spearman_correlation, 4)
) %>%
  tibble::rownames_to_column(
    var = "Variable"
  )

write_csv(
  spearman_correlation_table,
  file.path(
    output_dir,
    "Spearman_Correlation_Matrix.csv"
  )
)


# save the numerical correlations with churn

write_csv(
  churn_correlation_summary %>%
    mutate(
      across(
        where(is.numeric),
        ~ round(.x, 4)
      )
    ),
  file.path(
    output_dir,
    "Numerical_Churn_Correlations.csv"
  )
)


# save the pairs of highly correlated predictors

write_csv(
  high_correlation_pairs %>%
    mutate(
      Pearson_Correlation = round(
        Pearson_Correlation,
        4
      )
    ),
  file.path(
    output_dir,
    "Highly_Correlated_Numerical_Predictors.csv"
  )
)


# set readable names for the correlation heatmaps

correlation_labels <- c(
  "tenure" = "Tenure",
  "MonthlyCharges" = "Monthly Charges",
  "TotalCharges" = "Total Charges",
  "Churn_Binary" = "Churn (0/1)"
)


# create a function to draw correlation heatmaps

create_correlation_heatmap <- function(
    correlation_matrix,
    plot_title,
    plot_subtitle
) {
  
  heatmap_data <- as.data.frame(
    as.table(correlation_matrix),
    stringsAsFactors = FALSE
  )
  
  names(heatmap_data) <- c(
    "Variable_1",
    "Variable_2",
    "Correlation"
  )
  
  heatmap_data <- heatmap_data %>%
    mutate(
      Variable_1 = factor(
        Variable_1,
        levels = rev(
          rownames(correlation_matrix)
        )
      ),
      
      Variable_2 = factor(
        Variable_2,
        levels = colnames(correlation_matrix)
      )
    )
  
  ggplot(
    heatmap_data,
    aes(
      x = Variable_2,
      y = Variable_1,
      fill = Correlation
    )
  ) +
    
    geom_tile(
      colour = "white",
      linewidth = 1
    ) +
    
    geom_text(
      aes(
        label = sprintf(
          "%.2f",
          Correlation
        ),
        
        colour = abs(Correlation) >= 0.65
      ),
      size = 5,
      fontface = "bold"
    ) +
    
    scale_colour_manual(
      values = c(
        "TRUE" = "white",
        "FALSE" = "black"
      ),
      guide = "none"
    ) +
    
    scale_fill_gradient2(
      low = "#B2182B",
      mid = "#FFFFFF",
      high = "#2166AC",
      midpoint = 0,
      limits = c(-1, 1),
      breaks = seq(-1, 1, 0.5),
      name = "Correlation"
    ) +
    
    scale_x_discrete(
      labels = correlation_labels
    ) +
    
    scale_y_discrete(
      labels = correlation_labels
    ) +
    
    coord_fixed() +
    
    labs(
      title = plot_title,
      subtitle = plot_subtitle,
      x = NULL,
      y = NULL,
      caption = "Source: IBM Telco Customer Churn Dataset"
    ) +
    
    eda_theme +
    
    theme(
      panel.grid = element_blank(),
      
      axis.text.x = element_text(
        angle = 30,
        hjust = 1
      ),
      
      legend.position = "right"
    )
}


# create the Pearson correlation heatmap

pearson_heatmap <- create_correlation_heatmap(
  pearson_correlation,
  "Pearson Correlation Heatmap",
  "Linear associations between numerical variables and churn"
)

print(pearson_heatmap)


# create the Spearman correlation heatmap

spearman_heatmap <- create_correlation_heatmap(
  spearman_correlation,
  "Spearman Correlation Heatmap",
  "Rank-based associations between numerical variables and churn"
)

print(spearman_heatmap)


# put both correlation heatmaps together

correlation_comparison_plot <- (
  pearson_heatmap | spearman_heatmap
) +
  
  plot_annotation(
    title = "Numerical Correlation Analysis",
    subtitle = "Comparison of Pearson and Spearman correlation methods",
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 18
      )
    )
  )

print(correlation_comparison_plot)


# create a chart showing numerical correlations with churn

numerical_churn_correlation_plot <- ggplot(
  churn_correlation_summary,
  aes(
    x = reorder(
      Variable,
      Pearson_Correlation
    ),
    y = Pearson_Correlation,
    fill = Direction
  )
) +
  
  geom_col(
    width = 0.6
  ) +
  
  geom_hline(
    yintercept = 0,
    colour = "grey30",
    linewidth = 0.6
  ) +
  
  geom_text(
    aes(
      label = sprintf(
        "%.3f",
        Pearson_Correlation
      ),
      
      hjust = if_else(
        Pearson_Correlation >= 0,
        -0.2,
        1.2
      )
    ),
    fontface = "bold",
    size = 4
  ) +
  
  scale_fill_manual(
    values = c(
      "Positive" = "#2166AC",
      "Negative" = "#B2182B",
      "Zero" = "grey60"
    )
  ) +
  
  scale_x_discrete(
    labels = correlation_labels
  ) +
  
  scale_y_continuous(
    limits = c(-1, 1),
    breaks = seq(-1, 1, 0.25)
  ) +
  
  coord_flip() +
  
  labs(
    title = "Numerical Predictor Correlations with Churn",
    subtitle = "Pearson correlations with binary-encoded churn",
    x = "Numerical predictor",
    y = "Correlation coefficient",
    fill = "Direction",
    caption = paste(
      "Churn encoding: No = 0, Yes = 1.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme

print(numerical_churn_correlation_plot)


# save the Pearson correlation heatmap

ggsave(
  filename = file.path(
    output_dir,
    "Pearson_Correlation_Heatmap.png"
  ),
  plot = pearson_heatmap,
  width = 9,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the Spearman correlation heatmap

ggsave(
  filename = file.path(
    output_dir,
    "Spearman_Correlation_Heatmap.png"
  ),
  plot = spearman_heatmap,
  width = 9,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined correlation heatmaps

ggsave(
  filename = file.path(
    output_dir,
    "Correlation_Comparison.png"
  ),
  plot = correlation_comparison_plot,
  width = 18,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the chart showing numerical correlations with churn

ggsave(
  filename = file.path(
    output_dir,
    "Numerical_Churn_Correlations.png"
  ),
  plot = numerical_churn_correlation_plot,
  width = 10,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check that all output files were saved

correlation_files <- c(
  "Pearson_Correlation_Matrix.csv",
  "Spearman_Correlation_Matrix.csv",
  "Numerical_Churn_Correlations.csv",
  "Highly_Correlated_Numerical_Predictors.csv",
  "Pearson_Correlation_Heatmap.png",
  "Spearman_Correlation_Heatmap.png",
  "Correlation_Comparison.png",
  "Numerical_Churn_Correlations.png"
)

stopifnot(
  all(
    file.exists(
      file.path(
        output_dir,
        correlation_files
      )
    )
  )
)


# print a message when the analysis is finished

cat("\nNumerical correlation analysis completed successfully.\n")

cat("Pearson and Spearman correlation matrices calculated.\n")

cat("Four correlation summary tables exported.\n")

cat("Four correlation visualizations exported at 300 DPI.\n")


# 16. engineered features and customer churn

# prepare a temporary dataset for the engineered feature analysis

# use the same feature definitions from Member 2's script:
# R_Scripts/02_Feature_Engineering.R
# the original cleaned and modelling datasets will not be changed.

engineered_eda_data <- telco_data


# create the TenureGroup feature

engineered_eda_data$TenureGroup <- cut(
  engineered_eda_data$tenure,
  breaks = c(-Inf, 12, 24, 48, Inf),
  labels = c(
    "0-12 Months",
    "13-24 Months",
    "25-48 Months",
    "49+ Months"
  )
)


# create the TotalServices feature

engineered_service_columns <- c(
  "PhoneService",
  "MultipleLines",
  "OnlineSecurity",
  "OnlineBackup",
  "DeviceProtection",
  "TechSupport",
  "StreamingTV",
  "StreamingMovies"
)

engineered_eda_data$TotalServices <- rowSums(
  engineered_eda_data[engineered_service_columns] == "Yes"
) + as.integer(
  engineered_eda_data$InternetService != "No"
)


# create the AutomaticPayment feature

engineered_eda_data$AutomaticPayment <- ifelse(
  engineered_eda_data$PaymentMethod %in% c(
    "Bank transfer (automatic)",
    "Credit card (automatic)"
  ),
  "Yes",
  "No"
)

engineered_eda_data$AutomaticPayment <- factor(
  engineered_eda_data$AutomaticPayment,
  levels = c("No", "Yes")
)


# create the FamilyStatus feature

engineered_eda_data$FamilyStatus <- case_when(
  
  engineered_eda_data$Partner == "No" &
    engineered_eda_data$Dependents == "No" ~
    "No Partner or Dependents",
  
  engineered_eda_data$Partner == "Yes" &
    engineered_eda_data$Dependents == "No" ~
    "Partner Only",
  
  engineered_eda_data$Partner == "No" &
    engineered_eda_data$Dependents == "Yes" ~
    "Dependents Only",
  
  engineered_eda_data$Partner == "Yes" &
    engineered_eda_data$Dependents == "Yes" ~
    "Partner and Dependents",
  
  TRUE ~ NA_character_
)

engineered_eda_data$FamilyStatus <- factor(
  engineered_eda_data$FamilyStatus
)


# list the engineered features used in this analysis

engineered_variables <- c(
  "TenureGroup",
  "TotalServices",
  "AutomaticPayment",
  "FamilyStatus"
)


# check whether the new features were created correctly

stopifnot(
  nrow(engineered_eda_data) == total_customers,
  
  ncol(engineered_eda_data) ==
    ncol(telco_data) + 4,
  
  all(
    engineered_variables %in%
      names(engineered_eda_data)
  ),
  
  !anyNA(
    engineered_eda_data[engineered_variables]
  ),
  
  all(
    engineered_eda_data$TotalServices >= 0
  ),
  
  all(
    engineered_eda_data$TotalServices <= 9
  ),
  
  all(
    engineered_eda_data$TotalServices ==
      floor(engineered_eda_data$TotalServices)
  ),
  
  all(
    sapply(
      names(telco_data),
      function(column_name) {
        identical(
          engineered_eda_data[[column_name]],
          telco_data[[column_name]]
        )
      }
    )
  )
)

cat("\nEngineered feature validation completed successfully.\n")

cat("Temporary engineered EDA dataset dimensions:\n")

print(
  dim(engineered_eda_data)
)

cat("\nEngineered feature distributions:\n")

for (feature in engineered_variables) {
  
  cat("\nFeature:", feature, "\n")
  
  print(
    table(engineered_eda_data[[feature]])
  )
}


# set readable names for the engineered features

engineered_feature_labels <- c(
  "TenureGroup" = "Tenure Group",
  "TotalServices" = "Total Services",
  "AutomaticPayment" = "Automatic Payment",
  "FamilyStatus" = "Family Status"
)


# create lists to store the summaries and charts

engineered_feature_summaries <- list()

engineered_feature_plots <- list()

engineered_feature_files <- character()


# calculate churn rates and create charts for each feature

for (feature in engineered_variables) {
  
  # calculate the churn summary for each feature
  
  feature_summary <- calculate_group_churn(
    engineered_eda_data,
    feature
  )
  
  # check the calculations for each feature
  
  stopifnot(
    sum(feature_summary$Total_Customers) ==
      total_customers,
    
    sum(feature_summary$Churned_Customers) ==
      churned_customers,
    
    sum(feature_summary$Retained_Customers) ==
      retained_customers,
    
    all(abs(
      feature_summary$Churn_Rate +
        feature_summary$Retention_Rate - 100
    ) < 0.000001)
  )
  
  # save the summary in the list
  
  engineered_feature_summaries[[feature]] <-
    feature_summary
  
  # display the summary
  
  cat(
    "\n",
    engineered_feature_labels[[feature]],
    "and churn summary:\n"
  )
  
  print(
    feature_summary,
    width = Inf
  )
  
  # create a churn chart for the feature
  
  feature_plot <- create_churn_rate_plot(
    feature_summary,
    paste(
      "Customer Churn by",
      engineered_feature_labels[[feature]]
    ),
    engineered_feature_labels[[feature]]
  )
  
  # keep the tenure groups in their original order
  
  if (feature == "TenureGroup") {
    
    feature_plot <- feature_plot +
      aes(x = Category)
  }
  
  # arrange the total services in numerical order
  
  if (feature == "TotalServices") {
    
    feature_plot <- feature_plot +
      aes(
        x = factor(
          Category,
          levels = sort(unique(Category))
        )
      )
  }
  
  # make the family status labels easier to read
  
  if (feature == "FamilyStatus") {
    
    feature_plot <- feature_plot +
      scale_x_discrete(
        labels = function(x) {
          stringr::str_wrap(x, width = 15)
        }
      ) +
      theme(
        axis.text.x = element_text(
          size = 10
        )
      )
  }
  
  # add the chart to the list
  
  engineered_feature_plots[[feature]] <-
    feature_plot
  
  # display the chart
  
  print(feature_plot)
  
  # set the output file name
  
  feature_plot_filename <- paste0(
    "Engineered_",
    feature,
    "_Churn.png"
  )
  
  # save the chart
  
  ggsave(
    filename = file.path(
      output_dir,
      feature_plot_filename
    ),
    plot = feature_plot,
    width = 10,
    height = 6,
    units = "in",
    dpi = 300,
    bg = "white"
  )
  
  # add the saved file name to the list
  
  engineered_feature_files <- c(
    engineered_feature_files,
    feature_plot_filename
  )
}


# combine the summary tables for all engineered features

engineered_features_churn_summary <- bind_rows(
  lapply(
    engineered_feature_summaries,
    function(summary_data) {
      
      summary_data %>%
        mutate(
          Category = as.character(Category)
        )
    }
  ),
  .id = "Feature"
) %>%
  mutate(
    Feature_Label = unname(
      engineered_feature_labels[Feature]
    )
  ) %>%
  select(
    Feature,
    Feature_Label,
    everything()
  )

cat("\nCombined engineered features churn summary:\n")

print(
  engineered_features_churn_summary,
  n = Inf,
  width = Inf
)


# check the combined summary results

stopifnot(
  sum(
    engineered_features_churn_summary$Total_Customers
  ) == total_customers * 4,
  
  sum(
    engineered_features_churn_summary$Churned_Customers
  ) == churned_customers * 4
)


# compare the highest and lowest churn rates for each feature

engineered_features_comparison <-
  engineered_features_churn_summary %>%
  group_by(
    Feature,
    Feature_Label
  ) %>%
  summarise(
    Number_of_Categories = n(),
    
    Highest_Churn_Category =
      Category[which.max(Churn_Rate)],
    
    Highest_Churn_Rate = max(Churn_Rate),
    
    Lowest_Churn_Category =
      Category[which.min(Churn_Rate)],
    
    Lowest_Churn_Rate = min(Churn_Rate),
    
    Churn_Rate_Difference =
      max(Churn_Rate) - min(Churn_Rate),
    
    .groups = "drop"
  ) %>%
  arrange(
    desc(Churn_Rate_Difference)
  )

cat("\nEngineered feature churn rate differences:\n")

print(
  engineered_features_comparison,
  width = Inf
)


# calculate total services statistics for each churn group

total_services_statistics <- engineered_eda_data %>%
  group_by(Churn) %>%
  summarise(
    Total_Customers = n(),
    
    Mean_TotalServices = mean(TotalServices),
    
    Median_TotalServices = median(TotalServices),
    
    SD_TotalServices = sd(TotalServices),
    
    Minimum = min(TotalServices),
    
    Q1 = quantile(TotalServices, 0.25),
    
    Q3 = quantile(TotalServices, 0.75),
    
    Maximum = max(TotalServices),
    
    IQR = IQR(TotalServices),
    
    .groups = "drop"
  )

cat("\nTotal services statistics by churn status:\n")

print(
  total_services_statistics,
  width = Inf
)

stopifnot(
  nrow(total_services_statistics) == 2,
  
  sum(total_services_statistics$Total_Customers) ==
    total_customers
)


# save the combined engineered feature summary

write_csv(
  engineered_features_churn_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Engineered_Features_Churn_Summary.csv"
  )
)


# save the comparison table for engineered features

write_csv(
  engineered_features_comparison %>%
    mutate(
      across(
        c(
          Highest_Churn_Rate,
          Lowest_Churn_Rate,
          Churn_Rate_Difference
        ),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Engineered_Features_Churn_Comparison.csv"
  )
)


# save the total services statistics

write_csv(
  total_services_statistics %>%
    mutate(
      across(
        -c(Churn, Total_Customers),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Engineered_TotalServices_Statistics.csv"
  )
)


# combine the four engineered feature charts

engineered_features_combined_plot <- wrap_plots(
  engineered_feature_plots,
  ncol = 2
) +
  
  plot_annotation(
    title = "Engineered Features and Customer Churn",
    subtitle = paste(
      "Full cleaned dataset using",
      "Member 2's feature definitions"
    ),
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 20
      )
    )
  )

print(engineered_features_combined_plot)


# save the combined chart

ggsave(
  filename = file.path(
    output_dir,
    "Engineered_Features_Churn.png"
  ),
  plot = engineered_features_combined_plot,
  width = 18,
  height = 13,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check that all output files were saved

engineered_feature_files <- c(
  engineered_feature_files,
  "Engineered_Features_Churn_Summary.csv",
  "Engineered_Features_Churn_Comparison.csv",
  "Engineered_TotalServices_Statistics.csv",
  "Engineered_Features_Churn.png"
)

stopifnot(
  length(engineered_feature_files) == 8,
  
  all(
    file.exists(
      file.path(
        output_dir,
        engineered_feature_files
      )
    )
  )
)


# print a message when the analysis is finished

cat("\nEngineered feature churn analysis completed successfully.\n")

cat("Member 2's four feature definitions reproduced.\n")

cat("Three engineered feature summary tables exported.\n")

cat("Five engineered feature visualizations exported at 300 DPI.\n")

cat("Original cleaned and modelling datasets remain unchanged.\n")


# 17. multivariate exploratory data analysis

# prepare a temporary dataset for multivariate analysis

multivariate_eda_data <- engineered_eda_data %>%
  mutate(
    Contract = factor(
      Contract,
      levels = c(
        "Month-to-month",
        "One year",
        "Two year"
      )
    ),
    
    InternetService = factor(
      InternetService,
      levels = c(
        "DSL",
        "Fiber optic",
        "No"
      )
    ),
    
    MonthlyChargeRange = cut(
      MonthlyCharges,
      breaks = c(0, 20, 40, 60, 80, 100, Inf),
      labels = c(
        "Under 20",
        "20 to <40",
        "40 to <60",
        "60 to <80",
        "80 to <100",
        "100 and above"
      ),
      right = FALSE,
      include.lowest = TRUE
    )
  )


# check whether the temporary dataset is ready for analysis

stopifnot(
  nrow(multivariate_eda_data) == total_customers,
  
  !anyNA(
    multivariate_eda_data[c(
      "Contract",
      "TenureGroup",
      "InternetService",
      "MonthlyChargeRange",
      "PaymentMethod",
      "Churn"
    )]
  ),
  
  sum(multivariate_eda_data$Churn == "Yes") ==
    churned_customers
)


# create a function to calculate churn for combinations of two variables

calculate_joint_churn <- function(
    data,
    variable_1,
    variable_2
) {
  
  data %>%
    group_by(
      Category_1 = .data[[variable_1]],
      Category_2 = .data[[variable_2]]
    ) %>%
    summarise(
      Total_Customers = n(),
      
      Churned_Customers = sum(
        Churn == "Yes"
      ),
      
      Retained_Customers = sum(
        Churn == "No"
      ),
      
      Churn_Rate =
        Churned_Customers / Total_Customers * 100,
      
      Retention_Rate =
        Retained_Customers / Total_Customers * 100,
      
      .groups = "drop"
    ) %>%
    mutate(
      Small_Group = Total_Customers < 30
    )
}


# create a function to check the joint churn calculations

validate_joint_churn <- function(summary_data) {
  
  stopifnot(
    sum(summary_data$Total_Customers) ==
      total_customers,
    
    sum(summary_data$Churned_Customers) ==
      churned_customers,
    
    sum(summary_data$Retained_Customers) ==
      retained_customers,
    
    all(
      summary_data$Total_Customers ==
        summary_data$Churned_Customers +
        summary_data$Retained_Customers
    ),
    
    all(abs(
      summary_data$Churn_Rate +
        summary_data$Retention_Rate - 100
    ) < 0.000001),
    
    all(summary_data$Churn_Rate >= 0),
    
    all(summary_data$Churn_Rate <= 100)
  )
  
  invisible(TRUE)
}


# check how contract type and tenure group relate to churn

contract_tenure_summary <- calculate_joint_churn(
  multivariate_eda_data,
  "TenureGroup",
  "Contract"
)

validate_joint_churn(
  contract_tenure_summary
)

cat("\nContract type and tenure group churn summary:\n")

print(
  contract_tenure_summary,
  n = Inf,
  width = Inf
)


# check how internet service and monthly charges relate to churn

internet_charges_summary <- calculate_joint_churn(
  multivariate_eda_data,
  "MonthlyChargeRange",
  "InternetService"
)

validate_joint_churn(
  internet_charges_summary
)

cat("\nInternet service and monthly charges churn summary:\n")

print(
  internet_charges_summary,
  n = Inf,
  width = Inf
)


# check how contract type and payment method relate to churn

contract_payment_summary <- calculate_joint_churn(
  multivariate_eda_data,
  "PaymentMethod",
  "Contract"
)

validate_joint_churn(
  contract_payment_summary
)

cat("\nContract type and payment method churn summary:\n")

print(
  contract_payment_summary,
  n = Inf,
  width = Inf
)


# find combinations with fewer than 30 customers

cat("\nSmall contract and tenure groups:\n")

print(
  contract_tenure_summary %>%
    filter(Small_Group),
  n = Inf,
  width = Inf
)

cat("\nSmall internet and charge groups:\n")

print(
  internet_charges_summary %>%
    filter(Small_Group),
  n = Inf,
  width = Inf
)

cat("\nSmall contract and payment groups:\n")

print(
  contract_payment_summary %>%
    filter(Small_Group),
  n = Inf,
  width = Inf
)


# create a function to draw heatmaps for the combined churn results

create_joint_churn_heatmap <- function(
    summary_data,
    plot_title,
    x_label,
    y_label
) {
  
  ggplot(
    summary_data,
    aes(
      x = Category_1,
      y = Category_2,
      fill = Churn_Rate
    )
  ) +
    
    geom_tile(
      colour = "white",
      linewidth = 1
    ) +
    
    geom_text(
      aes(
        label = paste0(
          sprintf("%.1f%%", Churn_Rate),
          "\n(n = ",
          scales::comma(Total_Customers),
          ")",
          if_else(Small_Group, "*", "")
        ),
        
        colour = Churn_Rate >= 55
      ),
      size = 3.8,
      fontface = "bold",
      lineheight = 0.95
    ) +
    
    scale_colour_manual(
      values = c(
        "TRUE" = "white",
        "FALSE" = "black"
      ),
      guide = "none"
    ) +
    
    scale_fill_gradient(
      low = "#FFF5EB",
      high = "#A63603",
      limits = c(0, 100),
      breaks = seq(0, 100, 20),
      labels = scales::label_number(
        suffix = "%"
      ),
      name = "Churn rate"
    ) +
    
    scale_x_discrete(
      labels = function(x) {
        stringr::str_wrap(x, width = 18)
      },
      drop = FALSE
    ) +
    
    scale_y_discrete(
      labels = function(x) {
        stringr::str_wrap(x, width = 20)
      },
      drop = FALSE
    ) +
    
    labs(
      title = plot_title,
      
      subtitle = paste0(
        "Overall dataset churn rate: ",
        round(overall_churn_rate, 2),
        "%"
      ),
      
      x = x_label,
      y = y_label,
      
      caption = paste(
        "n = customers within each combination.",
        "\n* indicates fewer than 30 customers.",
        "\nBlank cells indicate unobserved combinations.",
        "\nSource: IBM Telco Customer Churn Dataset"
      )
    ) +
    
    eda_theme +
    
    theme(
      panel.grid = element_blank(),
      
      axis.text.x = element_text(
        angle = 0,
        hjust = 0.5,
        size = 10
      ),
      
      legend.position = "right"
    )
}


# create the contract and tenure heatmap

contract_tenure_heatmap <- create_joint_churn_heatmap(
  contract_tenure_summary,
  "Customer Churn by Contract and Tenure Group",
  "Tenure group",
  "Contract type"
)

print(contract_tenure_heatmap)


# create the internet service and monthly charges heatmap

internet_charges_heatmap <- create_joint_churn_heatmap(
  internet_charges_summary,
  "Customer Churn by Internet Service and Monthly Charges",
  "Monthly charge range",
  "Internet service type"
) +
  
  scale_y_discrete(
    labels = c(
      "DSL" = "DSL",
      "Fiber optic" = "Fiber optic",
      "No" = "No internet service"
    ),
    drop = FALSE
  )

print(internet_charges_heatmap)


# create the contract and payment method heatmap

contract_payment_heatmap <- create_joint_churn_heatmap(
  contract_payment_summary,
  "Customer Churn by Contract and Payment Method",
  "Payment method",
  "Contract type"
)

print(contract_payment_heatmap)


# save the contract and tenure summary

write_csv(
  contract_tenure_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Contract_Tenure_Churn_Summary.csv"
  )
)


# save the internet service and monthly charges summary

write_csv(
  internet_charges_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Internet_Monthly_Charges_Churn_Summary.csv"
  )
)


# save the contract and payment method summary

write_csv(
  contract_payment_summary %>%
    mutate(
      across(
        c(Churn_Rate, Retention_Rate),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "Contract_Payment_Churn_Summary.csv"
  )
)


# combine the three multivariate heatmaps

multivariate_combined_plot <- (
  contract_tenure_heatmap /
    internet_charges_heatmap /
    contract_payment_heatmap
) +
  
  plot_annotation(
    title = "Multivariate Exploratory Analysis of Customer Churn",
    
    subtitle = paste(
      "Joint relationships between customer characteristics",
      "and churn"
    ),
    
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 20
      )
    )
  )

print(multivariate_combined_plot)


# save the contract and tenure heatmap

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Tenure_Churn_Heatmap.png"
  ),
  plot = contract_tenure_heatmap,
  width = 11,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the internet service and monthly charges heatmap

ggsave(
  filename = file.path(
    output_dir,
    "Internet_Monthly_Charges_Churn_Heatmap.png"
  ),
  plot = internet_charges_heatmap,
  width = 14,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the contract and payment method heatmap

ggsave(
  filename = file.path(
    output_dir,
    "Contract_Payment_Churn_Heatmap.png"
  ),
  plot = contract_payment_heatmap,
  width = 12,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the combined multivariate chart

ggsave(
  filename = file.path(
    output_dir,
    "Multivariate_Churn_Analysis.png"
  ),
  plot = multivariate_combined_plot,
  width = 15,
  height = 21,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check that all multivariate output files were saved

multivariate_files <- c(
  "Contract_Tenure_Churn_Summary.csv",
  "Internet_Monthly_Charges_Churn_Summary.csv",
  "Contract_Payment_Churn_Summary.csv",
  "Contract_Tenure_Churn_Heatmap.png",
  "Internet_Monthly_Charges_Churn_Heatmap.png",
  "Contract_Payment_Churn_Heatmap.png",
  "Multivariate_Churn_Analysis.png"
)

stopifnot(
  length(multivariate_files) == 7,
  
  all(
    file.exists(
      file.path(
        output_dir,
        multivariate_files
      )
    )
  )
)


# print a message when the analysis is finished

cat("\nMultivariate exploratory analysis completed successfully.\n")

cat("Three joint customer characteristic analyses completed.\n")

cat("Three multivariate summary tables exported.\n")

cat("Four multivariate visualizations exported at 300 DPI.\n")


# 18. chi-square tests and cramer's v effect sizes


# set the significance level and simulation settings

significance_level <- 0.05

chi_square_simulations <- 10000

set.seed(42)


# prepare temporary data for categorical tests

categorical_test_data <- engineered_eda_data %>%
  mutate(
    SeniorCitizen = factor(
      SeniorCitizen,
      levels = c(0, 1),
      labels = c(
        "Non-senior citizen",
        "Senior citizen"
      )
    ),
    
    TotalServices = factor(TotalServices),
    
    Churn = factor(
      Churn,
      levels = c("No", "Yes")
    )
  )


# select all categorical variables for testing

statistical_categorical_variables <- c(
  categorical_variables,
  engineered_variables
)

stopifnot(
  length(statistical_categorical_variables) == 20,
  
  length(unique(statistical_categorical_variables)) ==
    20,
  
  all(
    statistical_categorical_variables %in%
      names(categorical_test_data)
  ),
  
  nrow(categorical_test_data) == total_customers,
  
  !anyNA(
    categorical_test_data[
      c(statistical_categorical_variables, "Churn")
    ]
  )
)


# create a function to describe cramer's v values

interpret_cramers_v <- function(value) {
  
  case_when(
    value < 0.10 ~ "Negligible",
    value < 0.30 ~ "Small",
    value < 0.50 ~ "Medium",
    TRUE ~ "Large"
  )
}


# create a function to run categorical association tests

run_categorical_association_test <- function(
    data,
    variable
) {
  
  # create the observed frequency table
  
  observed_table <- table(
    droplevels(factor(data[[variable]])),
    droplevels(factor(data$Churn)),
    dnn = c("Category", "Churn")
  )
  
  # check the frequency table
  
  stopifnot(
    nrow(observed_table) >= 2,
    ncol(observed_table) == 2,
    sum(observed_table) == nrow(data),
    all(rowSums(observed_table) > 0),
    all(colSums(observed_table) > 0)
  )
  
  # run the pearson chi-square test and check expected frequencies
  
  chi_test <- suppressWarnings(
    chisq.test(
      observed_table,
      correct = FALSE
    )
  )
  
  # get the expected frequencies
  
  expected_table <- chi_test$expected
  
  minimum_expected <- min(expected_table)
  
  cells_below_five <- sum(
    expected_table < 5
  )
  
  percentage_expected_at_least_five <- mean(
    expected_table >= 5
  ) * 100
  
  # check whether the expected frequency conditions are met
  
  assumptions_met <- (
    minimum_expected >= 1 &&
      percentage_expected_at_least_five >= 80
  )
  
  # choose the p-value calculation based on the frequency check
  
  if (assumptions_met) {
    
    selected_p_value <- chi_test$p.value
    
    test_method <- "Pearson Chi-square"
    
  } else {
    
    simulated_test <- chisq.test(
      observed_table,
      correct = FALSE,
      simulate.p.value = TRUE,
      B = chi_square_simulations
    )
    
    selected_p_value <- simulated_test$p.value
    
    test_method <- "Monte Carlo Chi-square"
  }
  
  # get the chi-square statistic
  
  chi_square_statistic <- as.numeric(
    chi_test$statistic
  )
  
  # calculate the degrees of freedom
  
  degrees_of_freedom <- (
    nrow(observed_table) - 1
  ) * (
    ncol(observed_table) - 1
  )
  
  # calculate cramer's v
  
  cramers_v <- sqrt(
    chi_square_statistic /
      (
        sum(observed_table) *
          min(
            nrow(observed_table) - 1,
            ncol(observed_table) - 1
          )
      )
  )
  
  # collect the test results in one table
  
  test_summary <- tibble(
    Variable = variable,
    
    Sample_Size = sum(observed_table),
    
    Number_of_Categories = nrow(observed_table),
    
    Chi_Square = chi_square_statistic,
    
    Degrees_of_Freedom = degrees_of_freedom,
    
    P_Value = selected_p_value,
    
    Minimum_Expected = minimum_expected,
    
    Cells_Below_5 = cells_below_five,
    
    Percentage_Expected_At_Least_5 =
      percentage_expected_at_least_five,
    
    Expected_Frequency_Assumptions_Met =
      assumptions_met,
    
    Test_Method = test_method,
    
    Cramers_V = cramers_v,
    
    Effect_Size = interpret_cramers_v(cramers_v)
  )
  
  # prepare the observed and expected frequency tables
  
  observed_cells <- as.data.frame(
    observed_table,
    stringsAsFactors = FALSE
  )
  
  expected_cells <- as.data.frame(
    as.table(expected_table),
    stringsAsFactors = FALSE
  )
  
  names(observed_cells) <- c(
    "Category",
    "Churn",
    "Observed"
  )
  
  names(expected_cells) <- c(
    "Category",
    "Churn",
    "Expected"
  )
  
  # combine the frequency results and calculate cell contributions
  
  cell_summary <- observed_cells %>%
    left_join(
      expected_cells,
      by = c("Category", "Churn")
    ) %>%
    mutate(
      Variable = variable,
      
      Pearson_Residual =
        (Observed - Expected) / sqrt(Expected),
      
      Chi_Square_Contribution =
        (Observed - Expected)^2 / Expected
    ) %>%
    select(
      Variable,
      everything()
    )
  
  # check whether the calculated results are valid
  
  stopifnot(
    !is.na(selected_p_value),
    
    selected_p_value >= 0,
    
    selected_p_value <= 1,
    
    cramers_v >= 0,
    
    cramers_v <= 1.000001,
    
    !anyNA(cell_summary),
    
    isTRUE(
      all.equal(
        sum(cell_summary$Chi_Square_Contribution),
        chi_square_statistic,
        tolerance = 0.000001
      )
    )
  )
  
  # return the summary and frequency results
  
  list(
    Summary = test_summary,
    Cells = cell_summary
  )
}


# run the association tests for all 20 categorical variables

categorical_test_objects <- list()

for (variable in statistical_categorical_variables) {
  
  categorical_test_objects[[variable]] <-
    run_categorical_association_test(
      categorical_test_data,
      variable
    )
}


# combine the results from all categorical tests

chi_square_results <- bind_rows(
  lapply(
    categorical_test_objects,
    function(result) {
      result$Summary
    }
  )
) %>%
  mutate(
    
    Feature_Type = if_else(
      Variable %in% engineered_variables,
      "Engineered feature",
      "Original predictor"
    ),
    
    Adjusted_P_Value = p.adjust(
      P_Value,
      method = "BH"
    ),
    
    Statistically_Significant = if_else(
      Adjusted_P_Value < significance_level,
      "Yes",
      "No"
    )
  ) %>%
  arrange(
    desc(Cramers_V)
  )

cat("\nCategorical association test results:\n")

print(
  chi_square_results,
  n = Inf,
  width = Inf
)


# combine the observed and expected frequency results

chi_square_cell_results <- bind_rows(
  lapply(
    categorical_test_objects,
    function(result) {
      result$Cells
    }
  )
)

cat("\nObserved and expected frequencies for Contract:\n")

print(
  chi_square_cell_results %>%
    filter(Variable == "Contract") %>%
    tibble::as_tibble(),
  width = Inf
)


# check the results of all primary statistical tests

stopifnot(
  nrow(chi_square_results) == 20,
  
  all(
    chi_square_results$Sample_Size ==
      total_customers
  ),
  
  !anyNA(
    chi_square_results
  ),
  
  all(
    chi_square_results$Adjusted_P_Value >= 0
  ),
  
  all(
    chi_square_results$Adjusted_P_Value <= 1
  ),
  
  all(
    chi_square_results$Cramers_V >= 0
  ),
  
  all(
    chi_square_results$Cramers_V <= 1.000001
  ),
  
  sum(chi_square_cell_results$Observed) ==
    total_customers * 20
)


# summarize the statistical test decisions

chi_square_decision_summary <- chi_square_results %>%
  count(
    Statistically_Significant,
    name = "Number_of_Variables"
  )

cat("\nStatistical significance summary:\n")

print(
  chi_square_decision_summary
)

cat("\nVariables failing expected frequency assumptions:\n")

print(
  chi_square_results %>%
    filter(!Expected_Frequency_Assumptions_Met) %>%
    select(
      Variable,
      Minimum_Expected,
      Cells_Below_5,
      Test_Method
    ),
  n = Inf,
  width = Inf
)


# prepare data for customers who have internet service

internet_only_test_data <- categorical_test_data %>%
  filter(InternetService != "No")

stopifnot(
  nrow(internet_only_test_data) ==
    internet_customer_count,
  
  sum(internet_only_test_data$Churn == "Yes") ==
    internet_churned_count
)


# run additional service tests using internet customers only

internet_only_test_objects <- list()

for (variable in additional_service_variables) {
  
  stopifnot(
    setequal(
      unique(
        as.character(
          internet_only_test_data[[variable]]
        )
      ),
      c("No", "Yes")
    )
  )
  
  internet_only_test_objects[[variable]] <-
    run_categorical_association_test(
      internet_only_test_data,
      variable
    )
}


# combine the internet-only test results

internet_only_chi_square_results <- bind_rows(
  lapply(
    internet_only_test_objects,
    function(result) {
      result$Summary
    }
  )
) %>%
  mutate(
    
    Adjusted_P_Value = p.adjust(
      P_Value,
      method = "BH"
    ),
    
    Statistically_Significant = if_else(
      Adjusted_P_Value < significance_level,
      "Yes",
      "No"
    )
  ) %>%
  arrange(
    desc(Cramers_V)
  )

cat("\nInternet-only additional service test results:\n")

print(
  internet_only_chi_square_results,
  n = Inf,
  width = Inf
)

stopifnot(
  nrow(internet_only_chi_square_results) == 6,
  
  all(
    internet_only_chi_square_results$Sample_Size ==
      internet_customer_count
  ),
  
  !anyNA(internet_only_chi_square_results)
)


# save the main chi-square and effect size results

# keep very small p-values from being rounded to zero

write_csv(
  chi_square_results %>%
    mutate(
      across(
        c(
          Chi_Square,
          Minimum_Expected,
          Percentage_Expected_At_Least_5,
          Cramers_V
        ),
        ~ round(.x, 4)
      )
    ),
  file.path(
    output_dir,
    "Chi_Square_Test_Results.csv"
  )
)


# save the observed and expected frequency results

write_csv(
  chi_square_cell_results %>%
    mutate(
      across(
        c(
          Expected,
          Pearson_Residual,
          Chi_Square_Contribution
        ),
        ~ round(.x, 4)
      )
    ),
  file.path(
    output_dir,
    "Chi_Square_Observed_Expected_Frequencies.csv"
  )
)


# save the internet-only test results

write_csv(
  internet_only_chi_square_results %>%
    mutate(
      across(
        c(
          Chi_Square,
          Minimum_Expected,
          Percentage_Expected_At_Least_5,
          Cramers_V
        ),
        ~ round(.x, 4)
      )
    ),
  file.path(
    output_dir,
    "Internet_Only_Chi_Square_Results.csv"
  )
)


# create a chart comparing cramer's v across all variables

cramers_v_plot <- ggplot(
  chi_square_results,
  aes(
    x = reorder(
      Variable,
      Cramers_V
    ),
    y = Cramers_V,
    fill = Feature_Type
  )
) +
  
  geom_col(
    width = 0.7
  ) +
  
  geom_text(
    aes(
      label = sprintf(
        "%.3f",
        Cramers_V
      )
    ),
    hjust = -0.15,
    size = 3.5
  ) +
  
  geom_hline(
    yintercept = c(0.10, 0.30, 0.50),
    linetype = "dashed",
    colour = "grey55",
    linewidth = 0.5
  ) +
  
  scale_fill_manual(
    values = c(
      "Original predictor" = "#0072B2",
      "Engineered feature" = "#009E73"
    )
  ) +
  
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, 0.1),
    expand = expansion(mult = c(0, 0.05))
  ) +
  
  coord_flip(
    clip = "off"
  ) +
  
  labs(
    title = "Categorical Associations with Customer Churn",
    
    subtitle = paste(
      "Cramer's V effect sizes for original",
      "and engineered features"
    ),
    
    x = "Customer characteristic",
    
    y = "Cramer's V",
    
    fill = "Feature type",
    
    caption = paste(
      "Dashed lines indicate illustrative effect size thresholds.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.y = element_blank(),
    axis.text.y = element_text(size = 10)
  )

print(cramers_v_plot)


# create a separate effect size chart for internet customers

internet_only_cramers_v_plot <- ggplot(
  internet_only_chi_square_results,
  aes(
    x = reorder(
      Variable,
      Cramers_V
    ),
    y = Cramers_V
  )
) +
  
  geom_col(
    fill = "#009E73",
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = sprintf(
        "%.3f",
        Cramers_V
      )
    ),
    hjust = -0.15,
    fontface = "bold",
    size = 4
  ) +
  
  geom_hline(
    yintercept = c(0.10, 0.30, 0.50),
    linetype = "dashed",
    colour = "grey55",
    linewidth = 0.5
  ) +
  
  scale_x_discrete(
    labels = additional_service_labels
  ) +
  
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, 0.1),
    expand = expansion(mult = c(0, 0.05))
  ) +
  
  coord_flip(
    clip = "off"
  ) +
  
  labs(
    title = "Additional Service Associations with Churn",
    
    subtitle = paste0(
      "Internet customers only (n = ",
      scales::comma(internet_customer_count),
      ")"
    ),
    
    x = "Additional internet service",
    
    y = "Cramer's V",
    
    caption = paste(
      "Customers without internet service are excluded.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme +
  
  theme(
    panel.grid.major.y = element_blank()
  )

print(internet_only_cramers_v_plot)


# save the overall effect size comparison chart

ggsave(
  filename = file.path(
    output_dir,
    "Cramers_V_Effect_Size_Comparison.png"
  ),
  plot = cramers_v_plot,
  width = 12,
  height = 11,
  units = "in",
  dpi = 300,
  bg = "white"
)


# save the internet-only effect size chart

ggsave(
  filename = file.path(
    output_dir,
    "Internet_Only_Cramers_V_Comparison.png"
  ),
  plot = internet_only_cramers_v_plot,
  width = 11,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check whether all output files were saved

chi_square_files <- c(
  "Chi_Square_Test_Results.csv",
  "Chi_Square_Observed_Expected_Frequencies.csv",
  "Internet_Only_Chi_Square_Results.csv",
  "Cramers_V_Effect_Size_Comparison.png",
  "Internet_Only_Cramers_V_Comparison.png"
)

stopifnot(
  length(chi_square_files) == 5,
  
  all(
    file.exists(
      file.path(
        output_dir,
        chi_square_files
      )
    )
  )
)


# print a message when the analysis is completed

cat("\nCategorical statistical analysis completed successfully.\n")

cat("Twenty primary categorical association tests completed.\n")

cat("Six additional internet-only association tests completed.\n")

cat("Expected frequency assumptions evaluated.\n")

cat("Benjamini-Hochberg adjusted p-values calculated.\n")

cat("Cramer's V effect sizes calculated.\n")

cat("Three statistical summary tables exported.\n")

cat("Two effect size visualizations exported at 300 DPI.\n")


# 19. numerical statistical comparisons and effect sizes

# select the numerical variables for statistical analysis

statistical_numeric_variables <- c(
  numeric_variables,
  "TotalServices"
)

set.seed(42)

stopifnot(
  length(statistical_numeric_variables) == 4,
  
  all(
    statistical_numeric_variables %in%
      names(engineered_eda_data)
  ),
  
  all(
    sapply(
      engineered_eda_data[statistical_numeric_variables],
      is.numeric
    )
  ),
  
  !anyNA(
    engineered_eda_data[statistical_numeric_variables]
  )
)


# create a function to check normality in each group

run_normality_test <- function(
    values,
    variable,
    churn_status
) {
  
  sample_size <- min(
    length(values),
    5000
  )
  
  if (length(values) > 5000) {
    
    test_values <- sample(
      values,
      size = sample_size,
      replace = FALSE
    )
    
  } else {
    
    test_values <- values
  }
  
  normality_test <- shapiro.test(
    test_values
  )
  
  tibble(
    Variable = variable,
    
    Churn = churn_status,
    
    Population_Group_Size = length(values),
    
    Tested_Sample_Size = sample_size,
    
    Shapiro_W = as.numeric(
      normality_test$statistic
    ),
    
    P_Value = normality_test$p.value,
    
    Normality_Rejected = if_else(
      normality_test$p.value < significance_level,
      "Yes",
      "No"
    )
  )
}


# create a function to interpret hedges' g values

interpret_hedges_g <- function(value) {
  
  case_when(
    abs(value) < 0.20 ~ "Negligible",
    abs(value) < 0.50 ~ "Small",
    abs(value) < 0.80 ~ "Medium",
    TRUE ~ "Large"
  )
}


# create a function to compare numerical values between churn groups

run_numerical_comparison <- function(
    data,
    variable
) {
  
  # separate churned and retained customers
  
  churned_values <- data[[variable]][
    data$Churn == "Yes"
  ]
  
  retained_values <- data[[variable]][
    data$Churn == "No"
  ]
  
  n_churned <- length(churned_values)
  
  n_retained <- length(retained_values)
  
  stopifnot(
    n_churned == churned_customers,
    
    n_retained == retained_customers,
    
    !anyNA(churned_values),
    
    !anyNA(retained_values),
    
    sd(churned_values) > 0,
    
    sd(retained_values) > 0
  )
  
  # check normality for both customer groups
  
  normality_results <- bind_rows(
    
    run_normality_test(
      retained_values,
      variable,
      "No"
    ),
    
    run_normality_test(
      churned_values,
      variable,
      "Yes"
    )
  )
  
  # calculate deviations from each group's median
  # for the brown-forsythe variance test
  
  variance_test_data <- tibble(
    Churn = factor(
      c(
        rep("Yes", n_churned),
        rep("No", n_retained)
      )
    ),
    
    Absolute_Deviation = c(
      abs(
        churned_values -
          median(churned_values)
      ),
      
      abs(
        retained_values -
          median(retained_values)
      )
    )
  )
  
  # run the brown-forsythe variance test
  
  variance_test <- oneway.test(
    Absolute_Deviation ~ Churn,
    data = variance_test_data,
    var.equal = TRUE
  )
  
  # compare the group means using welch's t-test
  
  welch_test <- t.test(
    churned_values,
    retained_values,
    alternative = "two.sided",
    var.equal = FALSE,
    conf.level = 0.95
  )
  
  # compare the groups using the wilcoxon rank-sum test
  
  wilcoxon_test <- wilcox.test(
    churned_values,
    retained_values,
    alternative = "two.sided",
    exact = FALSE,
    correct = TRUE
  )
  # Calculate a numerically stable Wilcoxon p-value
  # Account for tied observations and continuity correction
  
  combined_values <- c(
    churned_values,
    retained_values
  )
  
  combined_ranks <- rank(combined_values)
  
  total_sample_size <- n_churned + n_retained
  
  stable_u <- sum(
    combined_ranks[seq_len(n_churned)]
  ) - n_churned * (n_churned + 1) / 2
  
  tie_counts <- as.numeric(
    table(combined_values)
  )
  
  tie_correction <- sum(
    tie_counts^3 - tie_counts
  )
  
  stable_sd_u <- sqrt(
    (n_churned * n_retained / 12) *
      (
        total_sample_size + 1 -
          tie_correction /
          (
            total_sample_size *
              (total_sample_size - 1)
          )
      )
  )
  
  u_difference <- stable_u -
    n_churned * n_retained / 2
  
  stable_z <- (
    u_difference -
      0.5 * sign(u_difference)
  ) / stable_sd_u
  
  stable_wilcoxon_p <- 2 * pnorm(
    -abs(stable_z)
  )
  
  # Validate the stable calculation
  
  stopifnot(
    isTRUE(
      all.equal(
        stable_u,
        as.numeric(wilcoxon_test$statistic)
      )
    ),
    
    is.finite(stable_wilcoxon_p),
    
    stable_wilcoxon_p >= 0,
    
    stable_wilcoxon_p <= 1
  )
  
  # calculate the difference between the group means
  
  mean_difference <-
    mean(churned_values) -
    mean(retained_values)
  
  # calculate the pooled standard deviation
  
  pooled_sd <- sqrt(
    (
      (n_churned - 1) *
        var(churned_values) +
        
        (n_retained - 1) *
        var(retained_values)
    ) /
      (n_churned + n_retained - 2)
  )
  
  # calculate cohen's d
  
  cohens_d <- mean_difference / pooled_sd
  
  # adjust cohen's d to calculate hedges' g
  
  pooled_df <- n_churned + n_retained - 2
  
  correction_factor <- exp(
    lgamma(pooled_df / 2) -
      0.5 * log(pooled_df / 2) -
      lgamma((pooled_df - 1) / 2)
  )
  
  hedges_g <- cohens_d * correction_factor
  
  # calculate the rank-biserial correlation
  # using the mann-whitney u statistic
  
  mann_whitney_u <- as.numeric(
    wilcoxon_test$statistic
  )
  
  rank_biserial <- (
    2 * mann_whitney_u /
      (n_churned * n_retained)
  ) - 1
  
  # collect the numerical comparison results
  
  comparison_summary <- tibble(
    
    Variable = variable,
    
    Retained_Customers = n_retained,
    
    Churned_Customers = n_churned,
    
    Mean_Retained = mean(retained_values),
    
    Mean_Churned = mean(churned_values),
    
    Median_Retained = median(retained_values),
    
    Median_Churned = median(churned_values),
    
    SD_Retained = sd(retained_values),
    
    SD_Churned = sd(churned_values),
    
    Mean_Difference = mean_difference,
    
    Median_Difference =
      median(churned_values) -
      median(retained_values),
    
    Variance_Test_F = as.numeric(
      variance_test$statistic
    ),
    
    Variance_Test_P_Value =
      variance_test$p.value,
    
    Equal_Variance_Rejected = if_else(
      variance_test$p.value < significance_level,
      "Yes",
      "No"
    ),
    
    Welch_T = as.numeric(
      welch_test$statistic
    ),
    
    Welch_DF = as.numeric(
      welch_test$parameter
    ),
    
    Welch_P_Value = welch_test$p.value,
    
    Mean_Difference_CI_Lower =
      welch_test$conf.int[1],
    
    Mean_Difference_CI_Upper =
      welch_test$conf.int[2],
    
    Wilcoxon_W = mann_whitney_u,
    
    Wilcoxon_P_Value =
      stable_wilcoxon_p,
    
    Hedges_G = hedges_g,
    
    Hedges_G_Effect_Size =
      interpret_hedges_g(hedges_g),
    
    Rank_Biserial = rank_biserial
  )
  
  # check that the statistical results are valid
  
  stopifnot(
    
    is.finite(hedges_g),
    
    is.finite(rank_biserial),
    
    abs(rank_biserial) <= 1.000001,
    
    welch_test$p.value >= 0,
    
    welch_test$p.value <= 1,
    
    stable_wilcoxon_p >= 0,
    
    stable_wilcoxon_p <= 1,
    
    welch_test$conf.int[1] <=
      mean_difference,
    
    welch_test$conf.int[2] >=
      mean_difference,
    
    !anyNA(comparison_summary)
  )
  
  # return the comparison and normality results
  
  list(
    Comparison = comparison_summary,
    Normality = normality_results
  )
}


# run the numerical comparisons for all four variables

numerical_test_objects <- list()

for (variable in statistical_numeric_variables) {
  
  numerical_test_objects[[variable]] <-
    run_numerical_comparison(
      engineered_eda_data,
      variable
    )
}


# combine the numerical test results

numerical_test_results <- bind_rows(
  lapply(
    numerical_test_objects,
    function(result) {
      result$Comparison
    }
  )
) %>%
  
  mutate(
    
    Welch_Adjusted_P_Value = p.adjust(
      Welch_P_Value,
      method = "BH"
    ),
    
    Wilcoxon_Adjusted_P_Value = p.adjust(
      Wilcoxon_P_Value,
      method = "BH"
    ),
    
    Welch_Significant = if_else(
      Welch_Adjusted_P_Value <
        significance_level,
      "Yes",
      "No"
    ),
    
    Wilcoxon_Significant = if_else(
      Wilcoxon_Adjusted_P_Value <
        significance_level,
      "Yes",
      "No"
    ),
    
    Absolute_Hedges_G = abs(Hedges_G)
  ) %>%
  
  arrange(
    desc(Absolute_Hedges_G)
  )

cat("\nNumerical statistical comparison results:\n")

print(
  numerical_test_results,
  n = Inf,
  width = Inf
)


# combine the normality test results

numerical_normality_results <- bind_rows(
  lapply(
    numerical_test_objects,
    function(result) {
      result$Normality
    }
  )
)

cat("\nNumerical normality test results:\n")

print(
  numerical_normality_results,
  n = Inf,
  width = Inf
)


# prepare a separate summary of the variance tests

numerical_variance_results <-
  numerical_test_results %>%
  
  select(
    Variable,
    Variance_Test_F,
    Variance_Test_P_Value,
    Equal_Variance_Rejected
  )

cat("\nBrown-Forsythe variance test results:\n")

print(
  numerical_variance_results,
  width = Inf
)


# check all numerical statistical results

stopifnot(
  
  nrow(numerical_test_results) == 4,
  
  nrow(numerical_normality_results) == 8,
  
  nrow(numerical_variance_results) == 4,
  
  all(
    numerical_test_results$Retained_Customers ==
      retained_customers
  ),
  
  all(
    numerical_test_results$Churned_Customers ==
      churned_customers
  ),
  
  all(
    numerical_normality_results$Tested_Sample_Size <=
      5000
  ),
  
  !anyNA(numerical_test_results),
  
  !anyNA(numerical_normality_results)
)


# save the numerical statistical comparison results

# keep very small p-values in their original numerical format

write_csv(
  numerical_test_results %>%
    
    mutate(
      across(
        where(is.numeric) &
          !contains("P_Value"),
        
        ~ round(.x, 4)
      )
    ),
  
  file.path(
    output_dir,
    "Numerical_Statistical_Test_Results.csv"
  )
)


# save the normality test results

write_csv(
  numerical_normality_results %>%
    mutate(
      Shapiro_W = round(
        Shapiro_W,
        4
      )
    ),
  
  file.path(
    output_dir,
    "Numerical_Normality_Test_Results.csv"
  )
)


# save the variance test results

write_csv(
  numerical_variance_results %>%
    mutate(
      Variance_Test_F = round(
        Variance_Test_F,
        4
      )
    ),
  
  file.path(
    output_dir,
    "Numerical_Variance_Test_Results.csv"
  )
)


# set readable names for the numerical variables

statistical_numeric_labels <- c(
  "tenure" = "Tenure",
  "MonthlyCharges" = "Monthly Charges",
  "TotalCharges" = "Total Charges",
  "TotalServices" = "Total Services"
)


# create a function to generate normal Q-Q plots

create_numerical_qq_plot <- function(
    data,
    variable
) {
  
  ggplot(
    data,
    aes(
      sample = .data[[variable]],
      colour = Churn
    )
  ) +
    
    stat_qq(
      alpha = 0.25,
      size = 0.7
    ) +
    
    stat_qq_line(
      colour = "grey30",
      linewidth = 0.8
    ) +
    
    facet_wrap(
      ~ Churn,
      scales = "free_y",
      
      labeller = as_labeller(
        c(
          "No" = "Retained customers",
          "Yes" = "Churned customers"
        )
      )
    ) +
    
    scale_colour_manual(
      values = churn_colours
    ) +
    
    labs(
      title = paste(
        "Normal Q-Q Plot:",
        statistical_numeric_labels[[variable]]
      ),
      
      subtitle =
        "Comparison against theoretical normal quantiles",
      
      x = "Theoretical quantiles",
      
      y = "Observed sample quantiles",
      
      caption =
        "Source: IBM Telco Customer Churn Dataset"
    ) +
    
    eda_theme +
    
    theme(
      legend.position = "none",
      
      strip.text = element_text(
        face = "bold"
      )
    )
}


# generate and save a Q-Q plot for each numerical variable

numerical_qq_plots <- list()

numerical_statistical_files <- character()

for (variable in statistical_numeric_variables) {
  
  qq_plot <- create_numerical_qq_plot(
    engineered_eda_data,
    variable
  )
  
  numerical_qq_plots[[variable]] <- qq_plot
  
  print(qq_plot)
  
  qq_filename <- paste0(
    "Numerical_",
    variable,
    "_QQ_Plot.png"
  )
  
  ggsave(
    filename = file.path(
      output_dir,
      qq_filename
    ),
    
    plot = qq_plot,
    
    width = 11,
    
    height = 6,
    
    units = "in",
    
    dpi = 300,
    
    bg = "white"
  )
  
  numerical_statistical_files <- c(
    numerical_statistical_files,
    qq_filename
  )
}


# combine all numerical Q-Q plots into one figure

numerical_qq_combined_plot <- wrap_plots(
  numerical_qq_plots,
  ncol = 2
) +
  
  plot_annotation(
    title = "Numerical Normality Assessment",
    
    subtitle = paste(
      "Q-Q plots for churned",
      "and retained customers"
    ),
    
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 20
      )
    )
  )

print(numerical_qq_combined_plot)


# save the combined Q-Q plots

ggsave(
  filename = file.path(
    output_dir,
    "Numerical_Normality_QQ_Plots.png"
  ),
  
  plot = numerical_qq_combined_plot,
  
  width = 20,
  
  height = 13,
  
  units = "in",
  
  dpi = 300,
  
  bg = "white"
)


# create a chart to compare hedges' g effect sizes

hedges_g_plot <- ggplot(
  numerical_test_results,
  aes(
    x = reorder(
      Variable,
      Hedges_G
    ),
    
    y = Hedges_G,
    
    fill = Hedges_G >= 0
  )
) +
  
  geom_col(
    width = 0.6
  ) +
  
  geom_hline(
    yintercept = 0,
    colour = "grey30",
    linewidth = 0.7
  ) +
  
  geom_hline(
    yintercept = c(
      -0.8, -0.5, -0.2,
      0.2, 0.5, 0.8
    ),
    
    linetype = "dashed",
    
    colour = "grey65",
    
    linewidth = 0.4
  ) +
  
  geom_text(
    aes(
      label = sprintf(
        "%.3f",
        Hedges_G
      ),
      
      hjust = if_else(
        Hedges_G >= 0,
        -0.2,
        1.2
      )
    ),
    
    size = 4,
    
    fontface = "bold"
  ) +
  
  scale_fill_manual(
    values = c(
      "TRUE" = "#D55E00",
      "FALSE" = "#0072B2"
    ),
    
    guide = "none"
  ) +
  
  scale_x_discrete(
    labels = statistical_numeric_labels
  ) +
  
  scale_y_continuous(
    expand = expansion(
      mult = c(0.15, 0.15)
    )
  ) +
  
  coord_flip(
    clip = "off"
  ) +
  
  labs(
    title = "Numerical Mean Differences by Churn Status",
    
    subtitle = "Standardized effect sizes using Hedges' g",
    
    x = "Numerical predictor",
    
    y = "Hedges' g",
    
    caption = paste(
      "Positive values indicate higher means among churned customers.",
      "\nNegative values indicate higher means among retained customers."
    )
  ) +
  
  eda_theme

print(hedges_g_plot)


# create a chart to compare rank-biserial effect sizes

rank_biserial_plot <- ggplot(
  numerical_test_results,
  aes(
    x = reorder(
      Variable,
      Rank_Biserial
    ),
    
    y = Rank_Biserial,
    
    fill = Rank_Biserial >= 0
  )
) +
  
  geom_col(
    width = 0.6
  ) +
  
  geom_hline(
    yintercept = 0,
    
    colour = "grey30",
    
    linewidth = 0.7
  ) +
  
  geom_text(
    aes(
      label = sprintf(
        "%.3f",
        Rank_Biserial
      ),
      
      hjust = if_else(
        Rank_Biserial >= 0,
        -0.2,
        1.2
      )
    ),
    
    size = 4,
    
    fontface = "bold"
  ) +
  
  scale_fill_manual(
    values = c(
      "TRUE" = "#D55E00",
      "FALSE" = "#0072B2"
    ),
    
    guide = "none"
  ) +
  
  scale_x_discrete(
    labels = statistical_numeric_labels
  ) +
  
  scale_y_continuous(
    limits = c(-1, 1),
    
    breaks = seq(
      -1,
      1,
      0.25
    )
  ) +
  
  coord_flip(
    clip = "off"
  ) +
  
  labs(
    title = "Rank-Based Numerical Differences by Churn",
    
    subtitle = "Rank-biserial correlation effect sizes",
    
    x = "Numerical predictor",
    
    y = "Rank-biserial correlation",
    
    caption = paste(
      "Positive values favour higher churned customer values.",
      "\nNegative values favour higher retained customer values."
    )
  ) +
  
  eda_theme

print(rank_biserial_plot)


# save the hedges' g effect size chart

ggsave(
  filename = file.path(
    output_dir,
    "Numerical_Hedges_G_Effect_Sizes.png"
  ),
  
  plot = hedges_g_plot,
  
  width = 11,
  
  height = 6,
  
  units = "in",
  
  dpi = 300,
  
  bg = "white"
)


# save the rank-biserial effect size chart

ggsave(
  filename = file.path(
    output_dir,
    "Numerical_Rank_Biserial_Effect_Sizes.png"
  ),
  
  plot = rank_biserial_plot,
  
  width = 11,
  
  height = 6,
  
  units = "in",
  
  dpi = 300,
  
  bg = "white"
)


# prepare the list of all numerical statistical output files

numerical_statistical_files <- c(
  
  numerical_statistical_files,
  
  "Numerical_Statistical_Test_Results.csv",
  
  "Numerical_Normality_Test_Results.csv",
  
  "Numerical_Variance_Test_Results.csv",
  
  "Numerical_Normality_QQ_Plots.png",
  
  "Numerical_Hedges_G_Effect_Sizes.png",
  
  "Numerical_Rank_Biserial_Effect_Sizes.png"
)


# check whether all numerical statistical files were saved

stopifnot(
  
  length(numerical_statistical_files) == 10,
  
  all(
    file.exists(
      file.path(
        output_dir,
        numerical_statistical_files
      )
    )
  )
)


# print a message when the analysis is completed

cat("\nNumerical statistical analysis completed successfully.\n")

cat("Four numerical predictors analyzed.\n")

cat("Eight Shapiro-Wilk normality tests completed.\n")

cat("Four Brown-Forsythe variance tests completed.\n")

cat("Four Welch t-tests completed.\n")

cat("Four Wilcoxon rank-sum tests completed.\n")

cat("Hedges' g and rank-biserial effect sizes calculated.\n")

cat("Benjamini-Hochberg adjusted p-values calculated.\n")

cat("Three numerical statistical tables exported.\n")

cat("Seven numerical statistical visualizations exported at 300 DPI.\n")


# 20. key findings, limitations and business recommendations

# create a function to get a value from a summary table

get_summary_value <- function(
    summary_data,
    category,
    column
) {
  
  selected_value <- summary_data[
    as.character(summary_data$Category) ==
      as.character(category),
    column,
    drop = TRUE
  ]
  
  stopifnot(length(selected_value) == 1)
  
  selected_value
}


# get the categorical association with the highest effect size

strongest_categorical_result <- chi_square_results %>%
  slice_max(
    Cramers_V,
    n = 1,
    with_ties = FALSE
  )


# get the numerical result with the largest mean difference

strongest_numerical_result <- numerical_test_results %>%
  slice_max(
    Absolute_Hedges_G,
    n = 1,
    with_ties = FALSE
  )


# get the tenure group results

tenure_group_results <-
  engineered_feature_summaries[["TenureGroup"]]


# get the automatic payment results

automatic_payment_results <-
  engineered_feature_summaries[["AutomaticPayment"]]


# get the selected customer segments from the multivariate analysis

early_monthly_segment <- contract_tenure_summary %>%
  filter(
    Category_1 == "0-12 Months",
    Category_2 == "Month-to-month"
  )

electronic_monthly_segment <- contract_payment_summary %>%
  filter(
    Category_1 == "Electronic check",
    Category_2 == "Month-to-month"
  )

fiber_charge_segment <- internet_charges_summary %>%
  filter(
    Category_1 == "60 to <80",
    Category_2 == "Fiber optic"
  )

stopifnot(
  nrow(early_monthly_segment) == 1,
  
  nrow(electronic_monthly_segment) == 1,
  
  nrow(fiber_charge_segment) == 1
)


# get the findings for internet-only customers

security_comparison <- additional_services_comparison %>%
  filter(Service == "OnlineSecurity")

support_comparison <- additional_services_comparison %>%
  filter(Service == "TechSupport")

stopifnot(
  nrow(security_comparison) == 1,
  
  nrow(support_comparison) == 1
)


# bring the main findings together in one table

eda_key_findings <- tibble(
  
  Finding_ID = sprintf("F%02d", 1:15),
  
  Analysis_Area = c(
    "Overall churn",
    "Contract type",
    "Customer tenure",
    "Internet service",
    "Online security",
    "Technical support",
    "Payment method",
    "Automatic payment",
    "Monthly charges",
    "Early-tenure monthly contracts",
    "Electronic check monthly contracts",
    "Fiber optic charge segment",
    "Numerical correlation",
    "Statistical significance",
    "Total services"
  ),
  
  Key_Finding = c(
    
    sprintf(
      "%s of %s customers churned (%.2f%%).",
      scales::comma(churned_customers),
      scales::comma(total_customers),
      overall_churn_rate
    ),
    
    sprintf(
      paste(
        "Month-to-month churn was %.2f%%",
        "compared with %.2f%% for two-year contracts."
      ),
      get_summary_value(
        contract_churn_summary,
        "Month-to-month",
        "Churn_Rate"
      ),
      get_summary_value(
        contract_churn_summary,
        "Two year",
        "Churn_Rate"
      )
    ),
    
    sprintf(
      "Customers in their first 12 months had %.2f%% churn.",
      get_summary_value(
        tenure_group_results,
        "0-12 Months",
        "Churn_Rate"
      )
    ),
    
    sprintf(
      "Fiber optic customers had %.2f%% observed churn.",
      get_summary_value(
        internet_churn_summary,
        "Fiber optic",
        "Churn_Rate"
      )
    ),
    
    sprintf(
      paste(
        "Among internet customers, churn was %.2f%%",
        "without security and %.2f%% with security."
      ),
      security_comparison$Churn_Rate_No,
      security_comparison$Churn_Rate_Yes
    ),
    
    sprintf(
      paste(
        "Among internet customers, churn was %.2f%%",
        "without technical support and %.2f%% with support."
      ),
      support_comparison$Churn_Rate_No,
      support_comparison$Churn_Rate_Yes
    ),
    
    sprintf(
      "Electronic check customers had %.2f%% observed churn.",
      get_summary_value(
        payment_churn_summary,
        "Electronic check",
        "Churn_Rate"
      )
    ),
    
    sprintf(
      paste(
        "Non-automatic payment churn was %.2f%%",
        "compared with %.2f%% for automatic payments."
      ),
      get_summary_value(
        automatic_payment_results,
        "No",
        "Churn_Rate"
      ),
      get_summary_value(
        automatic_payment_results,
        "Yes",
        "Churn_Rate"
      )
    ),
    
    sprintf(
      "Churned customers paid %.2f more monthly on average.",
      charges_difference$Mean_Difference[
        charges_difference$Variable == "MonthlyCharges"
      ]
    ),
    
    sprintf(
      paste(
        "Month-to-month customers with tenure of",
        "12 months or less had %.2f%% churn (n = %s)."
      ),
      early_monthly_segment$Churn_Rate,
      scales::comma(
        early_monthly_segment$Total_Customers
      )
    ),
    
    sprintf(
      paste(
        "Month-to-month electronic check customers",
        "had %.2f%% churn (n = %s)."
      ),
      electronic_monthly_segment$Churn_Rate,
      scales::comma(
        electronic_monthly_segment$Total_Customers
      )
    ),
    
    sprintf(
      paste(
        "Fiber optic customers paying 60 to below 80",
        "had %.2f%% churn (n = %s)."
      ),
      fiber_charge_segment$Churn_Rate,
      scales::comma(
        fiber_charge_segment$Total_Customers
      )
    ),
    
    sprintf(
      "Tenure and TotalCharges had Pearson r = %.4f.",
      pearson_correlation[
        "tenure",
        "TotalCharges"
      ]
    ),
    
    sprintf(
      "%d of %d primary categorical tests were significant.",
      sum(
        chi_square_results$Statistically_Significant ==
          "Yes"
      ),
      nrow(chi_square_results)
    ),
    
    paste(
      "TotalServices showed a significant categorical",
      "association but no significant Welch or",
      "Wilcoxon result."
    )
  ),
  
  Evidence_File = c(
    "Churn_Summary.csv",
    "Contract_Churn_Summary.csv",
    "Engineered_Features_Churn_Summary.csv",
    "Internet_Service_Churn_Summary.csv",
    "Additional_Services_Churn_Comparison.csv",
    "Additional_Services_Churn_Comparison.csv",
    "Payment_Method_Churn_Summary.csv",
    "Engineered_Features_Churn_Summary.csv",
    "Charges_Group_Differences.csv",
    "Contract_Tenure_Churn_Summary.csv",
    "Contract_Payment_Churn_Summary.csv",
    "Internet_Monthly_Charges_Churn_Summary.csv",
    "Pearson_Correlation_Matrix.csv",
    "Chi_Square_Test_Results.csv",
    paste(
      "Chi_Square_Test_Results.csv;",
      "Numerical_Statistical_Test_Results.csv"
    )
  )
)

cat("\nConsolidated EDA key findings:\n")

print(
  eda_key_findings,
  n = Inf,
  width = Inf
)


# put the business recommendations into a table

eda_business_recommendations <- tibble(
  
  Recommendation_ID = sprintf("R%02d", 1:8),
  
  Focus_Area = c(
    "Early customer retention",
    "Contract arrangements",
    "Technical support",
    "Online security",
    "Payment convenience",
    "Fiber optic services",
    "Pricing and service packages",
    "Model interpretation"
  ),
  
  Evidence = c(
    "F03; F10",
    "F02; F10; F11",
    "F06",
    "F05",
    "F07; F08; F11",
    "F04; F12",
    "F09; F12; F15",
    "F13; F14"
  ),
  
  Proposed_Action = c(
    
    paste(
      "Evaluate targeted onboarding and proactive",
      "customer support during the first year."
    ),
    
    paste(
      "Evaluate voluntary longer-term contract",
      "incentives and loyalty benefits."
    ),
    
    paste(
      "Investigate technical support accessibility",
      "and service quality."
    ),
    
    paste(
      "Evaluate affordable security packages",
      "and customer education."
    ),
    
    paste(
      "Investigate payment friction and evaluate",
      "voluntary automatic payment incentives."
    ),
    
    paste(
      "Investigate fiber optic pricing, reliability",
      "and customer satisfaction."
    ),
    
    paste(
      "Evaluate service value and suitable bundles",
      "for different customer segments."
    ),
    
    paste(
      "Communicate predictor relationships and",
      "statistical limitations to modelling members."
    )
  ),
  
  Evaluation_Measure = c(
    "Early customer churn and retention",
    "Contract uptake and subsequent churn",
    "Support satisfaction and subsequent churn",
    "Security uptake and subsequent retention",
    "Payment failures and subsequent churn",
    "Service satisfaction and churn",
    "Customer satisfaction and retention",
    "Model diagnostics and coefficient stability"
  )
)

cat("\nEvidence-based business recommendations:\n")

print(
  eda_business_recommendations,
  n = Inf,
  width = Inf
)


# list the main limitations of this analysis

eda_limitations <- tibble(
  
  Limitation_ID = sprintf("L%02d", 1:12),
  
  Limitation = c(
    "Observational data",
    "Dataset generalizability",
    "Potential confounding",
    "Class imbalance",
    "Correlated predictors",
    "Overlapping customer segments",
    "Engineered feature dependence",
    "Statistical versus practical importance",
    "Non-normal numerical distributions",
    "Multiple statistical comparisons",
    "Historical customer snapshot",
    "Full-dataset exploratory analysis"
  ),
  
  Description = c(
    
    paste(
      "Observed associations do not establish",
      "causal relationships."
    ),
    
    paste(
      "Findings from the IBM Telco dataset may",
      "not generalize to every telecom company."
    ),
    
    paste(
      "Customer characteristics may be jointly",
      "related to churn and influence comparisons."
    ),
    
    paste(
      "The target classes are unequal in size;",
      "accuracy alone is insufficient."
    ),
    
    paste(
      "Tenure and TotalCharges are strongly",
      "correlated and may complicate regression",
      "coefficient interpretation."
    ),
    
    paste(
      "Customers may belong to multiple",
      "high-churn segments."
    ),
    
    paste(
      "Engineered features are derived from",
      "existing predictors and are not independent",
      "sources of information."
    ),
    
    paste(
      "Statistically significant results may",
      "have negligible effect sizes."
    ),
    
    paste(
      "Normality and equal variance were rejected.",
      "Numerical tests must be interpreted with",
      "distributional differences in mind."
    ),
    
    paste(
      "BH adjustment reduces false discovery",
      "concerns under applicable assumptions,",
      "but related exploratory tests require caution."
    ),
    
    paste(
      "Recorded tenure and churn status do not",
      "establish prospective monthly churn hazards."
    ),
    
    paste(
      "Full-dataset EDA is descriptive and must",
      "not be used to retune models or modify",
      "held-out test evaluations."
    )
  ),
  
  Recommended_Response = c(
    "Validate proposed interventions prospectively.",
    "Use independent external customer datasets.",
    "Consider adjusted analyses and prospective studies.",
    "Report appropriate classification metrics.",
    "Communicate potential multicollinearity.",
    "Avoid adding overlapping segment counts.",
    "Document the original feature definitions.",
    "Report effect sizes alongside p-values.",
    "Use complementary tests and visualizations.",
    "Report adjusted p-values and exploratory scope.",
    "Use longitudinal data for time-to-event analysis.",
    "Preserve the existing model evaluation procedure."
  )
)

cat("\nAnalytical limitations:\n")

print(
  eda_limitations,
  n = Inf,
  width = Inf
)


# check that all three summary tables have the expected data

stopifnot(
  nrow(eda_key_findings) == 15,
  
  nrow(eda_business_recommendations) == 8,
  
  nrow(eda_limitations) == 12,
  
  !anyNA(eda_key_findings),
  
  !anyNA(eda_business_recommendations),
  
  !anyNA(eda_limitations),
  
  anyDuplicated(eda_key_findings$Finding_ID) == 0,
  
  anyDuplicated(
    eda_business_recommendations$Recommendation_ID
  ) == 0,
  
  anyDuplicated(eda_limitations$Limitation_ID) == 0
)


# check that all evidence files are available

finding_evidence_files <- unique(
  trimws(
    unlist(
      strsplit(
        eda_key_findings$Evidence_File,
        ";",
        fixed = TRUE
      )
    )
  )
)

stopifnot(
  all(
    file.exists(
      file.path(
        output_dir,
        finding_evidence_files
      )
    )
  )
)


# check that all recommendation references match the findings table

recommendation_finding_ids <- unique(
  trimws(
    unlist(
      strsplit(
        eda_business_recommendations$Evidence,
        ";",
        fixed = TRUE
      )
    )
  )
)

stopifnot(
  all(
    recommendation_finding_ids %in%
      eda_key_findings$Finding_ID
  )
)


# save the three summary tables

write_csv(
  eda_key_findings,
  file.path(
    output_dir,
    "EDA_Key_Findings.csv"
  )
)

write_csv(
  eda_business_recommendations,
  file.path(
    output_dir,
    "EDA_Business_Recommendations.csv"
  )
)

write_csv(
  eda_limitations,
  file.path(
    output_dir,
    "EDA_Limitations.csv"
  )
)


# prepare data for the selected customer segments

selected_churn_segments <- tibble(
  
  Segment = c(
    "Early tenure and month-to-month contract",
    "Electronic check and month-to-month contract",
    "Fiber optic and monthly charges 60 to below 80"
  ),
  
  Total_Customers = c(
    early_monthly_segment$Total_Customers,
    electronic_monthly_segment$Total_Customers,
    fiber_charge_segment$Total_Customers
  ),
  
  Churned_Customers = c(
    early_monthly_segment$Churned_Customers,
    electronic_monthly_segment$Churned_Customers,
    fiber_charge_segment$Churned_Customers
  ),
  
  Churn_Rate = c(
    early_monthly_segment$Churn_Rate,
    electronic_monthly_segment$Churn_Rate,
    fiber_charge_segment$Churn_Rate
  )
) %>%
  mutate(
    Share_of_All_Churn =
      Churned_Customers /
      churned_customers * 100
  ) %>%
  arrange(
    desc(Churn_Rate)
  )

stopifnot(
  nrow(selected_churn_segments) == 3,
  
  all(
    selected_churn_segments$Total_Customers > 0
  ),
  
  all(
    selected_churn_segments$Churn_Rate >= 0
  ),
  
  all(
    selected_churn_segments$Churn_Rate <= 100
  )
)

cat("\nSelected high-churn customer segments:\n")

print(
  selected_churn_segments,
  width = Inf
)


# save the selected customer segment data

write_csv(
  selected_churn_segments %>%
    mutate(
      across(
        c(Churn_Rate, Share_of_All_Churn),
        ~ round(.x, 2)
      )
    ),
  file.path(
    output_dir,
    "EDA_Selected_Churn_Segments.csv"
  )
)


# create a chart to compare the selected customer segments

selected_churn_segments_plot <- ggplot(
  selected_churn_segments,
  aes(
    x = reorder(
      Segment,
      Churn_Rate
    ),
    y = Churn_Rate
  )
) +
  
  geom_col(
    fill = churn_colours[["Yes"]],
    width = 0.6
  ) +
  
  geom_hline(
    yintercept = overall_churn_rate,
    linetype = "dashed",
    colour = "grey35",
    linewidth = 0.8
  ) +
  
  geom_text(
    aes(
      label = paste0(
        sprintf("%.2f%%", Churn_Rate),
        " (n = ",
        scales::comma(Total_Customers),
        ")"
      )
    ),
    hjust = -0.1,
    size = 4,
    fontface = "bold"
  ) +
  
  scale_x_discrete(
    labels = function(x) {
      stringr::str_wrap(x, width = 32)
    }
  ) +
  
  scale_y_continuous(
    limits = c(0, 100),
    labels = scales::label_number(suffix = "%")
  ) +
  
  coord_flip() +
  
  labs(
    title = "Selected High-Churn Customer Segments",
    
    subtitle = paste0(
      "Dashed line: overall churn rate (",
      round(overall_churn_rate, 2),
      "%)"
    ),
    
    x = NULL,
    
    y = "Observed customer churn rate",
    
    caption = paste(
      "Selected exploratory segments may overlap.",
      "\nSource: IBM Telco Customer Churn Dataset"
    )
  ) +
  
  eda_theme

print(selected_churn_segments_plot)


# save the selected customer segment chart

ggsave(
  filename = file.path(
    output_dir,
    "EDA_Selected_Churn_Segments.png"
  ),
  plot = selected_churn_segments_plot,
  width = 13,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)


# get the six categorical associations with the highest effect sizes

top_categorical_associations <- chi_square_results %>%
  slice_max(
    Cramers_V,
    n = 6,
    with_ties = FALSE
  )


# create a chart showing the strongest categorical associations

top_categorical_plot <- ggplot(
  top_categorical_associations,
  aes(
    x = reorder(
      Variable,
      Cramers_V
    ),
    y = Cramers_V,
    fill = Feature_Type
  )
) +
  
  geom_col(
    width = 0.65
  ) +
  
  geom_text(
    aes(
      label = sprintf("%.3f", Cramers_V)
    ),
    hjust = -0.15,
    size = 4,
    fontface = "bold"
  ) +
  
  scale_fill_manual(
    values = c(
      "Original predictor" = "#0072B2",
      "Engineered feature" = "#009E73"
    )
  ) +
  
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, 0.2)
  ) +
  
  coord_flip() +
  
  labs(
    title = "Leading Categorical Churn Associations",
    subtitle = "Six highest observed Cramer's V effect sizes",
    x = NULL,
    y = "Cramer's V",
    fill = "Feature type"
  ) +
  
  eda_theme

print(top_categorical_plot)


# bring the main charts together for the executive summary

eda_executive_summary_plot <- (
  
  (contract_churn_plot | top_categorical_plot) /
    
    (hedges_g_plot | selected_churn_segments_plot)
  
) +
  
  plot_annotation(
    
    title = "Telecom Customer Churn: EDA Executive Summary",
    
    subtitle = paste0(
      scales::comma(total_customers),
      " customers | Overall churn: ",
      round(overall_churn_rate, 2),
      "%"
    ),
    
    caption = paste(
      "Descriptive and statistical associations",
      "do not establish causal relationships."
    ),
    
    theme = theme(
      plot.title = element_text(
        face = "bold",
        size = 23
      )
    )
  )

print(eda_executive_summary_plot)


# save the executive summary chart

ggsave(
  filename = file.path(
    output_dir,
    "EDA_Executive_Summary.png"
  ),
  plot = eda_executive_summary_plot,
  width = 24,
  height = 16,
  units = "in",
  dpi = 300,
  bg = "white"
)


# check that all final output files were created

consolidated_eda_files <- c(
  "EDA_Key_Findings.csv",
  "EDA_Business_Recommendations.csv",
  "EDA_Limitations.csv",
  "EDA_Selected_Churn_Segments.csv",
  "EDA_Selected_Churn_Segments.png",
  "EDA_Executive_Summary.png"
)

stopifnot(
  length(consolidated_eda_files) == 6,
  
  all(
    file.exists(
      file.path(
        output_dir,
        consolidated_eda_files
      )
    )
  )
)


# print a summary of the completed EDA work

cat("\nEDA consolidation completed successfully.\n")

cat("Fifteen key findings documented.\n")

cat("Eight business recommendations documented.\n")

cat("Twelve analytical limitations documented.\n")

cat("Three selected high-churn segments summarized.\n")

cat("Four consolidated CSV tables exported.\n")

cat("Two executive summary visualizations exported.\n")


# 21 final EDA output quality checks


#Define final quality assurance filenames

quality_assurance_files <- c(
  "EDA_Output_Inventory.csv",
  "EDA_Quality_Checks.csv"
)


#Identify all existing analytical output files

# Exclude quality assurance files so that sourcing
# the script repeatedly does not affect the inventory.

analytical_output_files <- setdiff(
  list.files(output_dir),
  quality_assurance_files
)

analytical_output_files <- sort(
  analytical_output_files
)

analytical_output_paths <- file.path(
  output_dir,
  analytical_output_files
)


#Identify CSV and PNG files

eda_csv_files <- analytical_output_files[
  grepl(
    "\\.csv$",
    analytical_output_files,
    ignore.case = TRUE
  )
]

eda_png_files <- analytical_output_files[
  grepl(
    "\\.png$",
    analytical_output_files,
    ignore.case = TRUE
  )
]

cat("\nExisting analytical output counts:\n")

cat(
  "CSV files:",
  length(eda_csv_files),
  "\n"
)

cat(
  "PNG files:",
  length(eda_png_files),
  "\n"
)

cat(
  "Total analytical files:",
  length(analytical_output_files),
  "\n"
)


#Validate the expected analytical file counts

stopifnot(
  length(eda_csv_files) == 42,
  
  length(eda_png_files) == 61,
  
  length(analytical_output_files) == 103,
  
  anyDuplicated(
    analytical_output_files
  ) == 0,
  
  all(
    file.exists(
      analytical_output_paths
    )
  )
)


#define all expected analytical output files

expected_analytical_files <- unique(
  c(
    
    # Data understanding and descriptive analysis
    
    "Variable_Information.csv",
    
    "Numerical_Descriptive_Statistics.csv",
    
    "Categorical_Descriptive_Statistics.csv",
    
    "Churn_Summary.csv",
    
    "Churn_Distribution.png",
    
    # Demographic and customer characteristics
    
    demographic_files,
    
    family_files,
    
    tenure_files,
    
    financial_files,
    
    contract_files,
    
    payment_billing_files,
    
    service_files,
    
    additional_service_files,
    
    correlation_files,
    
    engineered_feature_files,
    
    multivariate_files,
    
    # Statistical analysis
    
    chi_square_files,
    
    numerical_statistical_files,
    
    # Consolidated EDA findings
    
    consolidated_eda_files
  )
)

missing_analytical_files <- setdiff(
  expected_analytical_files,
  analytical_output_files
)

unexpected_analytical_files <- setdiff(
  analytical_output_files,
  expected_analytical_files
)

cat("\nMissing expected files:\n")

print(missing_analytical_files)

cat("\nUnexpected analytical files:\n")

print(unexpected_analytical_files)

stopifnot(
  length(expected_analytical_files) == 103,
  
  length(missing_analytical_files) == 0,
  
  length(unexpected_analytical_files) == 0
)


#create a reusable CSV quality checking function

check_eda_csv <- function(filename) {
  
  current_path <- file.path(
    output_dir,
    filename
  )
  
  tryCatch({
    
    imported_data <- readr::read_csv(
      current_path,
      show_col_types = FALSE
    )
    
    parsing_problem_count <- nrow(
      readr::problems(imported_data)
    )
    
    tibble(
      Filename = filename,
      
      File_Type = "CSV",
      
      File_Size_Bytes = as.numeric(
        file.info(current_path)$size
      ),
      
      Readable = TRUE,
      
      Rows = nrow(imported_data),
      
      Columns = ncol(imported_data),
      
      Parsing_Problems = parsing_problem_count,
      
      Width_Pixels = NA_integer_,
      
      Height_Pixels = NA_integer_,
      
      DPI_X = NA_real_,
      
      DPI_Y = NA_real_,
      
      Quality_Status = if_else(
        nrow(imported_data) > 0 &&
          ncol(imported_data) > 0 &&
          parsing_problem_count == 0,
        "Passed",
        "Review required"
      )
    )
    
  }, error = function(e) {
    
    warning(
      paste(
        "CSV reading failed:",
        filename,
        conditionMessage(e)
      )
    )
    
    tibble(
      Filename = filename,
      
      File_Type = "CSV",
      
      File_Size_Bytes = as.numeric(
        file.info(current_path)$size
      ),
      
      Readable = FALSE,
      
      Rows = NA_integer_,
      
      Columns = NA_integer_,
      
      Parsing_Problems = NA_integer_,
      
      Width_Pixels = NA_integer_,
      
      Height_Pixels = NA_integer_,
      
      DPI_X = NA_real_,
      
      DPI_Y = NA_real_,
      
      Quality_Status = "Review required"
    )
  })
}


#create a reusable PNG quality checking function

check_eda_png <- function(filename) {
  
  current_path <- file.path(
    output_dir,
    filename
  )
  
  tryCatch({
    
    imported_image <- png::readPNG(
      current_path,
      native = TRUE,
      info = TRUE
    )
    
    image_dimensions <- dim(
      imported_image
    )
    
    image_information <- attr(
      imported_image,
      "info"
    )
    
    dpi_x <- NA_real_
    
    dpi_y <- NA_real_
    
    if (
      !is.null(image_information$dpi)
    ) {
      
      image_dpi <- as.numeric(
        image_information$dpi
      )
      
      if (length(image_dpi) >= 1) {
        dpi_x <- image_dpi[1]
      }
      
      if (length(image_dpi) >= 2) {
        dpi_y <- image_dpi[2]
      }
    }
    
    width_pixels <- image_dimensions[2]
    
    height_pixels <- image_dimensions[1]
    
    dpi_valid <- (
      is.finite(dpi_x) &&
        is.finite(dpi_y) &&
        abs(dpi_x - 300) <= 1 &&
        abs(dpi_y - 300) <= 1
    )
    
    dimension_valid <- (
      width_pixels >= 1500 &&
        height_pixels >= 1200
    )
    
    tibble(
      Filename = filename,
      
      File_Type = "PNG",
      
      File_Size_Bytes = as.numeric(
        file.info(current_path)$size
      ),
      
      Readable = TRUE,
      
      Rows = NA_integer_,
      
      Columns = NA_integer_,
      
      Parsing_Problems = NA_integer_,
      
      Width_Pixels = width_pixels,
      
      Height_Pixels = height_pixels,
      
      DPI_X = dpi_x,
      
      DPI_Y = dpi_y,
      
      Quality_Status = if_else(
        dpi_valid && dimension_valid,
        "Passed",
        "Review required"
      )
    )
    
  }, error = function(e) {
    
    warning(
      paste(
        "PNG reading failed:",
        filename,
        conditionMessage(e)
      )
    )
    
    tibble(
      Filename = filename,
      
      File_Type = "PNG",
      
      File_Size_Bytes = as.numeric(
        file.info(current_path)$size
      ),
      
      Readable = FALSE,
      
      Rows = NA_integer_,
      
      Columns = NA_integer_,
      
      Parsing_Problems = NA_integer_,
      
      Width_Pixels = NA_integer_,
      
      Height_Pixels = NA_integer_,
      
      DPI_X = NA_real_,
      
      DPI_Y = NA_real_,
      
      Quality_Status = "Review required"
    )
  })
}


# 21.8 Check all analytical CSV files

csv_quality_results <- bind_rows(
  lapply(
    eda_csv_files,
    check_eda_csv
  )
)

cat("\nCSV quality checking completed.\n")


#check all analytical PNG files

png_quality_results <- bind_rows(
  lapply(
    eda_png_files,
    check_eda_png
  )
)

cat("\nPNG quality checking completed.\n")


#combine all output inventory information

eda_output_inventory <- bind_rows(
  csv_quality_results,
  png_quality_results
) %>%
  
  mutate(
    
    Relative_Path = paste0(
      output_dir,
      "/",
      Filename
    ),
    
    File_Size_KB = round(
      File_Size_Bytes / 1024,
      2
    ),
    
    File_Size_MB = round(
      File_Size_Bytes / (1024^2),
      3
    )
  ) %>%
  
  select(
    Filename,
    Relative_Path,
    File_Type,
    File_Size_Bytes,
    File_Size_KB,
    File_Size_MB,
    Readable,
    Rows,
    Columns,
    Parsing_Problems,
    Width_Pixels,
    Height_Pixels,
    DPI_X,
    DPI_Y,
    Quality_Status
  ) %>%
  
  arrange(
    File_Type,
    Filename
  )


#identify files requiring additional review

eda_files_requiring_review <-
  eda_output_inventory %>%
  
  filter(
    Quality_Status != "Passed" |
      is.na(File_Size_Bytes) |
      File_Size_Bytes <= 0
  )

cat("\nFiles requiring additional review:\n")

print(
  eda_files_requiring_review,
  n = Inf,
  width = Inf
)


#calculate output storage summaries

eda_storage_summary <- eda_output_inventory %>%
  
  group_by(File_Type) %>%
  
  summarise(
    
    Number_of_Files = n(),
    
    Total_Size_MB = round(
      sum(File_Size_Bytes) / (1024^2),
      3
    ),
    
    Largest_File_MB = round(
      max(File_Size_Bytes) / (1024^2),
      3
    ),
    
    Passed_Quality_Checks = sum(
      Quality_Status == "Passed"
    ),
    
    .groups = "drop"
  )

cat("\nEDA output storage summary:\n")

print(
  eda_storage_summary,
  width = Inf
)


#identify unusually large output files
#use 50 MiB as a practical GitHub review threshold.

large_eda_files <- eda_output_inventory %>%
  
  filter(
    File_Size_Bytes >= 50 * 1024^2
  ) %>%
  
  select(
    Filename,
    File_Size_MB
  )

cat("\nFiles at or above 50 MiB:\n")

print(
  large_eda_files,
  n = Inf,
  width = Inf
)


#create the final quality assurance summary

eda_quality_checks <- tibble(
  
  Quality_Check = c(
    "Expected analytical file count",
    "Expected CSV file count",
    "Expected PNG file count",
    "Expected filenames match",
    "No duplicate filenames",
    "All analytical files readable",
    "All analytical files non-empty",
    "All CSV tables readable and non-empty",
    "No CSV parsing problems",
    "All PNG dimensions acceptable",
    "All PNG resolution metadata near 300 DPI",
    "No files at or above 50 MiB",
    "Evidence file references valid",
    "Recommendation references valid"
  ),
  
  Passed = c(
    
    nrow(eda_output_inventory) == 103,
    
    nrow(csv_quality_results) == 42,
    
    nrow(png_quality_results) == 61,
    
    length(missing_analytical_files) == 0 &&
      length(unexpected_analytical_files) == 0,
    
    anyDuplicated(
      eda_output_inventory$Filename
    ) == 0,
    
    all(
      eda_output_inventory$Readable
    ),
    
    all(
      is.finite(
        eda_output_inventory$File_Size_Bytes
      ) &
        eda_output_inventory$File_Size_Bytes > 0
    ),
    
    all(
      csv_quality_results$Readable &
        csv_quality_results$Rows > 0 &
        csv_quality_results$Columns > 0,
      na.rm = FALSE
    ),
    
    all(
      csv_quality_results$Parsing_Problems == 0
    ),
    
    all(
      png_quality_results$Width_Pixels >= 1500 &
        png_quality_results$Height_Pixels >= 1200
    ),
    
    all(
      is.finite(png_quality_results$DPI_X) &
        is.finite(png_quality_results$DPI_Y) &
        abs(png_quality_results$DPI_X - 300) <= 1 &
        abs(png_quality_results$DPI_Y - 300) <= 1
    ),
    
    nrow(large_eda_files) == 0,
    
    all(
      file.exists(
        file.path(
          output_dir,
          finding_evidence_files
        )
      )
    ),
    
    all(
      recommendation_finding_ids %in%
        eda_key_findings$Finding_ID
    )
  )
) %>%
  
  mutate(
    
    Passed = coalesce(
      Passed,
      FALSE
    ),
    
    Status = if_else(
      Passed,
      "Passed",
      "Review required"
    )
  )

cat("\nFinal EDA quality assurance results:\n")

print(
  eda_quality_checks,
  n = Inf,
  width = Inf
)


#export the analytical output inventory

write_csv(
  
  eda_output_inventory,
  
  file.path(
    output_dir,
    "EDA_Output_Inventory.csv"
  )
)


#export the quality assurance results

write_csv(
  
  eda_quality_checks,
  
  file.path(
    output_dir,
    "EDA_Quality_Checks.csv"
  )
)


# 21.17 Verify the final output files

stopifnot(
  
  all(
    file.exists(
      file.path(
        output_dir,
        quality_assurance_files
      )
    )
  ),
  
  length(
    list.files(output_dir)
  ) == 105
)


#display the final quality assurance status

cat("\nFinal EDA output quality checking completed.\n")

cat(
  "Analytical output files:",
  nrow(eda_output_inventory),
  "\n"
)

cat(
  "Quality checks passed:",
  sum(eda_quality_checks$Passed),
  "of",
  nrow(eda_quality_checks),
  "\n"
)

cat(
  "Files requiring review:",
  nrow(eda_files_requiring_review),
  "\n"
)

cat(
  "Total EDA output files:",
  length(list.files(output_dir)),
  "\n"
)

if (
  all(eda_quality_checks$Passed) &&
  nrow(eda_files_requiring_review) == 0
) {
  
  cat(
    "All automated EDA quality checks passed.\n"
  )
  
} else {
  
  cat(
    "Some EDA outputs require additional review.\n"
  )
}

cat(
  "Manual visualization inspection is still required.\n"
)

