# Demand_forecasting

## Introduction 

## Preliminary Analysis

The **dataset** includes key U.S. economic and energy variables: **gas_consum** (12-month total vehicle miles travelled as a proxy for gasoline consumption), **gas_consum2** (total vehicle sales), **gas_price** (average retail gasoline price per gallon), **income** (real disposable personal income), and **pop** (total population). All series are monthly and mostly not seasonally adjusted

The **dataset used** in this project are available for access [here](/data.csv).


### Cleaning

We cleaned the data by removing any rows with **missing values** and checked for **duplicate** rows. After finding **zero** duplicates, we confirmed that no rows needed to be removed, ensuring the dataset is **complete** and ready for analysis.

<div align="center">
  <img src="screenshots/image_1.png" alt="image_1" width="450" height="450" />
</div>

As shown in **Figure 2**, average monthly gasoline consumption is about **2.78 million units** with moderate variation. Vehicle sales are stable, averaging around **16.9 million**. Gasoline prices average **$1.66** per gallon but fluctuate moderately. Disposable income averages **$10,339**, and the population is around **286,000**, both showing little variation. These stats help understand the dataset’s overall trends.

<div align="center">
  <img src="screenshots/image_2.png" alt="image_2" width="500" height="500" />
</div>

**Figure 4** shows Finished Motor Gasoline Supplied **(gas_consum)** rising steadily from **1996** to **2007**, driven by economic and population growth. Average Retail Price of Gasoline **(gas price)** is volatile, especially around **2004–2007**, reflecting market shocks. Total Vehicle Sales **(gas_consum2)** capture short-term fluctuations and seasonality. Real Disposable Personal Income **(income)** increases consistently, indicating economic expansion, while Population **(pop)** grows smoothly.


## The “best” Model

### Data Transformation and Differencing:

We performed **seasonal decomposition** to remove **seasonality** from gas consumption, gas price, and population data. Then, we **log-transformed** the series to stabilize **variance**. To remove **trends** and achieve **stationarity**, we took first **differences** of both the log-transformed **(Figure 5)** and original series. These transformations prepare the dataset for further stationarity testing.

<div align="center">
  <img src="screenshots/image_3.png" alt="image_3" width="500" height="500" />
</div>


### ADF:

We performed **Augmented Dickey-Fuller (ADF)** tests on both the first-differenced log-transformed and non-log-transformed series to assess **stationarity**. Most series were stationary after first differencing, except for the population variables **d_pop_sa** and **d_l_pop_sa**, which remained non-stationary. To address this, we applied **second differencing** to these population series and re-tested for stationarity using **ADF** with **drift terms**, confirming stationarity after the second differencing. Results are summarized in **Table 1** (non-log differenced series), **Table 2** (log differenced series), and **Table 3** (second differences for pop_sa and l_pop_sa.

<div align="center">
  <img src="screenshots/image_4.png" alt="image_4" width="500" height="500" />
</div>


### Model Selection and Forecast Accuracy:

In our analysis, we focused on forecasting the **gas_consum** variable using several time series models, including Simple Exponential Smoothing **(SES)**, **Holt’s Linear Trend**, Holt-Winters (**additive** and **multiplicative**), and **ARIMA** models. The series was first **log-transformed** and **differenced (d_l_gas_consum)** to ensure stationarity, which is a prerequisite for **ARIMA** modelling. Model performance was evaluated using accuracy metrics such as Mean Error **(ME)**, Mean Absolute Error **(MAE**), and Root Mean Square Error **(RMSE)**. Although the Mean Absolute Percentage Error **(MAPE)** was initially computed, it was ultimately excluded from consideration because forecasting a differenced log series can result in very small or even negative values for example, **0.0001** which makes MAPE misleading or undefined in this context. 

<div align="center">
  <img src="screenshots/image_5.png" alt="image_5" width="500" height="200" />
</div>


As shown in **Table 4**, SES, ARIMA(1,1), and ARIMA(2,2) all achieved the lowest **RMSE (0.0015)**, indicating strong predictive accuracy. However, **SES** assumes no trend or seasonality in the data, which limits its appropriateness for series with evolving dynamics. Both **ARIMA(1,1)** and **ARIMA(2,2)** followed closely in performance (**RMSE = 0.0015)**, with similarly low **ME** and **MAE** values. **Holt** and **Holt-Winters** models performed worse, particularly in **RMSE** and **MAE**. Due to the use of a differenced log series, **MAPE** was excluded from final comparisons as it becomes unreliable with near-zero or negative values.

<div align="center">
  <img src="screenshots/image_6.png" alt="image_6" width="600" height="500" />
</div>


In terms of model selection, **ARIMA(2,2)** had the lowest **AIC**, suggesting slightly better **in-sample fit**, while **ARIMA(1,1)** was favoured by **BIC** for its simplicity. As seen in **Table 5**, ARMA(1,1) passed all residual diagnostics with **high p-values**: no significant autocorrelation **(p = 0.7811)**, heteroscedasticity **(p = 0.8527)**, or normality violations **(p = 0.1971)**. ARMA(2,2) showed marginally weaker results in these tests.

Although **SES** yielded **the lowest forecast error**, the decision to select **ARIMA(1,1**) balances solid predictive accuracy with statistically well-behaved residuals and a more flexible structure to accommodate time series dynamics. Visual forecast **comparisons** are provided in **Figures 6–8.**

<div align="center">
  <img src="screenshots/image_7.png" alt="image_7" width="600" height="400" />
</div>


<div align="center">
  <img src="screenshots/image_8.png" alt="image_8" width="600" height="400" />
</div>

## The “champion” Model

To identify the most effective price response function, we evaluated several regression models incorporating different transformations of gas consumption and gas price. The scatter plot in Figure 9 illustrates a weakly negative linear relationship between the two variables. While the regression line reveals a slight downward trend, the wide dispersion of points around the line suggests that linearity is not a dominant characteristic of their interaction.


<div align="center">
  <img src="screenshots/image_9.png" alt="image_9" width="600" height="400" />
</div>

<div align="center">
  <img src="screenshots/image_10.png" alt="image_10" width="600" height="250" />
</div>