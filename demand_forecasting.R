# Load the required libraries 
library(fredr)
library(dplyr)
library(lubridate)
library(forecast)
library(ggplot2)

# Load the CSV file into R
my_data <- read.csv("/Users/arsenpankiv/Desktop/BUSM228_data.csv")
# View the first few rows to verify it loaded correctly
head(my_data)

# cleaning procсess

# Remove all rows with NA values in ANY column
clean_data <- my_data[complete.cases(my_data), ]

# Identifies exact duplicate rows
duplicates <- duplicated(clean_data)

# Count how many duplicates exist
num_duplicates <- sum(duplicates)
print(paste("Number of duplicate rows:", num_duplicates))


# To remove duplicates (if any):
df <- clean_data[!duplicated(clean_data), ]

# Verify removal
print(paste("Rows removed:", nrow(clean_data) - nrow(df)))


# Summary statistics 
summary_stats <- df %>%
  summarise(
    gas_consum_mean = mean(gas_consum),
    gas_consum_median = median(gas_consum),
    gas_consum_sd = sd(gas_consum),
    gas_consum2_mean = mean(gas_consum2),
    gas_consum2_median = median(gas_consum2),
    gas_consum2_sd = sd(gas_consum2),
    gas_price_mean = mean(gas_price),
    gas_price_median = median(gas_price),
    gas_price_sd = sd(gas_price),
    income_mean = mean(income),
    income_median = median(income),
    income_sd = sd(income),
    pop_mean = mean(pop),
    pop_median = median(pop),
    pop_sd = sd(pop)
  )

print(summary_stats)

library(ggplot2)
library(tidyr)
library(dplyr)


# Data for gas_price and gas_consum2
df_long2 <- df %>%
  select(gas_price, gas_consum2) %>%
  pivot_longer(cols = everything(), names_to = "variable", values_to = "value")

ggplot(df_long2, aes(x = variable, y = value, fill = variable)) +
  geom_boxplot() +
  labs(title = "Boxplots of Gas Price and Total Vehicle Sales", x = "Variable", y = "Value") +
  theme_minimal() +
  theme(legend.position = "none")


# --- Step 1: Convert main series and controls to time series ---

library(xts)
library(tseries)
start_year  <- year(min(df$date))
start_month <- month(min(df$date))

ts_gas_consum     <- ts(df$gas_consum,          start = c(start_year, start_month), frequency = 12)
ts_gas_price       <- ts(df$gas_price,           start = c(start_year, start_month), frequency = 12)
ts_gas_consum2    <- ts(df$gas_consum2,        start = c(start_year, start_month), frequency = 12)
ts_income          <- ts(df$income,              start = c(start_year, start_month), frequency = 12)
ts_pop          <- ts(df$pop,                    start = c(start_year, start_month), frequency = 12)


## we converted to xts for plotting 
ts_gas_consum       <-as.xts(ts_gas_consum)
ts_gas_price         <-as.xts(ts_gas_price)
ts_gas_consum2      <-as.xts(ts_gas_consum2)
ts_income            <-as.xts(ts_income)
ts_pop               <-as.xts(ts_pop)


df_ts <- cbind(ts_gas_consum,ts_gas_price,ts_gas_consum2 ,ts_income,ts_pop)

rm(ts_gas_consum,ts_gas_price,ts_gas_consum2 ,ts_income,ts_pop)

# Assign names (if not already set)
colnames(df_ts) <- c("gas_consum", "gas_price", "gas_consum2", "income", "pop")

# --- Step 2: Plots   ---

# Set up multi-panel layout
par(mfrow = c(5, 1), mar = c(2, 4, 2, 2))  # Adjust layout margins as needed

# Plot each time series
plot.xts(df_ts$gas_consum)
plot.xts(df_ts$gas_price)
plot.xts(df_ts$gas_consum2)
plot.xts(df_ts$income)
plot.xts(df_ts$pop)

par(mfrow = c(1,1)) # stops the multi-plot layout and continue plotting normally in RStudio's plot window


# --- Step 3: Seasonal decomposition (STL) ---
stl_gas_consum <- stl(df_ts$gas_consum, s.window = "periodic")
stl_gas_price  <- stl(df_ts$gas_price, s.window = "periodic")
stl_pop        <- stl(df_ts$pop,        s.window = "periodic")

# 2. Extract seasonally adjusted values
df$gas_consum_sa <- seasadj(stl_gas_consum)
df$gas_price_sa  <- seasadj(stl_gas_price)
df$pop_sa        <- seasadj(stl_pop)


# 3. Log transform
df$l_gas_consum      <- log(as.numeric(df$gas_consum))
df$l_gas_consum_sa <- log(as.numeric(df$gas_consum_sa))
df$l_gas_consum2   <- log(as.numeric(df_ts$gas_consum2))  # Assuming gas_consum2 is already in df_ts

df$l_gas_price_sa  <- log(as.numeric(df$gas_price_sa))
df$l_income        <- log(as.numeric(df_ts$income))     # Assuming income is in df_ts
df$l_pop_sa        <- log(as.numeric(df$pop_sa))


par(mfrow = c(5, 1), mar = c(2, 4, 2, 2))  # Adjust layout margins as needed



# Plot each of your log-transformed series using corrected variable names

plot(df$l_gas_consum_sa, type = 'l', lty = "solid", main = "Log(Seasonally Adjusted Gas Consumption)", ylab = "log(gas_consum_sa)")
plot(df$l_gas_consum2, type = 'l', lty = "solid", main = "Log(Gas Consumption 2)", ylab = "log(gas_consum2)")
plot(df$l_gas_price_sa, type = 'l', lty = "solid", main = "Log(Seasonally Adjusted Gas Price)", ylab = "log(gas_price_sa)")
plot(df$l_income, type = 'l', lty = "solid", main = "Log(Income)", ylab = "log(income)")
plot(df$l_pop_sa, type = 'l', lty = "solid", main = "Log(Seasonally Adjusted Population)", ylab = "log(pop_sa)")

par(mfrow = c(1,1)) # stops the multi-plot layout and continue plotting normally in RStudio's plot window


# Step 3.2: Take first differences of logs (log differences)

library(dplyr)


