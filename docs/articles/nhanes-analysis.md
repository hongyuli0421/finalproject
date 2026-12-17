# BMI and Systolic Blood Pressure in Adults Aged 40 and Older

## Research question

How is body mass index related to systolic blood pressure among adults
aged 40 and older in the NHANES educational dataset?

## Data source

The data used in this analysis come from the NHANES package in R. The
NHANES dataset is an educational resample based on the 2009–2010 and
2011–2012 National Health and Nutrition Examination Surveys conducted by
the National Center for Health Statistics. I included records for adults
aged 40 years and older.

The exposure is body mass index (BMI), measured in kg/m². The outcome is
average systolic blood pressure, measured in mm Hg. Age, sex, and
race/ethnicity are included as adjustment variables. The NHANES teaching
dataset contains some repeated participant IDs, so the number of records
is larger than the number of distinct participants.

Data source: https://cran.r-project.org/package=NHANES

## Load and prepare the data

``` r

library(NHANES)
data("NHANES")
dim(NHANES)
```

    [1] 10000    76

``` r

adults <- subset(NHANES, Age >= 40)
dim(adults)
```

    [1] 4541   76

``` r

variables <- c("BMI", "BPSysAve", "Age", "Gender", "Race1")
colSums(is.na(adults[, variables]))
```

         BMI BPSysAve      Age   Gender    Race1
          49      147        0        0        0 

## Descriptive statistics and visualization

``` r

analysis_data <- adults[complete.cases(adults[, variables]), ]
dim(analysis_data)
```

    [1] 4353   76

``` r

nrow(adults) - nrow(analysis_data)
```

    [1] 188

``` r

length(unique(analysis_data$ID))
```

    [1] 2742

``` r

summary(analysis_data[, c("Age", "BMI", "BPSysAve")])
```

          Age             BMI           BPSysAve
     Min.   :40.00   Min.   :15.02   Min.   : 78
     1st Qu.:48.00   1st Qu.:24.70   1st Qu.:113
     Median :56.00   Median :28.10   Median :123
     Mean   :57.58   Mean   :29.05   Mean   :125
     3rd Qu.:66.00   3rd Qu.:32.40   3rd Qu.:135
     Max.   :80.00   Max.   :81.25   Max.   :226  

``` r

table(analysis_data$Gender)
```

    female   male
      2218   2135 

``` r

table(analysis_data$Race1)
```

       Black Hispanic  Mexican    White    Other
         442      203      267     3178      263 

``` r

library(ggplot2)
ggplot(analysis_data, aes(x = BMI, y = BPSysAve)) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "loess", se = FALSE, color = "blue") +
  labs(
    title = "BMI and Systolic Blood Pressure",
    x = "BMI (kg/m²)",
    y = "Average Systolic Blood Pressure (mm Hg)"
  ) +
  theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](nhanes-analysis_files/figure-html/unnamed-chunk-2-1.png)

## Analysis and results

``` r

analysis_data$BMI5 <- analysis_data$BMI / 5
model1 <- lm(BPSysAve ~ BMI5, data = analysis_data)
model2 <- lm(
  BPSysAve ~ BMI5 + Age + Gender + Race1,
  data = analysis_data
)
summary(model1)
```

    Call:
    lm(formula = BPSysAve ~ BMI5, data = analysis_data)

    Residuals:
        Min      1Q  Median      3Q     Max
    -46.960 -12.042  -1.942  10.032 100.526

    Coefficients:
                Estimate Std. Error t value Pr(>|t|)
    (Intercept) 119.8698     1.2777   93.82  < 2e-16 ***
    BMI5          0.8762     0.2147    4.08 4.58e-05 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 18.18 on 4351 degrees of freedom
    Multiple R-squared:  0.003811,  Adjusted R-squared:  0.003582
    F-statistic: 16.65 on 1 and 4351 DF,  p-value: 4.583e-05

``` r

summary(model2)
```

    Call:
    lm(formula = BPSysAve ~ BMI5 + Age + Gender + Race1, data = analysis_data)

    Residuals:
        Min      1Q  Median      3Q     Max
    -55.699 -10.587  -1.157   9.079 101.411

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   92.25850    1.99520  46.240  < 2e-16 ***
    BMI5           0.88888    0.20306   4.377 1.23e-05 ***
    Age            0.53486    0.02197  24.343  < 2e-16 ***
    Gendermale     2.10016    0.51796   4.055 5.11e-05 ***
    Race1Hispanic -2.77145    1.44387  -1.919 0.054992 .
    Race1Mexican  -3.20290    1.32282  -2.421 0.015507 *
    Race1White    -5.02454    0.86814  -5.788 7.64e-09 ***
    Race1Other    -4.86021    1.33562  -3.639 0.000277 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17.01 on 4345 degrees of freedom
    Multiple R-squared:  0.1292,    Adjusted R-squared:  0.1278
    F-statistic: 92.07 on 7 and 4345 DF,  p-value: < 2.2e-16

``` r

cluster_ci <- function(model, id) {
  x <- model.matrix(model)
  e <- residuals(model)

  scores <- rowsum(x * as.vector(e), group = id)
  bread <- solve(crossprod(x))

  n <- nrow(x)
  p <- ncol(x)
  g <- length(unique(id))

  variance <- (g / (g - 1)) * ((n - 1) / (n - p)) *
    bread %*% crossprod(scores) %*% bread

  estimate <- coef(model)["BMI5"]
  se <- sqrt(diag(variance))["BMI5"]
  critical <- qt(0.975, df = g - 1)

  c(
    estimate = estimate,
    lower = estimate - critical * se,
    upper = estimate + critical * se
  )
}

