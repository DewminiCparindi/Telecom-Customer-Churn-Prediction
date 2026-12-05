# ==================================================
# PUSL2076 - Telecom Customer Churn Prediction
# Member 1 - K-Means Clustering
# ==================================================

# Section 1: Load packages

library(ggplot2)
library(dplyr)
library(tidyr)
library(cluster)
library(scales)
library(patchwork)

set.seed(42)

dir.create("Outputs/Clustering",
           recursive = TRUE,
           showWarnings = FALSE)

dir.create("Models", showWarnings = FALSE)

# Section 2: Import cleaned dataset

stopifnot(file.exists("Dataset/Cleaned_Data.csv"))

customer_data <- read.csv(
  "Dataset/Cleaned_Data.csv",
  stringsAsFactors = FALSE
)

cat("Dataset dimensions:\n")
print(dim(customer_data))

# Section 3: Select clustering features

clustering_features <- customer_data %>%
  select(tenure, MonthlyCharges, TotalCharges)

cat("\nSelected clustering features:\n")
print(head(clustering_features))

# Section 4: Data validation

stopifnot(nrow(customer_data) == 7043)

stopifnot(all(sapply(clustering_features, is.numeric)))

stopifnot(!anyNA(clustering_features))

stopifnot(all(is.finite(as.matrix(clustering_features))))

stopifnot(all(sapply(clustering_features, sd) > 0))

cat("\nMissing values:\n")
print(colSums(is.na(clustering_features)))

cat("\nDescriptive statistics:\n")
print(summary(clustering_features))

# Section 5: Standardize clustering features

scaled_data <- scale(clustering_features)

cat("\nStandardized feature means:\n")
print(round(colMeans(scaled_data), 6))

cat("\nStandardized feature standard deviations:\n")
print(round(apply(scaled_data, 2, sd), 6))

stopifnot(all(abs(colMeans(scaled_data)) < 1e-8))

stopifnot(all(abs(apply(scaled_data, 2, sd) - 1) < 1e-8))

cat("\nDATA PREPARATION COMPLETED SUCCESSFULLY\n")

# Section 6: Feature correlation analysis

correlation_matrix <- cor(clustering_features)

cat("\nFeature correlation matrix:\n")
print(round(correlation_matrix, 3))

write.csv(
  correlation_matrix,
  "Outputs/Clustering/Feature_Correlation.csv"
)

# Section 7: Elbow Method

set.seed(42)

wss <- sapply(1:10, function(k) {
  kmeans(
    scaled_data,
    centers = k,
    nstart = 25,
    iter.max = 300,
    algorithm = "Lloyd"
  )$tot.withinss
})

elbow_results <- data.frame(
  K = 1:10,
  WSS = wss
)

print(elbow_results)

elbow_plot <- ggplot(
  elbow_results,
  aes(x = K, y = WSS)
) +
  geom_line(color = "#0072B2", linewidth = 1) +
  geom_point(color = "#D55E00", size = 3) +
  scale_x_continuous(breaks = 1:10) +
  labs(
    title = "Elbow Method for Optimal K",
    x = "Number of clusters (K)",
    y = "Within-cluster sum of squares"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  "Outputs/Clustering/Elbow_Plot.png",
  elbow_plot,
  width = 9,
  height = 6,
  dpi = 300
)

write.csv(
  elbow_results,
  "Outputs/Clustering/Elbow_Results.csv",
  row.names = FALSE
)

print(elbow_plot)

# Section 8: Silhouette analysis

# Use a reproducible sample to reduce memory usage

set.seed(42)

sample_indices <- sample(
  seq_len(nrow(scaled_data)),
  size = min(2000, nrow(scaled_data))
)

sample_distances <- dist(
  scaled_data[sample_indices, , drop = FALSE]
)

silhouette_scores <- sapply(2:10, function(k) {
  
  set.seed(42)
  
  model <- kmeans(
    scaled_data,
    centers = k,
    nstart = 25,
    iter.max = 100
  )
  
  silhouette_values <- silhouette(
    model$cluster[sample_indices],
    sample_distances
  )
  
  mean(silhouette_values[, 3])
})

silhouette_results <- data.frame(
  K = 2:10,
  Silhouette_Score = silhouette_scores
)

print(silhouette_results)

silhouette_plot <- ggplot(
  silhouette_results,
  aes(x = K, y = Silhouette_Score)
) +
  geom_line(color = "#0072B2", linewidth = 1) +
  geom_point(color = "#D55E00", size = 3) +
  scale_x_continuous(breaks = 2:10) +
  labs(
    title = "Silhouette Analysis for Optimal K",
    subtitle = "Evaluation using 2,000 sampled customers",
    x = "Number of clusters (K)",
    y = "Average Silhouette Score"
  ) +
  theme_minimal(base_size = 13)