df$d_l_gas_consum_sa     <- df$l_gas_consum_sa     - dplyr::lag(df$l_gas_consum_sa, 1)
df$d_l_gas_consum2       <- df$l_gas_consum2       - dplyr::lag(df$l_gas_consum2, 1)
df$d_l_gas_price_sa      <- df$l_gas_price_sa      - dplyr::lag(df$l_gas_price_sa, 1)
df$d_l_income            <- df$l_income            - dplyr::lag(df$l_income, 1)
df$d_l_pop_sa            <- df$l_pop_sa            - dplyr::lag(df$l_pop_sa, 1)

par(mfrow = c(5, 1), mar = c(2, 4, 2, 2))  # Adjust layout margins as needed

# Plot each time series


plot(na.omit(df$d_l_gas_consum_sa), type = 'l', lty = "solid",main = "First-Differenced Log(Seasonally Adjusted Gas Consumption)",ylab = "Δlog(gas_consum_sa)")
plot(na.omit(df$d_l_gas_consum2), type = 'l', lty = "solid",main = "First-Differenced Log(Gas Consumption 2)",ylab = "Δlog(gas_consum2)")
plot(na.omit(df$d_l_gas_price_sa), type = 'l', lty = "solid",main = "First-Differenced Log(Seasonally Adjusted Gas Price)",ylab = "Δlog(gas_price_sa)")
plot(na.omit(df$d_l_income), type = 'l', lty = "solid", main = "First-Differenced Log(Income)", ylab = "Δlog(income)")
plot(na.omit(df$d_l_pop_sa), type = 'l', lty = "solid",main = "First-Differenced Log(Seasonally Adjusted Population)", ylab = "Δlog(pop_sa)")


par(mfrow = c(1,1)) # stops the multi-plot layout and continue plotting normally in RStudio's plot window


# --- Step 3.3: Differencing to achieve stationarity --- !!!! Original data not log transformed data
df$d_gas_consum_sa     <- as.numeric(df$gas_consum_sa)     - dplyr::lag(as.numeric(df$gas_consum_sa), 1)
df$d_gas_consum2       <- as.numeric(df$gas_consum2)       - dplyr::lag(as.numeric(df$gas_consum2), 1)
df$d_gas_price_sa      <- as.numeric(df$gas_price_sa)      - dplyr::lag(as.numeric(df$gas_price_sa), 1)
df$d_income            <- as.numeric(df$income)            - dplyr::lag(as.numeric(df$income), 1)
df$d_pop_sa            <- as.numeric(df$pop_sa)            - dplyr::lag(as.numeric(df$pop_sa), 1)


# Plot each time series
par(mfrow = c(5, 1), mar = c(2, 4, 2, 2))  # Adjust layout margins as needed


plot(na.omit(df$d_gas_consum_sa), type = 'l', lty = "solid", main = "First Differences of SA Gas Consumption", ylab = "Δ Gas Consumption (SA)")
plot(na.omit(df$d_gas_consum2), type = 'l', lty = "solid",main = "First Differences of Gas Consumption 2", ylab = "Δ Gas Consumption 2")
plot(na.omit(df$d_gas_price_sa), type = 'l', lty = "solid", main = "First Differences of SA Gas Price", ylab = "Δ Gas Price (SA)")
plot(na.omit(df$d_income), type = 'l', lty = "solid",main = "First Differences of Income", ylab = "Δ Income")
plot(na.omit(df$d_pop_sa), type = 'l', lty = "solid", main = "First Differences of SA Population", ylab = "Δ Population (SA)")

par(mfrow=c(1,1))

# Prepare the final data frame (drop first date due to differencing)
df <- df[-1, ]

# Step 4 - Stationarity Test



# Log-differenced series
library(urca)

