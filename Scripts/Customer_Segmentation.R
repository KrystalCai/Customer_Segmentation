# Step 1: Load dataset
# Load required packages
library(dplyr)
library(ggplot2)
library(corrplot)
library(tidyr)
library(fmsb)
library(tibble)
library(scales)


# Read the dataset
df <- read.csv("~/Desktop/Customer_Segmentation/marketing_campaign.csv", sep = "\t")
cat("Original dataset shape:", dim(df), "\n")
head(df)
df<- df %>% select(-ID)
cat("Updated dataset shape:", dim(df), "\n")




# Step 2: Data exploration and cleaning
# Summary statistics
summary(df)
# Check for missing values
cat("Missing values per column:\n")
print(colSums(is.na(df)))
# Check data types
str(df)





# Step 3: Data cleaning
# Drop constant columns
df <- df %>% select(-Z_CostContact, -Z_Revenue)
# Remove rows with NA in Income
df <- df %>% filter(!is.na(Income))
# Remove unrealistic Year_Birth values (e.g., before 1940)
df <- df %>% filter(Year_Birth >= 1940)
# Convert Dt_Customer to Date
df$Dt_Customer <- as.Date(df$Dt_Customer, format="%d-%m-%Y")
# Check updated dataset shape
cat("Updated dataset shape after cleaning:", dim(df), "\n")






# Step 4: Feature Engineering
# 1. Customer Age
df$Age <- 2021 - df$Year_Birth

# 2. Family Size
df$Family_Size <- df$Kidhome + df$Teenhome

# 3. Total Spending
df$Total_Spending <- df$MntWines + df$MntFruits + df$MntMeatProducts +
  df$MntFishProducts + df$MntSweetProducts + df$MntGoldProds

# 4. Total Purchases
df$Total_Purchases <- df$NumDealsPurchases + df$NumWebPurchases +
  df$NumCatalogPurchases + df$NumStorePurchases

# 5. Convert categorical variables to factors
df$Education <- as.factor(df$Education)
df$Marital_Status <- as.factor(df$Marital_Status)

# Check new variables
head(df[, c("Year_Birth", "Age", "Family_Size", "Total_Spending", "Total_Purchases")])