ggsave(
  "Outputs/Clustering/Silhouette_Plot.png",
  silhouette_plot,
  width = 9,
  height = 6,
  dpi = 300
)

write.csv(
  silhouette_results,
  "Outputs/Clustering/Silhouette_Results.csv",
  row.names = FALSE
)

print(silhouette_plot)

suggested_k <- silhouette_results$K[
  which.max(silhouette_results$Silhouette_Score)
]

cat("\nK suggested by Silhouette analysis:",
    suggested_k, "\n")

cat("\nOPTIMAL K ANALYSIS COMPLETED\n")

# Section 9: Final K-Means model

optimal_k <- suggested_k

set.seed(42)

final_kmeans <- kmeans(
  scaled_data,
  centers = optimal_k,
  nstart = 25,
  iter.max = 100
)

cat("\nSelected number of clusters:", optimal_k, "\n")

cat("\nCluster sizes:\n")
print(final_kmeans$size)

cat("\nCluster centers:\n")
print(round(final_kmeans$centers, 3))

stopifnot(final_kmeans$iter <= 300)
stopifnot(sum(final_kmeans$size) == nrow(customer_data))
stopifnot(all(final_kmeans$size > 0))

# Calculate final clustering evaluation metrics

final_silhouette <- silhouette(
  final_kmeans$cluster[sample_indices],
  sample_distances
)

final_silhouette_score <- mean(final_silhouette[, 3])

explained_variation <- final_kmeans$betweenss /
  final_kmeans$totss * 100

clustering_metrics <- data.frame(
  Optimal_K = optimal_k,
  Total_Customers = nrow(customer_data),
  Silhouette_Score = final_silhouette_score,
  Total_WSS = final_kmeans$tot.withinss,
  Between_Cluster_SS = final_kmeans$betweenss,
  Explained_Variation_Percentage = explained_variation
)

print(clustering_metrics)

write.csv(
  clustering_metrics,
  "Outputs/Clustering/Clustering_Metrics.csv",
  row.names = FALSE
)

# Save model and preprocessing parameters

saveRDS(
  list(
    model = final_kmeans,
    features = names(clustering_features),
    center = attr(scaled_data, "scaled:center"),
    scale = attr(scaled_data, "scaled:scale")
  ),
  "Models/KMeans_Clustering.rds"
)

# Assign customers to clusters

customer_data$Cluster <- factor(final_kmeans$cluster)

write.csv(
  customer_data,
  "Outputs/Clustering/Clustered_Customers.csv",
  row.names = FALSE
)

cat("\nFINAL K-MEANS MODEL COMPLETED SUCCESSFULLY\n")

# Section 10: Customer cluster profiling

stopifnot(!anyNA(customer_data$Churn))
stopifnot(all(customer_data$Churn %in% c("Yes", "No")))

cluster_profile <- customer_data %>%
  group_by(Cluster) %>%
  summarise(
    Customers = n(),
    Average_Tenure = mean(tenure),
    Average_MonthlyCharges = mean(MonthlyCharges),
    Average_TotalCharges = mean(TotalCharges),
    Churned_Customers = sum(Churn == "Yes"),
    Retained_Customers = sum(Churn == "No"),
    Churn_Rate = mean(Churn == "Yes") * 100,
    .groups = "drop"
  ) %>%
  mutate(
    Customer_Percentage = Customers /
      nrow(customer_data) * 100
  )

print(cluster_profile, width = Inf)

write.csv(
  cluster_profile,
  "Outputs/Clustering/Cluster_Profile.csv",
  row.names = FALSE
)

stopifnot(sum(cluster_profile$Customers) == 7043)
stopifnot(sum(cluster_profile$Churned_Customers) == 1869)

cat("\nCLUSTER PROFILING COMPLETED\n")

# Section 11: Cluster visualizations

cluster_size_plot <- ggplot(
  cluster_profile,
  aes(x = Cluster, y = Customers, fill = Cluster)
) +
  geom_col(width = 0.65) +
  geom_text(
    aes(label = Customers),
    vjust = -0.5
  ) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Customer Distribution by Cluster",
    x = "Customer cluster",
    y = "Number of customers"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none")

overall_churn <- mean(customer_data$Churn == "Yes") * 100