ADF_d_l_gas_consum_sa <- summary(ur.df(df$d_l_gas_consum_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_l_gas_consum_sa

ADF_d_l_gas_consum2 <- summary(ur.df(df$d_l_gas_consum2, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_l_gas_consum2

ADF_d_l_gas_price_sa <- summary(ur.df(df$d_l_gas_price_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_l_gas_price_sa

ADF_d_l_income <- summary(ur.df(df$d_l_income, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_l_income

ADF_d_l_pop_sa <- summary(ur.df(df$d_l_pop_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_l_pop_sa


# Non-log differenced series

ADF_d_gas_consum_sa     <- summary(ur.df(df$d_gas_consum_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_gas_consum_sa

ADF_d_gas_consum2       <- summary(ur.df(df$d_gas_consum2, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_gas_consum2

ADF_d_gas_price_sa      <- summary(ur.df(df$d_gas_price_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_gas_price_sa

ADF_d_income            <- summary(ur.df(df$d_income, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_income

ADF_d_pop_sa            <- summary(ur.df(df$d_pop_sa, type = "trend", lags = 8, selectlags = "AIC"))
ADF_d_pop_sa



# For non-log differenced series (d_pop)

df$d2_pop_sa <- df$d_pop_sa - dplyr::lag(df$d_pop_sa, 1)

# For log-differenced series (d_l_pop) 
df$d2_l_pop_sa <- df$d_l_pop_sa - dplyr::lag(df$d_l_pop_sa, 1)

par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))  # 2 rows, 1 column


### ADF test::::::

# For non-log second differences (pop)
ADF_d2_pop_sa <- summary(ur.df(na.omit(df$d2_pop_sa),type = "drift", lags = 8,selectlags = "AIC"))
ADF_d2_pop_sa
# For log-second differences (log(pop)) 
ADF_d2_l_pop_sa <- summary(ur.df(na.omit(df$d2_l_pop_sa),type = "drift",lags = 8,selectlags = "AIC"))
ADF_d2_l_pop_sa


# Plot second differences
plot(na.omit(df$d2_pop_sa),  type = 'l', lty = "solid", main = "Second Differences of Population", ylab = "pop", xlab = "")
plot(na.omit(df$d2_l_pop_sa), type = 'l', lty = "solid", main = "Second Differences of Log Population", ylab = "log(pop)", xlab = "Time")

par(mfrow = c(1, 1))


# Step 5i - FORECASTING 


##### let's choose to forecast the gas_consum variable!!!!

# Convert to ts

# Remove rows with NAs introduced by second differencing
df_forecast <- df[complete.cases(df), ]
df_forecast
# Create time series object from the cleaned and differenced dataframe

# Exclude the date column and convert to a time series object
ts_df <- ts(df_forecast[, !(names(df_forecast) == "date")],
            start = c(year(min(df_forecast$date)), month(min(df_forecast$date))),
            frequency = 12)

# Determine number of observations
n <- length(ts_df[,1])
split_point <- floor(0.8 * n)

# Get the actual start year/month 
start_year <- year(min(df_forecast$date))
start_month <- month(min(df_forecast$date))

# Split 
train <- window(ts_df,
                end = c(start_year + (split_point - 1) %/% 12,
                        (split_point - 1) %% 12 + start_month))
test <- window(ts_df,
               start = c(start_year + split_point %/% 12,
                         (split_point %% 12) + start_month))

# Forecast horizon
h <- length(test[,1]) # it equals the number of observations in the test set

##### WE WILL FORECAST THE GAS_CONSUM

####  gas_consum - has trend and  seasonality
# after 1st difference we eliminated the trend and made it stationary

# Models

model_ses      <- ses(train[,"d_l_gas_consum_sa"], h = h)
model_holt     <- holt(train[,"l_gas_consum_sa"], h = h)


model_hw_add   <- hw(train[,"l_gas_consum"], seasonal = "additive", h = h)
model_hw_mul   <- hw(train[,"l_gas_consum"], seasonal = "multiplicative", h = h)
#Holt-Winters may not be needed here unless plots suggest seasonality



# Accuracy
acc_ses <- accuracy(model_ses, test[,"d_l_gas_consum_sa"])
acc_holt <- accuracy(model_holt, test[,"l_gas_consum_sa"])
acc_hw_add <- accuracy(model_hw_add, test[,"l_gas_consum"])
acc_hw_mul <- accuracy(model_hw_mul, test[,"l_gas_consum"])


results <- rbind(
  SES      = acc_ses[2, c("ME", "MAE", "RMSE", "MAPE")],
  Holt     = acc_holt[2, c("ME", "MAE", "RMSE", "MAPE")],
  HW_Add   = acc_hw_add[2, c("ME", "MAE", "RMSE", "MAPE")],
  HW_Mul   = acc_hw_mul[2, c("ME", "MAE", "RMSE", "MAPE")]
)

print(round(results, 3))


library(ggplot2)
# Plot
autoplot(window(ts_df[,"d_l_gas_consum_sa"], end = time(test)[1] - 1/12)) +
  autolayer(model_ses$mean, series = "SES", PI = FALSE) +
  #autolayer(model_holt$mean, series = "Holt", PI = FALSE) +
  #autolayer(model_hw_add$mean, series = "HW Additive", PI = FALSE) +
  #autolayer(model_hw_mul$mean, series = "HW Multiplicative", PI = FALSE) +
  autolayer(test[,"d_l_gas_consum_sa"], series = "Actual", linetype = "dashed") +
  ggtitle("Forecast Comparison: Consumption") +
  ylab("Log Consumption") +
  xlab("Year") +
  guides(colour = guide_legend(title = "Model")) +
  theme_minimal()

######  ARIMA model!!!!!!



ADF_l_gas_consum_sa         <- summary(ur.df(df$l_gas_consum_sa, type="trend", lags=8, selectlags=c("AIC")))
ADF_l_gas_consum_sa
 #### NON-STATIONARY
 # we will use df$d_l_gas_consum_sa 

par(mfrow = c(1,1))

library(forecast)
Acf(train[,"d_l_gas_consum_sa"], lag.max = 12, type = c("correlation"), plot = TRUE, na.action = na.contiguous, demean = TRUE)
Pacf(train[,"d_l_gas_consum_sa"], lag.max = 12, plot = TRUE, na.action = na.contiguous, demean = TRUE)
#### ACF = 3
### PACF = 3
# AR(p) = past series values (PACF)
# MA(q) = past values of the error term (ACF)


###ARIMA (p,q). p = 3, q = 3

#auto arima command
Auto_ARIMA_model <- auto.arima(train[,"d_l_gas_consum_sa"], max.p = 10, max.q = 10, d = 0, seasonal = FALSE)
summary(Auto_ARIMA_model)
### it produced ARIMA(2,0,2)

# Estimate candidate ARMA models  (up to order 3,3)

arma00 <- arima(train[,"d_l_gas_consum_sa"], order = c(0, 0, 0))

arma01 <- arima(train[,"d_l_gas_consum_sa"], order = c(0, 0, 1))
arma02 <- arima(train[,"d_l_gas_consum_sa"], order = c(0, 0, 2))
arma03 <- arima(train[,"d_l_gas_consum_sa"], order = c(0, 0, 3))

arma10 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 0))
arma11 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 1))
arma12 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 2))
arma13 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 3))

arma20 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 0))
arma21 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 1))
arma22 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 2))
arma23 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 3))

arma30 <- arima(train[,"d_l_gas_consum_sa"], order = c(3, 0, 0))
arma31 <- arima(train[,"d_l_gas_consum_sa"], order = c(3, 0, 1))
arma32 <- arima(train[,"d_l_gas_consum_sa"], order = c(3, 0, 2))
arma33 <- arima(train[,"d_l_gas_consum_sa"], order = c(3, 0, 3))


# For each candidate model save the AIC and BIC values  
# Collect AIC values
AIC_arma01 <- AIC(arma01)
AIC_arma02 <- AIC(arma02)
AIC_arma03 <- AIC(arma03)
AIC_arma10 <- AIC(arma10)
AIC_arma11 <- AIC(arma11)
AIC_arma12 <- AIC(arma12)
AIC_arma13 <- AIC(arma13)
AIC_arma20 <- AIC(arma20)
AIC_arma21 <- AIC(arma21)
AIC_arma22 <- AIC(arma22)
AIC_arma23 <- AIC(arma23)
AIC_arma30 <- AIC(arma30)
AIC_arma31 <- AIC(arma31)
AIC_arma32 <- AIC(arma32)
AIC_arma33 <- AIC(arma33)

