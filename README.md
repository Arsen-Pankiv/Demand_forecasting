# Analysing  Gasoline Consumption Dynamics: Forecasting, Price Elasticity, and Revenue Strategies

## Introduction 

This project analyzes and forecasts **U.S. gasoline demand** by examining consumption patterns, price responsiveness, and revenue optimization strategies. The **goals** are to develop reliable short-term **forecasts**, estimate **price elasticity**, and identify **pricing strategies** that **maximize revenue** without significantly reducing demand.

Given gasoline’s essential role in transportation and the economy, **accurate forecasting** is **critical** for energy companies, policymakers, and supply chain managers. However, demand is influenced by complex factors including economic conditions, consumer behavior, price volatility, and policy changes.

The study focuses on **three areas**: **(1)** time series forecasting of gasoline consumption, **(2)** estimating price elasticity to assess demand sensitivity, and **(3)** optimizing pricing for revenue. This approach provides actionable insights for efficient operations and strategic pricing in the energy sector.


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

To identify the most effective **price response function**, we evaluated several **regression models** incorporating different transformations of **gas consumption** and **gas price**. The scatter plot in **Figure 9** illustrates a weakly **negative linear relationship** between the two variables. While the regression line reveals a slight **downward trend**, the wide dispersion of points around the line suggests that **linearity** is not a dominant characteristic of their interaction.


<div align="center">
  <img src="screenshots/image_9.png" alt="image_9" width="600" height="400" />
</div>

<div align="center">
  <img src="screenshots/image_10.png" alt="image_10" width="600" height="250" />
</div>

When comparing **model performance** using error metrics **(Table 6)**, **Log-Log Lag1** achieved the lowest **RMS** (0.000975) and **MAE** (0.000783), outperforming all other specifications. Although **Log-Log1** had the lowest **MAPE** (0.103), **MAPE** was excluded from model selection due to the presence of very small values in the differenced log series, which can make this metric unstable or misleading.

<div align="center">
  <img src="screenshots/image_11.png" alt="image_11" width="500" height="100" />
</div>


<div align="center">
  <img src="screenshots/image_12.png" alt="image_12" width="500" height="300" />
</div>


The **regression summary** of the **Log-Log Lag1** model **(Figure 11)** shows that price-related variables, including **current** and **lagged differenced log** prices, are **not statistically significant**. In contrast, **income** is a significant driver of **gas consumption** (p < 0.001). This reflects the economic reality that income strongly drives consumption, while price effects can be **delayed** or weak. The low **adjusted R-squared** and insignificant price coefficients likely reflect the **inelastic** nature of essential goods like gas. Because consumers cannot easily reduce consumption, demand remains relatively stable despite price fluctuations, weakening the observable immediate price effect and resulting in modest model explanatory power.

<div align="center">
  <img src="screenshots/image_13.png" alt="image_13" width="600" height="150" />
</div>


<div align="center">
  <img src="screenshots/image_14.png" alt="image_14" width="600" height="100" />
</div>

A critical part of **model validation** involved diagnostic checks for **violations** of regression assumptions. Initially, **l_income** and **l_pop_sa** showed severe **multicollinearity** (VIFs > 95; correlation **0.994**) **(Figure 12)**. Removing **l_pop_sa** lowered VIFs to **1.1–1.4**, resolving the issue **(Figure 13)**. The **Breusch-Pagan test** (p = 0.336) indicated **no heteroscedasticity**, and the **Shapiro-Wilk test** (W = 0.987, p = 0.384) confirmed residuals are normally distributed. 


<div align="center">
  <img src="screenshots/image_15.png" alt="image_15" width="600" height="150" />
</div>

Moreover, it outperformed **2 challenger models** across key **accuracy metrics**, demonstrating superior predictive capability, as shown in **Figure 14**.
Overall, the **Log-Log Lag1** model, which captures **lagged behavioral price responses** and addresses **multicollinearity**, balances **predictive accuracy** with theoretical soundness. Diagnostics support its reliability, making it the **champion price response function** for forecasting **gas consumption**. For a visual representation of the model's performance, refer to **Figure 15**.


<div align="center">
  <img src="screenshots/image_16.png" alt="image_16" width="700" height="400" />
</div>

### Elasticity: 