cluster_churn_plot <- ggplot(
  cluster_profile,
  aes(x = Cluster, y = Churn_Rate, fill = Cluster)
) +
  geom_col(width = 0.65) +
  geom_text(
    aes(label = sprintf("%.2f%%", Churn_Rate)),
    vjust = -0.5
  ) +
  geom_hline(
    yintercept = overall_churn,
    linetype = "dashed"
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    labels = label_number(suffix = "%")
  ) +
  labs(
    title = "Customer Churn Rate by Cluster",
    subtitle = "Dashed line: overall churn rate (26.54%)",
    x = "Customer cluster",
    y = "Churn rate"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none")

ggsave(
  "Outputs/Clustering/Cluster_Size.png",
  cluster_size_plot,
  width = 9, height = 6, dpi = 300
)

ggsave(
  "Outputs/Clustering/Cluster_Churn_Rate.png",
  cluster_churn_plot,
  width = 9, height = 6, dpi = 300
)

# Section 12: PCA visualization

pca_model <- prcomp(
  scaled_data,
  center = FALSE,
  scale. = FALSE
)

pca_variance <- pca_model$sdev^2 /
  sum(pca_model$sdev^2) * 100

pca_data <- data.frame(
  PC1 = pca_model$x[, 1],
  PC2 = pca_model$x[, 2],
  Cluster = customer_data$Cluster
)

pca_plot <- ggplot(
  pca_data,
  aes(x = PC1, y = PC2, color = Cluster)
) +
  geom_point(alpha = 0.5, size = 1.5) +
  labs(
    title = "K-Means Customer Segmentation",
    subtitle = "Principal Component Analysis",
    x = sprintf("PC1 (%.2f%%)", pca_variance[1]),
    y = sprintf("PC2 (%.2f%%)", pca_variance[2])
  ) +
  theme_minimal(base_size = 13)

ggsave(
  "Outputs/Clustering/PCA_Cluster_Visualization.png",
  pca_plot,
  width = 10, height = 7, dpi = 300
)

write.csv(
  data.frame(
    Component = paste0("PC", 1:3),
    Explained_Variance = pca_variance
  ),
  "Outputs/Clustering/PCA_Variance.csv",
  row.names = FALSE
)
# Section 13: Feature sensitivity analysis

reduced_data <- scale(
  clustering_features[, c("tenure", "MonthlyCharges")]
)

reduced_distances <- dist(
  reduced_data[sample_indices, , drop = FALSE]
)

set.seed(42)

reduced_model <- kmeans(
  reduced_data,
  centers = optimal_k,
  nstart = 25,
  iter.max = 100
)

reduced_silhouette <- mean(
  silhouette(
    reduced_model$cluster[sample_indices],
    reduced_distances
  )[, 3]
)

sensitivity_results <- data.frame(
  Feature_Set = c("Three features", "Two features"),
  K = optimal_k,
  Silhouette_Score = c(
    final_silhouette_score,
    reduced_silhouette
  )
)

print(sensitivity_results)

write.csv(
  sensitivity_results,
  "Outputs/Clustering/Feature_Sensitivity_Analysis.csv",
  row.names = FALSE
)

cat("\nCLUSTER ANALYSIS COMPLETED SUCCESSFULLY\n")

# Section 14: Customer segment interpretation

segment_names <- c(
  "1" = "Short-tenure low-spending customers",
  "2" = "Long-tenure low-spending customers",
  "3" = "Short-tenure high-spending customers",
  "4" = "Long-tenure high-spending customers"
)

cluster_profile$Segment <- unname(
  segment_names[as.character(cluster_profile$Cluster)]
)

cluster_profile$Retention_Priority <- ifelse(
  cluster_profile$Churn_Rate >= 40, "High",
  ifelse(cluster_profile$Churn_Rate >= 20,
         "Medium", "Low")
)

write.csv(
  cluster_profile,
  "Outputs/Clustering/Cluster_Profile.csv",
  row.names = FALSE
)

print(cluster_profile, width = Inf)

cat("\nCUSTOMER SEGMENT IDENTIFICATION COMPLETED\n")

# Section 15: Final validation

stopifnot(
  optimal_k == 4,
  length(final_kmeans$cluster) == 7043,
  length(unique(final_kmeans$cluster)) == 4,
  !anyNA(final_kmeans$cluster),
  sum(cluster_profile$Customers) == 7043,
  sum(cluster_profile$Churned_Customers) == 1869,
  sum(cluster_profile$Retained_Customers) == 5174,
  !anyNA(cluster_profile$Segment),
  is.finite(final_silhouette_score),
  final_silhouette_score > 0,
  file.exists("Models/KMeans_Clustering.rds")
)

cat("\nALL K-MEANS VALIDATION CHECKS PASSED\n")