AIC_values <- c(AIC_arma01, AIC_arma02, AIC_arma03,
                AIC_arma10, AIC_arma11, AIC_arma12, AIC_arma13,
                AIC_arma20, AIC_arma21, AIC_arma22, AIC_arma23,
                AIC_arma30, AIC_arma31, AIC_arma32, AIC_arma33)

# Collect BIC values
BIC_arma01 <- BIC(arma01)
BIC_arma02 <- BIC(arma02)
BIC_arma03 <- BIC(arma03)
BIC_arma10 <- BIC(arma10)
BIC_arma11 <- BIC(arma11)
BIC_arma12 <- BIC(arma12)
BIC_arma13 <- BIC(arma13)
BIC_arma20 <- BIC(arma20)
BIC_arma21 <- BIC(arma21)
BIC_arma22 <- BIC(arma22)
BIC_arma23 <- BIC(arma23)
BIC_arma30 <- BIC(arma30)
BIC_arma31 <- BIC(arma31)
BIC_arma32 <- BIC(arma32)
BIC_arma33 <- BIC(arma33)

BIC_values <- c(BIC_arma01, BIC_arma02, BIC_arma03,
                BIC_arma10, BIC_arma11, BIC_arma12, BIC_arma13,
                BIC_arma20, BIC_arma21, BIC_arma22, BIC_arma23,
                BIC_arma30, BIC_arma31, BIC_arma32, BIC_arma33)

# Define model names (up to ARMA(3,3))
model_names <- c("ARMA(0,1)", "ARMA(0,2)", "ARMA(0,3)", 
                 "ARMA(1,0)", "ARMA(1,1)", "ARMA(1,2)", "ARMA(1,3)",
                 "ARMA(2,0)", "ARMA(2,1)", "ARMA(2,2)", "ARMA(2,3)",
                 "ARMA(3,0)", "ARMA(3,1)", "ARMA(3,2)", "ARMA(3,3)")

# Assign names to AIC and BIC vectors
names(AIC_values) <- model_names
names(BIC_values) <- model_names

# Find model with lowest AIC
best_aic_model <- names(AIC_values)[which.min(AIC_values)]
best_aic_value <- min(AIC_values)

# Find model with lowest BIC
best_bic_model <- names(BIC_values)[which.min(BIC_values)]
best_bic_value <- min(BIC_values)

# Print results
cat("Model with lowest AIC:", best_aic_model, "(AIC =", round(best_aic_value, 2), ")\n")
cat("Model with lowest BIC:", best_bic_model, "(BIC =", round(best_bic_value, 2), ")\n")
# AIC - ARMA(2,2)
# BIC - ARMA(1,1)


library(lmtest)
library(forecast)

## Diagnostic Tests
  # ARMA(2,2)
 # ARMA(1,1)

library(lmtest)
## Checking for Autocorrelation ARMA(2,2) - AIC best
arma22 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 2))
residuals22 <- resid(arma22)
bgtest(lm(as.vector(residuals22) ~ lag(as.vector(residuals22), 4)))
#### There is no significant autocorrelation




## Checking for Autocorrelation ARMA(1,1) - BIC best
arma11 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 1))
residuals11 <- resid(arma11)
bgtest(lm(as.vector(residuals11) ~ lag(as.vector(residuals11), 4)))

## Checking for Heteroscedasticity 
library(FinTS)

ArchTest(residuals22, lag = 12, demean = FALSE)  # For ARMA(2,2)
ArchTest(residuals11, lag = 12, demean = FALSE)  # For ARMA(1,1)

## Checking for Normality, Jarque-Bera Test
library(tseries)

jarque.bera.test(residuals22)  # For ARMA(2,2)
jarque.bera.test(residuals11)  # For ARMA(1,1)

# Fit ARMA models on training data
arma22 <- arima(train[,"d_l_gas_consum_sa"], order = c(2, 0, 2))  # ARMA(2,2)
arma11 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 1))  # ARMA(1,1)

# Extract residuals
residuals22 <- resid(arma22)
residuals11 <- resid(arma11)

# Create a function to run all tests and extract p-values
get_pvalues <- function(residuals) {
  ac_p <- bgtest(lm(as.vector(residuals) ~ lag(as.vector(residuals), 4)))$p.value
  arch_p <- ArchTest(residuals, lag = 12, demean = FALSE)$p.value
  jb_p <- jarque.bera.test(residuals)$p.value
  return(c(Autocorrelation = ac_p,
           Heteroscedasticity = arch_p,
           Normality = jb_p))
}


# Build a data frame with p-values for each selected model
pvalue_table <- rbind(
  ARMA_22 = get_pvalues(residuals22),
  ARMA_11 = get_pvalues(residuals11)
)

# Convert to data frame for nicer printing
pvalue_table <- as.data.frame(pvalue_table)
print(round(pvalue_table, 4))



## Forecasting using selected ARMA models:  ARMA(1,1)
library(forecast)
h <- length(test[,"d_l_gas_consum_sa"])

# ARMA(1,1)
arma11 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 1))
forecast_arma11 <- forecast(arma11, level = c(95), h = h)
acc11 <- accuracy(forecast_arma11, test[,"d_l_gas_consum_sa"])
plot(forecast_arma11, main = "Forecast: ARMA(1,1)")


# ARMA(2,2)
arma22 <- arima(train[,"d_l_gas_consum_sa"], order = c(1, 0, 1))
forecast_arma22 <- forecast(arma22, level = c(95), h = h)
acc22 <- accuracy(forecast_arma22, test[,"d_l_gas_consum_sa"])
plot(forecast_arma11, main = "Forecast: ARMA(2,2)")


results <- rbind(
  SES      = acc_ses[2, c("ME", "MAE", "RMSE", "MAPE")],
  Holt     = acc_holt[2, c("ME", "MAE", "RMSE", "MAPE")],
  HW_Add   = acc_hw_add[2, c("ME", "MAE", "RMSE", "MAPE")],
  HW_Mul   = acc_hw_mul[2, c("ME", "MAE", "RMSE", "MAPE")],
  ARMA_11  = acc11[2, c("ME", "MAE", "RMSE", "MAPE")], 
  ARMA_22  = acc22[2, c("ME", "MAE", "RMSE", "MAPE")] 
)

# Print rounded results for comparison
print(round(results, 3))


accuracy_table <- data.frame(Model = rownames(results), results, row.names = NULL)

