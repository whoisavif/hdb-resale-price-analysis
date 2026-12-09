#0 Introduction
data = read.csv("Data/hdb-resale-July-2020.csv")
head(data)

#distribution of HDB Resale prices
hist(data$resale_price,
     breaks = 30,
     main = "Distribution of HDB Resale Prices",
     xlab = "Resale Price (SGD)",
     col = "lightgray",
     border = "white")

#1 EDA

#Organising the towns into the 5 areas of Singapore
data$region = NA
data$region[data$town %in% c(
  "BISHAN", "BUKIT MERAH", "BUKIT TIMAH",
  "CENTRAL AREA", "KALLANG/WHAMPOA",
  "QUEENSTOWN", "TOA PAYOH"
)] <- "Central"

data$region[data$town %in% c(
  "BEDOK", "PASIR RIS", "TAMPINES"
)] <- "East"

data$region[data$town %in% c(
  "WOODLANDS", "YISHUN", "SEMBAWANG"
)] <- "North"

data$region[data$town %in% c(
  "ANG MO KIO", "HOUGANG",
  "PUNGGOL", "SENGKANG", "SERANGOON"
)] <- "North-East"

data$region[data$town %in% c(
  "BUKIT BATOK", "BUKIT PANJANG",
  "CHOA CHU KANG", "CLEMENTI",
  "JURONG EAST", "JURONG WEST"
)] <- "West"
data$region <- as.factor(data$region)
table(data$region)

#Calculating the remaining lease into a float
library(stringr)
years <- as.numeric(str_extract(data$remaining_lease, "\\d+(?= years)"))
months <- as.numeric(str_extract(data$remaining_lease, "\\d+(?= months)"))
months[is.na(months)] <- 0

data$remaining_lease_years <- years + months/12

head(data[, c("remaining_lease", "remaining_lease_years")])


plot(data$remaining_lease_years, data$resale_price,
     main = "Resale Price vs Remaining Lease",
     xlab = "Remaining Lease (Years)",
     ylab = "Resale Price (SGD)",
     pch = 16,
     cex = 0.6)

abline(lm(resale_price ~ remaining_lease_years, data = data), lwd = 2)

boxplot(resale_price ~ region,
        data = data,
        main = "Resale Price by Region",
        xlab = "Region",
        ylab = "Resale Price (SGD)",
        col = "lightgray")

plot(data$floor_area_sqm, data$resale_price,
     main = "Resale Price vs Floor Area",
     xlab = "Floor Area (sqm)",
     ylab = "Resale Price (SGD)",
     pch = 16,
     cex = 0.6)

abline(lm(resale_price ~ floor_area_sqm, data = data), lwd = 2)

plot(data$remaining_lease_years, data$resale_price,
     main = "Resale Price vs Remaining Lease",
     xlab = "Remaining Lease (Years)",
     ylab = "Resale Price (SGD)",
     pch = 16,
     cex = 0.6)

abline(lm(resale_price ~ remaining_lease_years, data = data), lwd = 2)

cor(data[, c("floor_area_sqm", "remaining_lease_years")])

#2 Building Models

data$region <- as.factor(data$region)
data$flat_type <- as.factor(data$flat_type)
data$storey_range <- as.factor(data$storey_range)
data$flat_model <- as.factor(data$flat_model)

str(data[, c("region",
             "flat_type",
             "storey_range",
             "flat_model",
             "floor_area_sqm",
             "remaining_lease_years",
             "resale_price")])

M0 <- lm(resale_price ~ floor_area_sqm +
           remaining_lease_years +
           region +
           flat_type +
           storey_range +
           flat_model,
         data = data)

summary(M0)

par(mfrow = c(2,2))
plot(M0)

weights <- 1 / (fitted(M0)^2)
summary(weights)

WLS <- lm(formula(M0),
          data = model.frame(M0),
          weights = weights)

summary(WLS)

M1 <- lm(log(resale_price) ~ floor_area_sqm +
           remaining_lease_years +
           region +
           flat_type +
           storey_range +
           flat_model,
         data = data)

summary(M1)

par(mfrow = c(2,2))
plot(M1)

#3 Final model

M2 <- lm(log(resale_price) ~ floor_area_sqm * region +
           remaining_lease_years +
           flat_type +
           storey_range +
           flat_model,
         data = data)

summary(M2)

par(mfrow = c(2,2))
plot(M2)

anova(M2)
