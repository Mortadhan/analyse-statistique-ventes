# Sales Statistical Analysis
# Run this script in an interactive R session and select donnees_ventes.csv.

# Install the project dependencies.
install.packages("Hmisc")
install.packages("VIM")
install.packages("digest")
install.packages("zoo")
install.packages("e1071")

# Load the packages used by the analysis.
library(Hmisc)
library(VIM)
library(e1071)

# Task 1: Import the data and inspect its structure.
sales_db <- read.table(file = file.choose(), header = TRUE, sep = ";")
View(sales_db)
names(sales_db)
dim(sales_db)
str(sales_db)

# Task 2: Data preprocessing.
# 1. Inspect numeric variables for outliers using boxplots.
boxplot(sales_db$Quantity, main = "Quantity boxplot", ylab = "Units")
boxplot(sales_db$UnitPrice, main = "Unit price boxplot", ylab = "Unit price")
boxplot(sales_db$SalesAmount, main = "Sales amount boxplot", ylab = "Sales amount")

# Identify observations outside the 1.5 * IQR fences.
detect_outliers <- function(x) {
  Q1 <- quantile(x, 0.25, na.rm = TRUE)
  Q3 <- quantile(x, 0.75, na.rm = TRUE)
  IQR <- Q3 - Q1
  lower_bound <- Q1 - 1.5 * IQR
  upper_bound <- Q3 + 1.5 * IQR
  return(which(x < lower_bound | x > upper_bound))
}

quantity_outliers <- detect_outliers(sales_db$Quantity)
quantity_outliers
unit_price_outliers <- detect_outliers(sales_db$UnitPrice)
unit_price_outliers
sales_amount_outliers <- detect_outliers(sales_db$SalesAmount)
sales_amount_outliers
sales_db$SalesAmount[sales_amount_outliers]

# Replace flagged sales amounts with missing values, then impute the median.
sum(is.na(sales_db$SalesAmount))
sales_db$SalesAmount[sales_amount_outliers] <- NA
sum(is.na(sales_db$SalesAmount))
sales_db$SalesAmount <- impute(sales_db$SalesAmount, fun = median)
sum(is.na(sales_db$SalesAmount))
summary(sales_db$SalesAmount)

# 2. Inspect missing values, including categorical variables.
summary(sales_db)
sum(is.na(sales_db$Seller))
sum(is.na(sales_db$Region))
sum(is.na(sales_db$Product))

# 3. Count duplicate rows.
sum(duplicated(sales_db))

# 4. Derive revenue from the original unit prices and quantities.
# Imputing SalesAmount does not change this separately calculated variable.
names(sales_db)
sales_db$Revenue <- sales_db$UnitPrice * sales_db$Quantity
names(sales_db)

# Task 3: Univariate analysis.
str(sales_db)
summary(sales_db)

# Measures of location and dispersion for numeric variables.
univariate_stats <- function(x) {
  cat("Mean:", mean(x, na.rm = TRUE), "\n")
  cat("Median:", median(x, na.rm = TRUE), "\n")
  cat("Standard deviation:", sd(x, na.rm = TRUE), "\n")
  cat("Variance:", var(x, na.rm = TRUE), "\n")
  cat("Q1:", quantile(x, 0.25), "\n")
  cat("Q3:", quantile(x, 0.75), "\n")
  cat("Range:", max(x, na.rm = TRUE) - min(x, na.rm = TRUE), "\n\n")
}
cat("Quantity:\n")
univariate_stats(sales_db$Quantity)
cat("Unit price:\n")
univariate_stats(sales_db$UnitPrice)
cat("Revenue:\n")
univariate_stats(sales_db$Revenue)

# Distribution shape: skewness and excess kurtosis.
for (variable in c("Quantity", "UnitPrice", "Revenue")) {
  cat("\n", variable, "\n")
  cat("Skewness:", skewness(sales_db[[variable]]), "\n")
  cat("Kurtosis:", kurtosis(sales_db[[variable]]), "\n")
}
# Skewness near zero suggests symmetry; negative excess kurtosis suggests
# a flatter distribution than a normal distribution. Inspect the actual outputs.
# Quantity is discrete; unit price and revenue are continuous numeric variables.

barplot(table(sales_db$Quantity), main = "Quantity distribution",
        col = "lightblue", xlab = "Quantity", ylab = "Count")
hist(sales_db$UnitPrice, main = "Unit price distribution",
     col = "lightgreen", xlab = "Unit price", ylab = "Frequency")
hist(sales_db$Revenue, main = "Revenue distribution",
     col = "lightcoral", xlab = "Revenue", ylab = "Frequency")

# Categorical variables: counts and relative frequencies.
table(sales_db$Seller)
prop.table(table(sales_db$Seller))
table(sales_db$Region)
prop.table(table(sales_db$Region))
table(sales_db$Product)
prop.table(table(sales_db$Product))

barplot(table(sales_db$Seller), main = "Sales records by seller",
        col = "lightblue", xlab = "Seller", ylab = "Count")
pie(table(sales_db$Seller), main = "Seller share of sales records",
    col = rainbow(length(unique(sales_db$Seller))))
barplot(table(sales_db$Region), main = "Sales records by region",
        col = "lightgreen", xlab = "Region", ylab = "Count")
barplot(table(sales_db$Product), main = "Sales records by product",
        col = "lightcoral", xlab = "Product", ylab = "Count")

# Task 4: Bivariate analysis.
str(sales_db)
# Numeric vs. numeric: quantity and revenue.
plot(sales_db$Quantity, sales_db$Revenue,
     main = "Quantity vs. revenue", xlab = "Quantity", ylab = "Revenue")
shapiro.test(sales_db$Quantity)
cor.test(sales_db$Quantity, sales_db$Revenue, method = "spearman")
# Interpret the normality and correlation tests using their returned p-values.

# Categorical vs. numeric: revenue across regions.
sales_db$Region <- as.factor(sales_db$Region)
boxplot(Revenue ~ Region, data = sales_db,
        main = "Revenue by region", xlab = "Region", ylab = "Revenue",
        col = "lightblue", border = "darkblue")
# Wilcoxon requires two groups; use Kruskal-Wallis for more than two.
if (nlevels(sales_db$Region) == 2) {
  test_result <- wilcox.test(Revenue ~ Region, data = sales_db)
  print(test_result)
} else {
  test_result <- kruskal.test(Revenue ~ Region, data = sales_db)
  print(test_result)
}
# A non-significant result is not proof that regions are identical.

# Categorical vs. categorical: product and region.
table(sales_db$Product, sales_db$Region)
mosaicplot(table(sales_db$Product, sales_db$Region),
           main = "Product vs. region", xlab = "Product", ylab = "Region")
chisq.test(table(sales_db$Product, sales_db$Region))

# Task 5: Summaries to support conclusions and recommendations.
# Mean revenue per sales record by region.
tapply(sales_db$Revenue, sales_db$Region, mean)
# Total revenue by product; revenue does not measure profitability.
tapply(sales_db$Revenue, sales_db$Product, sum)
# Pearson correlation between quantity and calculated revenue.
cor(sales_db$Quantity, sales_db$Revenue)
# Use the actual outputs to identify leading regions and products.
# Revenue contains quantity by construction; association does not establish causality.