# Round only the numeric columns (ME, MAE, RMSE, MAPE)
accuracy_table_rounded <- data.frame(
  Model = accuracy_table$Model,
  round(accuracy_table[, -1], 4)
)

# Print the final table
print(accuracy_table_rounded)


rounded_values <- round(accuracy_table[, -1], 4)

# Recombine with Model column, making sure Model stays as character, not factor
accuracy_table_rounded <- data.frame(
  Model = accuracy_table$Model,
  rounded_values,
  stringsAsFactors = FALSE
)


print(accuracy_table_rounded)


### ARMA11

library(forecast)
# Generate forecast for h steps ahead (adjust h as needed)
arma11_forecast <- forecast(arma11, h = length(test[,"d_l_gas_consum_sa"]))

# Plot actual vs forecast
autoplot(window(ts_df[,"d_l_gas_consum_sa"], end = time(test)[1] - 1/12)) +
  autolayer(arma11_forecast$mean, series = "ARIMA") +
  autolayer(test[,"d_l_gas_consum_sa"], series = "Actual", linetype = "dashed") +
  ggtitle("Forecast Comparison: Consumption") +
  ylab("Log Consumption") +
  xlab("Year") +
  guides(colour = guide_legend(title = "Model")) +
  theme_minimal()

#### ARMA22
 
# Generate forecast for h steps ahead (adjust h as needed)
arma22_forecast <- forecast(arma22, h = length(test[,"d_l_gas_consum_sa"]))

# Plot actual vs forecast
autoplot(window(ts_df[,"d_l_gas_consum_sa"], end = time(test)[1] - 1/12)) +
  autolayer(arma22_forecast$mean, series = "ARIMA") +
  autolayer(test[,"d_l_gas_consum_sa"], series = "Actual", linetype = "dashed") +
  ggtitle("Forecast Comparison: Consumption1111") +
  ylab("Log Consumption") +
  xlab("Year") +
  guides(colour = guide_legend(title = "Model")) +
  theme_minimal()


# Step 6: Identify the "champion" price response function



library(Ecdat)
library(caret)
library(Metrics)
library(dplyr)
library(xts)
library(tibble)

# Ensure your date column is Date class
df$date <- as.Date(df$date)

# Create xts object for data without date column
xts_df <- xts(df[, !(names(df) == "date")], order.by = df$date)

n <- nrow(xts_df)
split_point <- floor(0.8 * n)

train_xts <- xts_df[1:split_point, ]
test_xts  <- xts_df[(split_point + 1):n, ]


# Fit models on training set
model_linear <- lm(gas_consum_sa ~ gas_price_sa + gas_consum2 + income + pop_sa, data = train_xts)
summary(model_linear)
model_exp <-  lm(l_gas_consum_sa ~ gas_price_sa + gas_consum2 + income + pop_sa, data = train_xts)
summary(model_exp)
model_loglog1 <-  lm(l_gas_consum_sa ~ l_gas_price_sa + l_gas_consum2 + l_income + l_pop_sa, data = train_xts)
summary(model_loglog1)
model_loglog2 <-  lm(d_l_gas_consum_sa ~ d_l_gas_price_sa + d_l_gas_consum2 + d_l_income + d_l_pop_sa, data = train_xts)
summary(model_loglog2)
model_loglog3 <-  lm(d_l_gas_consum_sa ~ d_l_gas_price_sa + d_l_gas_consum2 + d_l_income + d2_l_pop_sa, data = train_xts)
summary(model_loglog3)
# Create lagged price variables in train and test sets
train_xts$lag1_d_l_gas_price_sa <- stats::lag(train_xts$d_l_gas_price_sa, k = 1)
train_xts$lag2_d_l_gas_price_sa <- stats::lag(train_xts$d_l_gas_price_sa, k = 2)
train_xts$lag3_d_l_gas_price_sa <- stats::lag(train_xts$d_l_gas_price_sa, k = 3)

test_xts$lag1_d_l_gas_price_sa <- stats::lag(test_xts$d_l_gas_price_sa, k = 1)
test_xts$lag2_d_l_gas_price_sa <- stats::lag(test_xts$d_l_gas_price_sa, k = 2)
test_xts$lag3_d_l_gas_price_sa <- stats::lag(test_xts$d_l_gas_price_sa, k = 3)

train_xts_lagged <- na.omit(train_xts)
test_xts_lagged  <- na.omit(test_xts)



library(GGally)
library(car)    
library(ggplot2)

# Select relevant variables from your training data
df_check <- as.data.frame(train_xts_lagged) %>%
  select(d_l_gas_price_sa, lag1_d_l_gas_price_sa, l_gas_consum2, l_income, l_pop_sa)

# Scatterplot matrix of raw variables
ggpairs(df_check,
        title = "Scatter Matrix of Raw Variables (Training Set)",
        upper = list(continuous = wrap("cor", size = 4)),
        lower = list(continuous = wrap("points", alpha = 0.3)),
        diag = list(continuous = "densityDiag"))



library(ggplot2)

# Convert training data to a data frame
df_train <- as.data.frame(train_xts_lagged)

# Plot each predictor vs response (d_l_gas_consum_sa)
predictors <- c("d_l_gas_price_sa", "lag1_d_l_gas_price_sa", "l_gas_consum2", "l_income", "l_pop_sa")

for (pred in predictors) {
  p <- ggplot(df_train, aes_string(x = pred, y = "d_l_gas_consum_sa")) +
    geom_point(alpha = 0.5) +
    geom_smooth(method = "lm", se = FALSE, color = "blue") +
    ggtitle(paste("Linearity check:", pred, "vs d_l_gas_consum_sa")) +
    theme_minimal()
  print(p)
}



# Lag 1 model
model_loglog_lag1 <- lm(d_l_gas_consum_sa ~ d_l_gas_price_sa + 
                          lag1_d_l_gas_price_sa + 
                          l_gas_consum2 + l_income,
                        data = train_xts_lagged)

summary(model_loglog_lag1)
# Lag 2 model
model_loglog_lag2 <- lm(d_l_gas_consum_sa ~ d_l_gas_price_sa + 
                          lag1_d_l_gas_price_sa + 
                          lag2_d_l_gas_price_sa + 
                          l_gas_consum2 + l_income + l_pop_sa,
                        data = train_xts_lagged)
