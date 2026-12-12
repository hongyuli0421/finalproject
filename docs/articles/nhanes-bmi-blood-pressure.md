# BMI and Systolic Blood Pressure Among Adults Aged 40 and Older

## Research question

Among adults aged 40 years and older in the 2009–2012 NHANES educational
sample, how is body mass index (BMI) associated with average systolic
blood pressure?

## Data provenance and population

The [`NHANES` R package](https://cran.r-project.org/package=NHANES)
contains an educational resample of the U.S. National Center for Health
Statistics’ [2009–2010 and 2011–2012 NHANES
surveys](https://www.cdc.gov/nchs/nhanes/). NHANES collected interviews
and health examinations from the civilian, noninstitutionalized
population. The package’s 10,000-row teaching dataset was resampled with
replacement from `NHANESraw`; it is not a research database. Each row
represents a resampled participant record, and participants can appear
more than once. We retain the supplied resample, as proposed, and
account for repeated IDs in the model uncertainty. Findings describe
this educational sample, not a current national estimate. The original
survey’s complex design is not fully represented by this procedure.

BMI (`BMI`, kg/m²) is the continuous exposure; average systolic blood
pressure (`BPSysAve`, mm Hg) is the continuous outcome. We restrict to
`Age >= 40`. Age, recorded sex (`Gender`), and reported race/ethnicity
(`Race1`) are included as prespecified covariates. Age can reflect
duration of exposure and physiological changes; sex and race/ethnicity
can reflect differences in social and health contexts. Race/ethnicity is
not interpreted as a biological cause. A [pooled analysis of prospective
studies](https://doi.org/10.1016/S0140-6736(09)60571-7) describes
associations between BMI, blood pressure, and mortality and motivates
examining this relationship.

## Data preparation and descriptive statistics

Missing values are not treated as zero. We use complete records for the
adjusted analysis and show how many were excluded. Because the same
sample is used for both models, their estimates can be compared
directly. All counts below refer to resampled rows unless identified as
unique IDs.

|          | variable | missing_rows |
|:---------|:---------|-------------:|
| BMI      | BMI      |           49 |
| BPSysAve | BPSysAve |          147 |
| Age      | Age      |            0 |
| Gender   | Gender   |            0 |
| Race1    | Race1    |            0 |

Missing values among adults aged 40 or older (one row may be missing
multiple variables). {.table .caption-top}

Of 4541 eligible rows, 188 were excluded for missing analysis variables,
leaving **4353 rows from 2742 distinct participant IDs**. For complete
records, median age was 56.0 (48.0–66.0) years, median BMI was 28.1
(24.7–32.4) kg/m², and median systolic blood pressure was 123.0
(113.0–135.0) mm Hg; parentheses show the interquartile range (IQR).

| group    | rows | age_median_IQR   | female_percent |
|:---------|-----:|:-----------------|---------------:|
| Included | 4353 | 56.0 (48.0–66.0) |           51.0 |
| Excluded |  188 | 58.5 (49.0–70.0) |           56.9 |

Comparison of included and excluded records; percentages are based on
available sex values. {.table .caption-top}

| Sex    | Race/ethnicity | Rows |
|:-------|:---------------|-----:|
| female | Black          |  231 |
| male   | Black          |  211 |
| female | Hispanic       |  105 |
| male   | Hispanic       |   98 |
| female | Mexican        |  114 |
| male   | Mexican        |  153 |
| female | White          | 1629 |
| male   | White          | 1549 |
| female | Other          |  139 |
| male   | Other          |  124 |

Complete records by sex and race/ethnicity. {.table .caption-top}

``` r

ggplot(d, aes(BMI, BPSysAve)) + geom_point(alpha = .12, size = .8) +
  geom_smooth(method = "loess", se = FALSE, colour = "#136f8a") +
  labs(x = "BMI (kg/m²)", y = "Average systolic blood pressure (mm Hg)") + theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](nhanes-bmi-blood-pressure_files/figure-html/fig-bmi-bp-1.png)

Figure 1: BMI and average systolic blood pressure in complete records;
the line is a descriptive smooth. Overlapping resampled rows are shown
with transparency.

## Methods and findings

We fit unadjusted and age-, sex-, and race/ethnicity-adjusted linear
regressions. The BMI coefficient represents the difference in mean
systolic pressure for a 5 kg/m² higher BMI. To avoid treating duplicated
resampled records as independent people, 95% confidence intervals use a
participant-ID clustered sandwich standard error with a small-sample
correction and a t reference distribution with number of distinct IDs
minus one degrees of freedom. These intervals address repeated IDs, but
do not reconstruct the original survey design.

| model | Difference in mm Hg per 5 kg/m² (95% CI) |
|:---|:---|
| Unadjusted | 0.88 (0.23 to 1.52) |
| Adjusted for age, sex, and race/ethnicity | 0.89 (0.25 to 1.53) |

The adjusted association was **0.89 (0.25 to 1.53) mm Hg per 5 kg/m²**
(estimate and 95% confidence interval). This is an association in the
observed data and does not establish that changing BMI would cause that
change in blood pressure.

``` r

ggplot(data.frame(fitted = fitted(m1), residual = resid(m1)), aes(fitted, residual)) +
  geom_point(alpha = .12, size = .8) + geom_hline(yintercept = 0, linetype = 2) +
  geom_smooth(method = "loess", se = FALSE, colour = "#a64536") +
  labs(x = "Fitted systolic blood pressure (mm Hg)", y = "Residual (mm Hg)") + theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](nhanes-bmi-blood-pressure_files/figure-html/fig-residual-1.png)

Figure 2: Adjusted model residuals against fitted values; the smooth
helps assess systematic departures from a linear mean model.

We also explore whether the BMI slope varies with age or sex, as
suggested in the course materials. The following interaction
coefficients are exploratory and should not be treated as definitive
subgroup claims. The age interaction measures change in the BMI slope
per additional year; the sex interaction measures the slope difference
for males relative to females. Both models retain the other prespecified
adjustments.

| contrast                   | estimate_and_95_CI     |
|:---------------------------|:-----------------------|
| BMI × age (per year)       | -0.13 (-0.19 to -0.08) |
| BMI × male (versus female) | -0.96 (-2.29 to 0.37)  |

Exploratory interactions, using ID-clustered confidence intervals.
{.table .caption-top}

## Interpretation and limitations

Blood pressure and BMI were measured in the same survey period, so
temporality is uncertain. Medication use, diet, activity, socioeconomic
conditions, and other unmeasured factors may confound the relationship.
Complete-case selection can bias results if missingness is related to
exposure or outcome. The scatterplot and residual plot should be checked
for nonlinearity, outliers, and unequal variation; a single linear slope
is only a summary. Duplicate-ID clustering does not replace a
design-based analysis of original NHANES survey weights, strata, and
primary sampling units. A suitable next step would use `NHANESraw` or
original CDC files with survey design methods and examine blood-pressure
medication and flexible BMI effects.