# Age distribution
ggplot(df, aes(x = Age)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white", alpha = 0.7) +
  labs(title = "Age Distribution", x = "Age", y = "Count")

# Income distribution (remove extreme outliers to improve readability)
ggplot(df %>% filter(Income < 200000), aes(x = Income)) +
  geom_histogram(binwidth = 5000, fill = "darkgreen", color = "white", alpha = 0.7) +
  labs(title = "Income Distribution (<200K)", x = "Income", y = "Count")

# Total Spending distribution
ggplot(df, aes(x = Total_Spending)) +
  geom_histogram(binwidth = 100, fill = "purple", color = "white", alpha = 0.7) +
  labs(title = "Total Spending Distribution", x = "Total Spending", y = "Count")

# Family size distribution
ggplot(df, aes(x = Family_Size)) +
  geom_bar(fill = "orange", color = "black", alpha = 0.7) +
  labs(title = "Family Size Distribution", x = "Family Size", y = "Count")


# Select only numeric columns
numeric_df <- df %>% select_if(is.numeric)

# Compute correlation matrix
cor_matrix <- cor(numeric_df, use = "complete.obs")

# Plot correlation heatmap
corrplot(cor_matrix, method = "color", type = "upper",
         tl.col = "black", tl.srt = 45,
         tl.cex = 0.6,
         addCoef.col = "purple", number.cex = 0.5,
         col = colorRampPalette(c("blue", "white", "red"))(200),
         title = "Correlation Heatmap", mar = c(0,0,1,0))










# Education distribution
ggplot(df, aes(x = Education)) +
  geom_bar(fill = "steelblue") +
  geom_text(stat='count', aes(label=..count..), vjust=-0.5, size=3) +
  theme_minimal() +
  labs(title = "Distribution of Education", x = "Education Level", y = "Count")

# Marital Status distribution
ggplot(df, aes(x = Marital_Status)) +
  geom_bar(fill = "tomato") +
  geom_text(stat='count', aes(label=..count..), vjust=-0.5, size=3) +
  theme_minimal() +
  labs(title = "Distribution of Marital Status", x = "Marital Status", y = "Count")




# Boxplot of Age by Education
ggplot(df, aes(x = Education, y = Age, fill = Education)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Age Distribution by Education", x = "Education", y = "Age") +
  theme(legend.position = "none")

# Boxplot of Income by Education
ggplot(df, aes(x = Education, y = Income, fill = Education)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Income Distribution by Education", x = "Education", y = "Income") +
  theme(legend.position = "none")

# Boxplot of Total Spending by Marital Status
ggplot(df, aes(x = Marital_Status, y = Total_Spending, fill = Marital_Status)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Total Spending by Marital Status", x = "Marital Status", y = "Total Spending") +
  theme(legend.position = "none")




# Select numeric features for clustering
numeric_features <- df %>% 
  select(Age, Income, Family_Size, Total_Spending, Total_Purchases, Recency,
         MntWines, MntFruits, MntMeatProducts, MntFishProducts, MntSweetProducts, MntGoldProds,
         NumDealsPurchases, NumWebPurchases, NumCatalogPurchases, NumStorePurchases, NumWebVisitsMonth)

# Standardize numeric features
numeric_scaled <- scale(numeric_features)

# Check the first few rows
head(numeric_scaled)






# Set seed for reproducibility
set.seed(123)

# Perform K-means clustering with 4 clusters
kmeans_result <- kmeans(numeric_scaled, centers = 4, nstart = 25)

# Check cluster assignments
head(kmeans_result$cluster)

# Add cluster labels to the original dataset
df$Cluster <- as.factor(kmeans_result$cluster)

# View distribution of clusters
table(df$Cluster)






# Compute cluster-wise summary for numeric variables
cluster_summary <- df %>%
  group_by(Cluster) %>%
  summarise(
    Age = mean(Age, na.rm = TRUE),
    Income = mean(Income, na.rm = TRUE),
    Family_Size = mean(Family_Size, na.rm = TRUE),
    Total_Spending = mean(Total_Spending, na.rm = TRUE),
    Total_Purchases = mean(Total_Purchases, na.rm = TRUE),
    Recency = mean(Recency, na.rm = TRUE),
    MntWines = mean(MntWines, na.rm = TRUE),
    MntFruits = mean(MntFruits, na.rm = TRUE),
    MntMeatProducts = mean(MntMeatProducts, na.rm = TRUE),
    MntFishProducts = mean(MntFishProducts, na.rm = TRUE),
    MntSweetProducts = mean(MntSweetProducts, na.rm = TRUE),
    MntGoldProds = mean(MntGoldProds, na.rm = TRUE),
    NumDealsPurchases = mean(NumDealsPurchases, na.rm = TRUE),
    NumWebPurchases = mean(NumWebPurchases, na.rm = TRUE),
    NumCatalogPurchases = mean(NumCatalogPurchases, na.rm = TRUE),
    NumStorePurchases = mean(NumStorePurchases, na.rm = TRUE),
    NumWebVisitsMonth = mean(NumWebVisitsMonth, na.rm = TRUE),
    AcceptedCmp1 = mean(AcceptedCmp1, na.rm = TRUE),
    AcceptedCmp2 = mean(AcceptedCmp2, na.rm = TRUE),
    AcceptedCmp3 = mean(AcceptedCmp3, na.rm = TRUE),
    AcceptedCmp4 = mean(AcceptedCmp4, na.rm = TRUE),
    AcceptedCmp5 = mean(AcceptedCmp5, na.rm = TRUE),
    Response = mean(Response, na.rm = TRUE)
  )

# View cluster summary
print(cluster_summary)







# Cluster distribution bar plot
cluster_counts <- table(df$Cluster)
cluster_counts_df <- as.data.frame(cluster_counts)
colnames(cluster_counts_df) <- c("Cluster", "Count")

ggplot(cluster_counts_df, aes(x = Cluster, y = Count, fill = Cluster)) +
  geom_bar(stat = "identity") +
  theme_minimal() +
  ggtitle("Customer Distribution by Cluster") +
  ylab("Number of Customers") +
  xlab("Cluster")

# Prepare data for radar chart
# Select numeric features for radar chart
radar_data <- cluster_summary %>%
  select(Cluster, Age, Income, Family_Size, Total_Spending, Total_Purchases) %>%
  column_to_rownames("Cluster")

# Normalize values to 0-1 scale for radar chart
radar_scaled <- as.data.frame(lapply(radar_data, function(x) (x - min(x)) / (max(x) - min(x))))

# fmsb radar chart requires max and min rows
radar_plot_data <- rbind(rep(1, ncol(radar_scaled)), rep(0, ncol(radar_scaled)), radar_scaled)
rownames(radar_plot_data)[3:6] <- paste("Cluster", 1:4)

# Plot radar chart
radarchart(radar_plot_data, axistype=1,
           pcol=c("red","blue","green","purple"), 
           pfcol=c(scales::alpha("red",0.3),
                   scales::alpha("blue",0.3),
                   scales::alpha("green",0.3),
                   scales::alpha("purple",0.3)),
           plwd=2, cglcol="grey", cglty=1, axislabcol="grey",
           caxislabels=seq(0,1,0.2), vlcex=0.8,
           title="Cluster Feature Comparison (Normalized)")







# Prepare data for radar chart
# Select numeric features for radar chart
radar_data <- cluster_summary %>%
  select(Cluster, Age, Income, Family_Size, Total_Spending, Total_Purchases) %>%
  column_to_rownames("Cluster")

# Add max and min rows for radar chart scaling
radar_data <- rbind(
  max = apply(radar_data, 2, max),
  min = apply(radar_data, 2, min),
  radar_data
)

# Plot radar chart
radarchart(radar_data,
           pfcol = alpha(c("red","blue","green","orange"),0.3),
           plwd = 2,
           plty = 1,
           cglcol = "grey", cglty = 1, cglwd = 0.8,
           axistype = 1,
           vlcex = 0.8,
           title = "Cluster Comparison Radar Chart")









