summary(model_loglog_lag2)
# Lag 3 model
model_loglog_lag3 <- lm(d_l_gas_consum_sa ~ d_l_gas_price_sa + 
                          lag1_d_l_gas_price_sa + 
                          lag2_d_l_gas_price_sa + 
                          lag3_d_l_gas_price_sa + 
                          l_gas_consum2 + l_income + l_pop_sa,
                        data = train_xts_lagged)

summary(model_loglog_lag3)
# 4) Constant (no price)
model_const <- lm(d_l_gas_consum_sa ~ d_l_gas_consum2 + d_l_income + d_l_pop_sa, data = train_xts)
summary(model_const)


# Helper function for metrics
calc_metrics <- function(actual, predicted) {
  tibble(
    ME   = mean(predicted - actual),
    RMSE = rmse(actual, predicted),
    MAE  = mae(actual, predicted),
    MAPE = mape(actual, predicted) * 100
  )
}

# Prepare test data frames by removing NAs for prediction

# Non-lagged test set for models 1-5 and constant
test_df <- na.omit(as.data.frame(test_xts))

# Lagged test set for models with lagged variables
test_lagged_df <- as.data.frame(test_xts_lagged)

# Predict and calculate metrics for non-lagged models
pred_linear_linear <- predict(model_linear, newdata = test_df)
metrics_linear_linear <- calc_metrics(test_df$gas_consum_sa, pred_linear_linear)

pred_model_exp <- predict(model_exp, newdata = test_df)
metrics_model_exp <- calc_metrics(test_df$l_gas_consum_sa, pred_model_exp)

pred_log_log1 <- predict(model_loglog1, newdata = test_df)
metrics_log_log1 <- calc_metrics(test_df$l_gas_consum_sa, pred_log_log1)

pred_log_log2 <- predict(model_loglog2, newdata = test_df)
metrics_log_log2 <- calc_metrics(test_df$d_l_gas_consum_sa, pred_log_log2)

pred_log_log3 <- predict(model_loglog3, newdata = test_df)
metrics_log_log3 <- calc_metrics(test_df$d_l_gas_consum_sa, pred_log_log3)

pred_const <- predict(model_const, newdata = test_df)
metrics_const <- calc_metrics(test_df$d_l_gas_consum_sa, pred_const)

# Predict and calculate metrics for lagged models
pred_log_log_lag1 <- predict(model_loglog_lag1, newdata = test_lagged_df)
metrics_log_log_lag1 <- calc_metrics(test_lagged_df$d_l_gas_consum_sa, pred_log_log_lag1)

pred_log_log_lag2 <- predict(model_loglog_lag2, newdata = test_lagged_df)
metrics_log_log_lag2 <- calc_metrics(test_lagged_df$d_l_gas_consum_sa, pred_log_log_lag2)

pred_log_log_lag3 <- predict(model_loglog_lag3, newdata = test_lagged_df)
metrics_log_log_lag3 <- calc_metrics(test_lagged_df$d_l_gas_consum_sa, pred_log_log_lag3)



# Combine all results into one table
results <- bind_rows(
  metrics_linear_linear %>% mutate(Model = "Linear-Linear"),
  metrics_model_exp      %>% mutate(Model = "Log-Linear"),
  metrics_log_log1       %>% mutate(Model = "Log-Log1"),
  metrics_log_log2       %>% mutate(Model = "Log-Log2"),
  metrics_log_log3       %>% mutate(Model = "Log-Log3"),
  metrics_log_log_lag1   %>% mutate(Model = "Log-Log Lag1"),
  metrics_log_log_lag2   %>% mutate(Model = "Log-Log Lag2"),
  metrics_log_log_lag3   %>% mutate(Model = "Log-Log Lag3"),
  metrics_const          %>% mutate(Model = "Constant (no price)"),
) %>%
  select(Model, ME, RMSE, MAE, MAPE)

print(results)

# Find best model by each metric (lowest error)
best_by_rmse <- results$Model[which.min(results$RMSE)]
best_by_mae  <- results$Model[which.min(results$MAE)]
best_by_mape <- results$Model[which.min(results$MAPE)]

cat("\nBest model by RMSE:", best_by_rmse)
cat("\nBest model by MAE:", best_by_mae)
cat("\nBest model by MAPE:", best_by_mape, "\n")

#### Visualize

# Load libraries
library(dplyr)
library(tidyr)
library(ggplot2)

# --- Ensure 'date' is a column in test_df and test_lagged_df ---
if (!"date" %in% colnames(test_df)) {
  test_df <- test_df %>%
    mutate(date = as.Date(row.names(test_df)))
}

if (!"date" %in% colnames(test_lagged_df)) {
  test_lagged_df <- test_lagged_df %>%
    mutate(date = as.Date(row.names(test_lagged_df)))
}

# --- 1. Prepare test data for Log-Log1 ---
loglog1_vars <- c("l_gas_price_sa", "l_gas_consum2", "l_income", "l_pop_sa")

test_df_loglog1 <- test_df %>%
  filter(complete.cases(across(all_of(loglog1_vars)))) %>%
  slice(1:length(pred_log_log1))  # Match predictions length

test_df_loglog1$Predicted_LogLog1 <- pred_log_log1

plot_data_loglog1 <- test_df_loglog1 %>%
  select(date, Actual = l_gas_consum_sa, Predicted = Predicted_LogLog1) %>%
  pivot_longer(cols = c(Actual, Predicted), names_to = "Type", values_to = "Value")

plot_loglog1 <- ggplot(plot_data_loglog1, aes(x = date, y = Value, color = Type)) +
  geom_line(linewidth = 1) +
  labs(title = "Log-Log1 Model: Actual vs Predicted",
       x = "Date", y = "Log Gas Consumption") +
  scale_color_manual(values = c("Actual" = "blue", "Predicted" = "red")) +
  theme_minimal()

print(plot_loglog1)


# --- 2. Prepare test data for Log-Log Lag1 ---
test_df_lag1 <- test_lagged_df %>%
  slice(1:length(pred_log_log_lag1))  # Match prediction length

