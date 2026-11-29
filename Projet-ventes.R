# Reproducible Sales Statistical Analysis; no third-party R packages required.
# Run from this directory: Rscript Projet-ventes.R [input.csv] [output_dir]
# Original project materials credit Rami Chatti; see README for provenance.
args <- commandArgs(trailingOnly=TRUE)
input <- if(length(args)>0) args[1] else "donnees_ventes.csv"
out <- if(length(args)>1) args[2] else "results"
if(!file.exists(input)) stop("Input file not found: ",input)
dir.create(file.path(out,"figures"),recursive=TRUE,showWarnings=FALSE)
sales <- read.csv(input,sep=";",stringsAsFactors=FALSE)
required <- c("Seller","Region","Product","Quantity","UnitPrice","SalesAmount","SaleDate")
if(!identical(names(sales),required)) stop("Use the English CSV included in this repository.")
if(nrow(sales)<3 || anyNA(sales)) stop("At least three complete observations are required.")
for(column in c("Quantity","UnitPrice","SalesAmount")) {
 if(!is.numeric(sales[[column]]) || any(!is.finite(sales[[column]]))) stop("Invalid numeric values in ",column)
}
for(column in c("Seller","Region","Product")) if(any(sales[[column]]=="")) stop("Empty category in ",column)
sales$SaleDate <- as.Date(sales$SaleDate)
if(anyNA(sales$SaleDate)) stop("Invalid sale date.")
find_outliers <- function(x) {
 q <- quantile(x,c(.25,.75),type=7)
 which(x<q[1]-1.5*diff(q) | x>q[2]+1.5*diff(q))
}
flags <- lapply(sales[c("Quantity","UnitPrice","SalesAmount")],find_outliers)
quality <- data.frame(check=c("rows","original_columns","missing_values","duplicate_rows","quantity_outliers","unit_price_outliers","sales_amount_outliers"),value=c(nrow(sales),length(required),0,sum(duplicated(sales)),lengths(flags)))
write.csv(quality,file.path(out,"data_quality.csv"),row.names=FALSE)
flagged <- flags$SalesAmount
write.csv(data.frame(row=flagged,original_amount=sales$SalesAmount[flagged]),file.path(out,"outliers.csv"),row.names=FALSE)
# Preserve the original recorded amount and impute into a separate field.
sales$CleanedSalesAmount <- sales$SalesAmount
sales$CleanedSalesAmount[flagged] <- NA
sales$CleanedSalesAmount[is.na(sales$CleanedSalesAmount)] <- median(sales$CleanedSalesAmount,na.rm=TRUE)
# Revenue uses the original quantities and unit prices.
sales$Revenue <- sales$Quantity*sales$UnitPrice
write.csv(sales,file.path(out,"cleaned_sales.csv"),row.names=FALSE)
describe <- function(x) {
 s <- sd(x); centered <- x-mean(x)
 c(min=min(x),q1=unname(quantile(x,.25)),median=median(x),mean=mean(x),q3=unname(quantile(x,.75)),max=max(x),sd=s,variance=var(x),range=diff(range(x)),skewness_type3=mean(centered^3)/s^3,excess_kurtosis_type3=mean(centered^4)/s^4-3)
}
variables <- c("Quantity","UnitPrice","SalesAmount","CleanedSalesAmount","Revenue")
descriptive <- data.frame(variable=variables,t(vapply(sales[variables],describe,numeric(11))),row.names=NULL)
write.csv(descriptive,file.path(out,"descriptive_statistics.csv"),row.names=FALSE)
group_summary <- function(group) {
 groups <- split(sales,sales[[group]])
 result <- do.call(rbind,lapply(names(groups),function(name) {
  d <- groups[[name]]
  data.frame(group=name,transactions=nrow(d),units=sum(d$Quantity),mean_revenue=mean(d$Revenue),total_revenue=sum(d$Revenue))
 }))
 names(result)[1] <- group; result
}
region <- group_summary("Region"); product <- group_summary("Product"); seller <- group_summary("Seller")
write.csv(region,file.path(out,"revenue_by_region.csv"),row.names=FALSE)
write.csv(product,file.path(out,"revenue_by_product.csv"),row.names=FALSE)
write.csv(seller,file.path(out,"revenue_by_seller.csv"),row.names=FALSE)
contingency <- table(sales$Product,sales$Region)
write.csv(as.data.frame.matrix(contingency),file.path(out,"product_region_counts.csv"))
pearson <- cor.test(sales$Quantity,sales$Revenue,method="pearson")
spearman <- cor.test(sales$Quantity,sales$Revenue,method="spearman",exact=FALSE)
normality <- shapiro.test(sales$Quantity)
regional <- kruskal.test(Revenue~Region,data=sales)
association <- chisq.test(contingency)
# Correlation rows contain r/rho, not their t/S test statistics.
tests <- data.frame(test=c("Shapiro-Wilk: Quantity","Pearson: Quantity vs Revenue","Spearman: Quantity vs Revenue","Kruskal-Wallis: Revenue by Region","Chi-squared: Product vs Region"),statistic=c(normality$statistic,pearson$estimate,spearman$estimate,regional$statistic,association$statistic),df=c(NA,pearson$parameter,NA,regional$parameter,association$parameter),p_value=c(normality$p.value,pearson$p.value,spearman$p.value,regional$p.value,association$p.value),row.names=NULL)
write.csv(tests,file.path(out,"statistical_tests.csv"),row.names=FALSE)
open_chart <- function(name) {
 png(file.path(out,"figures",name),width=1400,height=900,res=160)
 par(mar=c(5,5,4,2),family="sans",col.axis="#334155",col.lab="#334155")
}
open_chart("revenue_by_region.png")
barplot(setNames(region$mean_revenue,region$Region),col="#2563EB",border=NA,main="Mean revenue per transaction by region",xlab="Region",ylab="Mean revenue (currency unspecified)")
dev.off()
open_chart("revenue_by_product.png")
barplot(setNames(product$total_revenue,gsub("_"," ",product$Product)),col="#0F766E",border=NA,main="Total revenue by product",xlab="Product",ylab="Total revenue (currency unspecified)")
dev.off()
open_chart("quantity_vs_revenue.png")
plot(sales$Quantity,sales$Revenue,pch=16,col=adjustcolor("#7C3AED",alpha.f=.3),main="Quantity and calculated revenue",xlab="Quantity (units)",ylab="Revenue (currency unspecified)")
dev.off()
summary_lines <- c("SALES STATISTICAL ANALYSIS - VERIFIED RUN",R.version.string,paste("Dataset MD5:",unname(tools::md5sum(input))),sprintf("Records: %d | Dates: %s to %s",nrow(sales),min(sales$SaleDate),max(sales$SaleDate)),sprintf("Total revenue: %.2f (currency unspecified)",sum(sales$Revenue)),sprintf("Highest mean transaction revenue: %s (%.2f)",region$Region[which.max(region$mean_revenue)],max(region$mean_revenue)),sprintf("Highest product revenue: %s (%.2f)",product$Product[which.max(product$total_revenue)],max(product$total_revenue)),sprintf("Highest product unit volume: %s (%.0f)",product$Product[which.max(product$units)],max(product$units)),sprintf("Pearson r: %.8f; Spearman rho: %.8f",pearson$estimate,spearman$estimate),sprintf("Kruskal-Wallis p: %.8f; product-region chi-squared p: %.8f",regional$p.value,association$p.value),"Revenue is not profit. Correlation does not establish causality.","Non-significant tests do not prove equality or independence.","SalesAmount outliers are imputed only in CleanedSalesAmount; Revenue uses original quantity and price.")
writeLines(summary_lines,file.path(out,"summary.txt"));cat(paste(summary_lines,collapse="\n"),"\n")