results <- rbind(
  Unadjusted = cluster_ci(model1, analysis_data$ID),
  Adjusted = cluster_ci(model2, analysis_data$ID)
)

round(results, 3)
```

               estimate.BMI5 lower.BMI5 upper.BMI5
    Unadjusted         0.876      0.228      1.525
    Adjusted           0.889      0.250      1.527

## Model diagnostics

``` r

diagnostics <- data.frame(
  fitted = fitted(model2),
  residual = residuals(model2)
)

ggplot(diagnostics, aes(x = fitted, y = residual)) +
  geom_point(alpha = 0.2) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_smooth(method = "loess", se = FALSE, color = "blue") +
  labs(
    title = "Residuals and Fitted Values",
    x = "Fitted Systolic Blood Pressure (mm Hg)",
    y = "Residual (mm Hg)"
  ) +
  theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](nhanes-analysis_files/figure-html/unnamed-chunk-4-1.png)

## Exploratory interactions

``` r

model_age <- lm(
  BPSysAve ~ BMI5 * Age + Gender + Race1,
  data = analysis_data
)

model_gender <- lm(
  BPSysAve ~ BMI5 * Gender + Age + Race1,
  data = analysis_data
)

model_race <- lm(
  BPSysAve ~ BMI5 * Race1 + Age + Gender,
  data = analysis_data
)

coef(model_age)["BMI5:Age"]
```

     BMI5:Age
    -0.134688 

``` r

coef(model_gender)["BMI5:Gendermale"]
```

    BMI5:Gendermale
          -0.958632 

``` r

coef(model_race)[grep("BMI5:Race1", names(coef(model_race)))]
```

    BMI5:Race1Hispanic  BMI5:Race1Mexican    BMI5:Race1White    BMI5:Race1Other
            -0.1122973          2.1404922          1.2587109          1.5634328 

``` r

interaction_ci <- function(model, id, term) {
  x <- model.matrix(model)
  e <- residuals(model)
  scores <- rowsum(x * as.vector(e), group = id)
  bread <- solve(crossprod(x))

  n <- nrow(x)
  p <- ncol(x)
  g <- length(unique(id))

  variance <- (g / (g - 1)) * ((n - 1) / (n - p)) *
    bread %*% crossprod(scores) %*% bread

  estimate <- unname(coef(model)[term])
  se <- sqrt(diag(variance))[term]
  critical <- qt(0.975, df = g - 1)

  c(
    estimate = estimate,
    lower = estimate - critical * se,
    upper = estimate + critical * se
  )
}

age_result <- interaction_ci(
  model_age, analysis_data$ID, "BMI5:Age"
)

gender_result <- interaction_ci(
  model_gender, analysis_data$ID, "BMI5:Gendermale"
)

race_terms <- grep(
  "BMI5:Race1",
  names(coef(model_race)),
  value = TRUE
)

race_results <- t(sapply(
  race_terms,
  function(term) interaction_ci(model_race, analysis_data$ID, term)
))

round(age_result, 3)
```

          estimate lower.BMI5:Age upper.BMI5:Age
            -0.135         -0.188         -0.081 

``` r

round(gender_result, 3)
```

                 estimate lower.BMI5:Gendermale upper.BMI5:Gendermale
                   -0.959                -2.287                 0.370 

``` r

round(race_results, 3)
```

                       estimate lower.BMI5:Race1Hispanic upper.BMI5:Race1Hispanic
    BMI5:Race1Hispanic   -0.112                   -2.718                    2.494
    BMI5:Race1Mexican     2.140                   -0.446                    4.727
    BMI5:Race1White       1.259                   -0.343                    2.861
    BMI5:Race1Other       1.563                   -1.070                    4.197

## Discussion and limitations

Among 4,541 records for adults aged 40 years and older, 188 were
excluded because at least one analysis variable was missing. The final
analysis included 4,353 records from 2,742 distinct participant IDs. The
median BMI was 28.1 kg/m², and the median systolic blood pressure was
123 mm Hg.

The scatterplot showed a slight upward trend, although blood pressure
varied considerably among records with similar BMI values. In the
adjusted model, a 5-unit higher BMI was associated with an estimated
0.89 mm Hg higher average systolic blood pressure (95% CI: 0.25 to
1.53), after accounting for age, sex, and race/ethnicity. The confidence
interval accounts for repeated participant IDs.

The exploratory interaction analysis suggested that the BMI–blood
pressure association may vary with age. The individual confidence
intervals for the sex and race/ethnicity interaction estimates included
zero, so these results do not establish differences between groups.
Because several interactions were explored, these findings should be
interpreted cautiously.

This analysis has several limitations. The NHANES data used here were
adapted for teaching and include resampled records. Accounting for
repeated IDs does not fully reproduce the original survey design. Blood
pressure and BMI were measured during the same survey period, so this
analysis cannot establish a causal relationship. Medication use,
physical activity, diet, and other factors were not included in the
model. Excluding records with missing values may also affect the
results.
