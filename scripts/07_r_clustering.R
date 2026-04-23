# =========================================================
# 0) Install and load packages
# =========================================================
options(repos = c(CRAN = "https://cloud.r-project.org"))
install.packages("arrow")
install.packages("mclust")
install.packages("cluster")
library(arrow)
library(mclust)
library(cluster)

# =========================================================
# 1) Set working directory
# =========================================================
# setwd("path/to/your/data_processed")  # Set to directory containing master_features.parquet
getwd()
list.files()

# =========================================================
# 2) Read the parquet file
# =========================================================
df <- read_parquet("../data_processed/master_features.parquet")
dim(df)
head(df)

# =========================================================
# 3) Remove ID column
# =========================================================
df_model <- df[, !(names(df) %in% "partyid")]

# =========================================================
# 4) Keep only numeric and logical columns
# =========================================================
df_num <- df_model[, sapply(df_model, function(x) is.numeric(x) || is.logical(x))]

for (col in names(df_num)) {
  if (is.logical(df_num[[col]])) {
    df_num[[col]] <- as.numeric(df_num[[col]])
  }
}
dim(df_num)

# =========================================================
# 5) Drop columns with more than 80% missing values
# =========================================================
missing_frac <- sapply(df_num, function(x) mean(is.na(x)))
df_num <- df_num[, missing_frac < 0.80]
dim(df_num)

# =========================================================
# 6) Impute missing values with median
# =========================================================
for (j in 1:ncol(df_num)) {
  if (any(is.na(df_num[, j]))) {
    med_val <- median(df_num[, j], na.rm = TRUE)
    df_num[is.na(df_num[, j]), j] <- med_val
  }
}
sum(is.na(df_num))

# =========================================================
# 7) Remove zero / near-zero variance columns
# =========================================================
var_vec <- apply(df_num, 2, var, na.rm = TRUE)
df_num <- df_num[, var_vec > 0]

var_vec <- apply(df_num, 2, var, na.rm = TRUE)
df_num <- df_num[, var_vec > 1e-8]
dim(df_num)

# =========================================================
# 8) Scale data
# =========================================================
X_scaled <- scale(df_num)

# =========================================================
# 9) Remove extreme outlier rows
# A row is flagged if any scaled feature has |z| > 5
# =========================================================
z_scores <- abs(X_scaled)
row_outliers <- apply(z_scores, 1, function(x) any(x > 5))
table(row_outliers)

X_scaled_clean <- X_scaled[!row_outliers, ]
df_num_clean <- df_num[!row_outliers, ]
dim(X_scaled_clean)
dim(df_num_clean)

# =========================================================
# 10) PCA on cleaned data
# Keep 50% variance, capped at 10 PCs for stability
# =========================================================
pca_fit <- prcomp(X_scaled_clean, center = FALSE, scale. = FALSE)

cumvar <- cumsum(pca_fit$sdev^2) / sum(pca_fit$sdev^2)
ncomp <- min(which(cumvar >= 0.50)[1], 10)
print(ncomp)
print(cumvar[ncomp])

X_pca <- pca_fit$x[, 1:ncomp]
dim(X_pca)

# =========================================================
# 10A) K-means diagnostics: Elbow + Silhouette
# =========================================================
wss <- numeric(8)
set.seed(42)
for (k in 2:8) {
  km <- kmeans(X_pca, centers = k, nstart = 20)
  wss[k] <- km$tot.withinss
}

sil_scores <- numeric(8)
set.seed(42)
for (k in 2:8) {
  km <- kmeans(X_pca, centers = k, nstart = 20)
  sil <- silhouette(km$cluster, dist(X_pca))
  sil_scores[k] <- mean(sil[, 3])
}

print(data.frame(
  k = 2:8,
  wss = wss[2:8],
  silhouette = sil_scores[2:8]
))

# =========================================================
# 11) Compare candidate cluster solutions
# Restrict to interpretable range G = 2:4
# =========================================================
mc_compare <- Mclust(
  X_pca,
  G = 2:4,
  modelNames = c("EII", "VII")
)
summary(mc_compare)

# =========================================================
# 12) Force 3 clusters for interpretability
# =========================================================
mc <- Mclust(
  X_pca,
  G = 3,
  modelNames = c("EII", "VII")
)
summary(mc)

clusters <- mc$classification
table(clusters)

# =========================================================
# 13) Silhouette score for final Mclust solution
# =========================================================
mclust_sil <- silhouette(clusters, dist(X_pca))
avg_mclust_sil <- mean(mclust_sil[, 3])
print(avg_mclust_sil)

# =========================================================
# 14) Add cluster labels back to cleaned dataset
# =========================================================
df_clustered <- df_num_clean
df_clustered$cluster <- clusters

# =========================================================
# 15) Cluster profiling
# =========================================================
cluster_profile <- aggregate(
  df_clustered[, !(names(df_clustered) %in% "cluster")],
  by = list(cluster = df_clustered$cluster),
  FUN = mean
)
print(cluster_profile)

# =========================================================
# 16) Cluster sizes as percentages
# =========================================================
cluster_counts <- table(clusters)
cluster_pct <- round(100 * cluster_counts / length(clusters), 2)
print(cluster_counts)
print(cluster_pct)

# =========================================================
# 17) Top variables that differ most across clusters
# =========================================================
cluster_means <- aggregate(
  df_clustered[, !(names(df_clustered) %in% "cluster")],
  by = list(cluster = df_clustered$cluster),
  FUN = mean
)

mean_matrix <- as.matrix(cluster_means[, -1])
var_range <- apply(mean_matrix, 2, function(x) max(x) - min(x))
top_vars <- sort(var_range, decreasing = TRUE)[1:min(20, length(var_range))]
print(top_vars)

top_var_names <- names(top_vars)
top_profile <- cluster_means[, c("cluster", top_var_names)]
print(top_profile)

# =========================================================
# 18) Plot all major outputs
# =========================================================
par(mfrow = c(2, 2))

plot(pca_fit, type = "l", main = "Scree Plot")

plot(
  2:8, wss[2:8],
  type = "b", pch = 19,
  xlab = "Number of clusters (k)",
  ylab = "Total within-cluster sum of squares",
  main = "Elbow Method on PCA Data"
)

plot(
  2:8, sil_scores[2:8],
  type = "b", pch = 19,
  xlab = "Number of clusters (k)",
  ylab = "Average silhouette score",
  main = "Silhouette Scores for K-means on PCA Data"
)

plot(
  X_pca[, 1], X_pca[, 2],
  col = clusters,
  pch = 19,
  xlab = "PC1",
  ylab = "PC2",
  main = "Refined Mclust Clusters in PCA Space"
)

par(mfrow = c(1, 1))

# =========================================================
# 19) Additional Mclust plots
# =========================================================
plot(mc_compare, what = "BIC")

plot(
  mclust_sil,
  main = "Silhouette Plot for Final Mclust Solution"
)