test_df_lag1$Predicted_LogLogLag1 <- pred_log_log_lag1

plot_data_logloglag1 <- test_df_lag1 %>%
  select(date, Actual = d_l_gas_consum_sa, Predicted = Predicted_LogLogLag1) %>%
  pivot_longer(cols = c(Actual, Predicted), names_to = "Type", values_to = "Value")

plot_logloglag1 <- ggplot(plot_data_logloglag1, aes(x = date, y = Value, color = Type)) +
  geom_line(linewidth = 1) +
  labs(title = "Log-Log Lag1 Model: Actual vs Predicted",
       x = "Date", y = "Δ Log Gas Consumption") +
  scale_color_manual(values = c("Actual" = "blue", "Predicted" = "red")) +
  theme_minimal()

print(plot_logloglag1)

summary(model_loglog_lag1)

##### WE FOUND THAT THE BEST MODEL IS log-log1 - MAPE  ############
##### WE FOUND THAT THE BEST MODEL IS log-log lag1  - MAE AND RMSE  ############


# --- Challenger 1: Add price^2 to the log-linear model
# price^2 Capture curvature in the price-response relationship



champion <- model_loglog_lag1
champion_perf <- list(rmse = metrics_log_log_lag1$RMSE)
champion_name <- " Name:::: log_log_lag1)"


# Add price^2 term to both training and testing sets

train_xts$price2 <- train_xts$gas_price_sa^2
test_xts$price2 <- test_xts$gas_price_sa^2

challenger1 <- lm(l_gas_consum_sa ~ gas_price_sa + price2 + income + pop_sa, data = train_xts)

# For log-linear and log-log models, exponentiate predictions back
# Takes predicted log-values and applies exp() to get predictions on the original consumption scale.
predict_exp <- function(model, newdata) {
  exp(predict(model, newdata = newdata))
}


pred_challenger1 <- predict_exp(challenger1, test_xts)

challenger1_perf <- list(
  rmse = rmse(test_xts$gas_consum_sa, pred_challenger1),
  mae = mae(test_xts$gas_consum_sa, pred_challenger1),
  mape = mean(abs((test_xts$gas_consum_sa - pred_challenger1) / test_xts$gas_consum_sa)) * 100
)

if (challenger1_perf$rmse < metrics_log_log_lag1$RMSE) {  
  champion <- challenger1
  champion_perf <- challenger1_perf
  champion_name <- "Exponential (log-linear) + Price^2"
}




# --- Challenger 2: Add log(price)^2 to log-log model
train_xts$log_price2 <- train_xts$l_gas_price_sa^2
test_xts$log_price2 <- test_xts$l_gas_price_sa^2

challenger2 <- lm(l_gas_consum_sa ~ l_gas_price_sa + log_price2 + income + pop_sa, data = train_xts)

# Exponentiate predictions back to original scale
predict_exp <- function(model, newdata) {
  exp(predict(model, newdata = newdata))
}

pred_challenger2 <- predict_exp(challenger2, test_xts)


challenger2_perf <- list(
  rmse = rmse(test_xts$gas_consum_sa, pred_challenger2),
  mae = mae(test_xts$gas_consum_sa, pred_challenger2),
  mape = mean(abs((test_xts$gas_consum_sa - pred_challenger2) / test_xts$gas_consum_sa)) * 100
)


if (challenger2_perf$rmse < champion_perf$rmse) {
  champion <- challenger2
  champion_perf <- challenger2_perf
  champion_name <- "Constant Elasticity + Log Price^2"
}

# --- Final Result
print(paste("Champion model is:", champion_name))
print(champion_perf)


# Diagnostics ((linearity, homoscedasticity, normality,multicollinearity))
library(car)
library(ggplot2)

# to check multicollinearity
vif_vals <- vif(model_loglog_lag1)
print(vif_vals)
# check 


library(lmtest)

# Run Breusch-Pagan test for heteroscedasticity
bptest_result <- bptest(model_loglog_lag1)

print(bptest_result)


# Shapiro-Wilk test for normality of residuals
shapiro_test <- shapiro.test(resid(model_loglog_lag1))
print(shapiro_test)




#### VISUALIZATION

library(ggplot2)
library(tidyr)
library(dplyr)

# Prepare data frame for challenger1 plot
plot_df_challenger1 <- test_xts %>%
  as.data.frame() %>%
  mutate(Date = index(test_xts),
         Actual = gas_consum_sa,
         Predicted = pred_challenger1) %>%
  select(Date, Actual, Predicted) %>%
  pivot_longer(cols = c(Actual, Predicted), names_to = "Type", values_to = "Value")

# Plot challenger1 predictions
plot_challenger1 <- ggplot(plot_df_challenger1, aes(x = Date, y = Value, color = Type)) +
  geom_line(size = 1) +
  labs(title = "Challenger 1: Actual vs Predicted Gas Consumption",
       x = "Date", y = "Gas Consumption") +
  scale_color_manual(values = c("Actual" = "blue", "Predicted" = "red")) +
  theme_minimal()

print(plot_challenger1)


# Prepare data frame for challenger2 plot
plot_df_challenger2 <- test_xts %>%
  as.data.frame() %>%
  mutate(Date = index(test_xts),
         Actual = gas_consum_sa,
         Predicted = pred_challenger2) %>%
  select(Date, Actual, Predicted) %>%
  pivot_longer(cols = c(Actual, Predicted), names_to = "Type", values_to = "Value")

# Plot challenger2 predictions
plot_challenger2 <- ggplot(plot_df_challenger2, aes(x = Date, y = Value, color = Type)) +
  geom_line(size = 1) +
  labs(title = "Challenger 2: Actual vs Predicted Gas Consumption",
       x = "Date", y = "Gas Consumption") +
  scale_color_manual(values = c("Actual" = "blue", "Predicted" = "red")) +
  theme_minimal()

print(plot_challenger2)


#### price elasticity of  log-log lag1 - champion model


summary(model_loglog_lag1)
coef_immediate <- coef(model_loglog_lag1)["d_l_gas_price_sa"]    
coef_lagged   <- coef(model_loglog_lag1)["lag1_d_l_gas_price_sa"]

total_elasticity <- coef_immediate + coef_lagged