<div align="center">
  <img src="screenshots/image_17.png" alt="image_17" width="600" height="150" />
</div>

In this analysis, the immediate **price elasticity of gas consumption** is estimated at **-0.0021**, and **the lagged elasticity** at **-0.0007**, resulting in a total elasticity of **-0.0028**, as shown in **Figure 16**. These values confirm that gas consumption is highly price **inelastic**, meaning demand responds only **minimally** to price changes. This is consistent with the essential nature of gasoline consumers typically cannot reduce usage substantially in the short run, even when prices increase. 


### Sensitivity of the slope coefficient:

<div align="center">
  <img src="screenshots/image_18.png" alt="image_18" width="500" height="500" />
</div>

The sensitivity analysis **(see Table 7)** confirms that **gas demand** is consistently **inelastic** across various **immediate** and **lagged price effects**, with total elasticity well below **one**. Even strong price changes lead to only moderate demand shifts, reflecting gasoline’s necessity status. Lagged effects are smaller and sometimes positive, indicating **delayed responses**. These findings reinforce the **Log-Log Lag1** model’s conclusion of robust **inelasticity** in gasoline demand.

## The Optimal Price and Revenue


<div align="center">
  <img src="screenshots/image_19.png" alt="image_19" width="600" height="400" />
</div>


<div align="center">
  <img src="screenshots/image_20.png" alt="image_20" width="550" height="120" />
</div>


This simulation models **monthly gas revenue** as a function of price using a **log-log** specification with **lagged price changes** and **socioeconomic** controls. Keeping income, population, and past consumption fixed, the analysis identifies an optimal price of **$3.01 per gallon**, at which revenue reaches **$29.5 million** **(Figure 18)**.

The revenue curve shown in **Figure 17** illustrates how **rising prices** lead to **higher revenue**, driven by the model’s assumption of **inelastic** short-run demand. The optimal price remains **stable** across various price floors, such as a floor of **$1.50**, indicating that revenue is largely **insensitive** to moderate pricing constraints.

## Business Implications & Limitations

### ARIMA (1,1)

**Business Implications:**
Reliable short-term forecasting of gas consumption using the **ARIMA(1,1)** model supports more informed operational planning. Accurate predictions help optimize inventory levels, align procurement with demand, and improve budgeting for logistics and supply.


**Limitations:**
Assumes linearity and constant variance; less effective for long-term forecasts or periods of economic shocks. Seasonality requires additional adjustments.

### Log-Log Lag1

**Business Implications:**
Gas demand is highly inelastic; moderate price increases can raise revenue with minimal consumption impact. Lagged effects allow anticipating future demand shifts.

**Limitations:**
Low adjusted R² indicates other factors (behavioral, policy) are not captured. Including these could improve predictive accuracy.

### Revenue Optimization & Price Floor

**Business Implications:**
Optimal price is stable across moderate price floors, providing flexibility for pricing and revenue maximization.

**Limitations:**
Does not capture time-fixed effects or real-world variability fully; assumes stable socioeconomic conditions.


## Key Insights & Recommendations


### Key Findings:

- **ARIMA(1,1)** delivers accurate short-term forecasts for operational planning.

- **Gas demand** is extremely price **inelasti**c (total elasticity ≈ –0.0028).

- **Log-log regression** with lagged prices best captures consumer behavior, reflecting gradual adjustments.

- Optimal revenue achieved at **$3.01 per gallon**; modest price increases do not reduce demand.

### Recommendations:

- Enhance models with behavioral, environmental, and policy variables.

- Re-train models regularly to adapt to economic or policy changes.

- Expand scenario simulations to test broader price and market conditions.

- Incorporate real-time monitoring for dynamic forecasting and pricing adjustments.

## How to Use  

1. **Install dependencies**: fredr, dplyr, lubridate, forecast, ggplot2, tidyr, xts, tseries, urca, lmtest, FinTS, Ecdat, caret, Metrics, tibble, GGally, car.
2. **Load dataset**: use read.csv() and adjust the file path/directory as needed.


## Author  
Created by **Arsen Pankiv**  
- [LinkedIn](https://www.linkedin.com/in/arsen-pankiv-6082b4349/)  
- [GitHub](https://github.com/Arsen-Pankiv)