cat("Immediate Price Elasticity:", round(coef_immediate, 4), "\n")
cat("Lagged Price Elasticity:", round(coef_lagged, 4), "\n")
cat("Total Elasticity:", round(total_elasticity, 4), "\n")



## the sensitivity of the slope coefficient - log-log lag1 - champion model



library(tibble)
library(dplyr)

# Define a realistic range for slopes: negative (typical for demand)
slope_factors <- seq(-0.5, 0.05, by = 0.05)

sensitivity_results <- tibble()

for (slope_current in slope_factors) {
  for (slope_lag1 in slope_factors) {
    
    # Simulate gas consumption using modified slopes
    train_xts_lagged_mod <- train_xts_lagged
    train_xts_lagged_mod$d_l_gas_consum_sa_sim <- 
      slope_current * train_xts_lagged$d_l_gas_price_sa +
      slope_lag1 * train_xts_lagged$lag1_d_l_gas_price_sa +
      coef(model_loglog_lag1)["l_gas_consum2"] * train_xts_lagged$l_gas_consum2 +
      coef(model_loglog_lag1)["l_income"] * train_xts_lagged$l_income +
      rnorm(nrow(train_xts_lagged), mean = 0, sd = 0.05)  # small noise
    
    # Fit model on simulated data — note: l_pop_sa removed
    model_sim <- lm(d_l_gas_consum_sa_sim ~ d_l_gas_price_sa + lag1_d_l_gas_price_sa + 
                      l_gas_consum2 + l_income, 
                    data = na.omit(train_xts_lagged_mod))
    
    # Extract elasticities
    elasticity_current <- coef(model_sim)["d_l_gas_price_sa"]
    elasticity_lag1 <- coef(model_sim)["lag1_d_l_gas_price_sa"]
    total_elasticity <- elasticity_current + elasticity_lag1
    
    # Classify
    elasticity_class <- ifelse(abs(total_elasticity) > 1, "Elastic (>1)", "Inelastic (<1)")
    
    # Save result
    sensitivity_results <- bind_rows(sensitivity_results, tibble(
      Slope_Current = round(slope_current, 2),
      Slope_Lag1 = round(slope_lag1, 2),
      Elasticity_Current = round(elasticity_current, 3),
      Elasticity_Lag1 = round(elasticity_lag1, 3),
      Total_Elasticity = round(total_elasticity, 3),
      Elasticity_Class = elasticity_class
    ))
  }
}

# View results
print(sensitivity_results)



# Identify the optimal price that maximizes revenue and assess its sensitivity to various price floors.


# Function to simulate revenue based on a range of prices
simulate_revenue <- function(model, df, price_seq) {
  sim_df <- data.frame(gas_price_sa = price_seq)
  
  # Calculate log-differences
  sim_df$log_gas_price_sa <- log(sim_df$gas_price_sa)
  sim_df$d_l_gas_price_sa <- c(NA, diff(sim_df$log_gas_price_sa))
  sim_df <- sim_df[-1, ]
  sim_df$lag1_d_l_gas_price_sa <- dplyr::lag(sim_df$d_l_gas_price_sa, 1)
  sim_df <- sim_df[-1, ]
  
  # Use average values for other predictors
  sim_df$l_gas_consum2 <- mean(df$l_gas_consum2, na.rm = TRUE)
  sim_df$l_income         <- mean(df$l_income, na.rm = TRUE)
  sim_df$l_pop_sa            <- mean(df$l_pop_sa, na.rm = TRUE)
  
  # Predict differenced log-consumption
  sim_df$predicted_d_l_consum_sa <- predict(model, newdata = sim_df)
  
  # Reconstruct log consumption from a base value
  base_log_consum <- mean(df$l_gas_consum, na.rm = TRUE)
  sim_df$log_consum <- base_log_consum + cumsum(ifelse(is.na(sim_df$predicted_d_l_consum_sa), 0, sim_df$predicted_d_l_consum_sa))
  
  # Convert to level consumption
  sim_df$consumption <- exp(sim_df$log_consum)
  
  # Compute revenue
  sim_df$revenue <- sim_df$gas_price_sa * sim_df$consumption
  
  # Drop incomplete rows
  return(na.omit(sim_df))
}

# Define price range
min_price <- exp(min(df$l_gas_price_sa, na.rm = TRUE))
max_price <- exp(max(df$l_gas_price_sa, na.rm = TRUE))
price_seq <- seq(min_price, max_price, length.out = 1000)

# Simulate over full price range
results <- simulate_revenue(model_loglog_lag1, df, price_seq)

# Find optimal price
opt_index <- which.max(results$revenue)
optimal_price <- results$gas_price_sa[opt_index]
max_revenue   <- results$revenue[opt_index]

# Output
cat("Optimal Price (max revenue):", round(optimal_price, 2), "\n")
cat("Maximum Revenue:", round(max_revenue, 2), "\n")

# Plot
plot(results$gas_price, results$revenue, type = "l", col = "blue",
     main = "Revenue vs Gas Price",
     xlab = "Gas Price", ylab = "Revenue")
abline(v = optimal_price, col = "red", lty = 2)

# --- OPTIONAL: ADD CONSTRAINTS TO PRICE RANGE ---

# Set constraints
min_allowed_price <- 1.5
max_allowed_price <- 10

# Filter price sequence
constrained_price_seq <- price_seq[price_seq >= min_allowed_price & price_seq <= max_allowed_price]

# Run constrained simulation
constrained_results <- simulate_revenue(model_loglog_lag1, df, constrained_price_seq)

# Find optimal constrained price
opt_index_c <- which.max(constrained_results$revenue)
optimal_price_c <- constrained_results$gas_price_sa[opt_index_c]
max_revenue_c   <- constrained_results$revenue[opt_index_c]

# Output
cat("Optimal Price (under constraints):", round(optimal_price_c, 2), "\n")
cat("Maximum Revenue (under constraints):", round(max_revenue_c, 2), "\n")

# Plot constrained
plot(constrained_results$gas_price_sa, constrained_results$revenue, type = "l", col = "darkgreen",
     main = "Revenue vs Gas Price (Constrained)",
     xlab = "Gas Price", ylab = "Revenue")
abline(v = optimal_price_c, col = "red", lty = 2)


