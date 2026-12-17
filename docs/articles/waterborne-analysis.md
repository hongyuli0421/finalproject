# Water Exposure and Reported Outbreak Size

## Research question

Among reported waterborne outbreaks, how does the number of reported
illnesses compare between drinking water and treated recreational water?

## Data source

The data come from the Centers for Disease Control and Prevention (CDC)
outbreak records included in the `finalproject` R package. Each record
represents a reported outbreak, and the outcome is the number of
reported illnesses in that outbreak.

This analysis compares outbreaks classified only as drinking water with
those classified only as treated recreational water. Records with
multiple water exposure categories and other water exposure types were
excluded from this comparison. The analysis includes outbreak year and
state as adjustment variables.

Data source: https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json \##
Load and prepare the data

``` r

load("../data/waterborne.rda")

length(waterborne)
```

    [1] 66713

``` r

class(waterborne)
```

    [1] "list"

``` r

unique(unlist(lapply(waterborne, names)))
```

     [1] ":id"                          ":version"
     [3] ":created_at"                  ":updated_at"
     [5] "year"                         "month"
     [7] "state"                        "primary_mode"
     [9] "etiology"                     "etiology_status"
    [11] "setting"                      "illnesses"
    [13] "deaths"                       "water_exposure"
    [15] "water_type"                   "serotype_or_genotype"
    [17] "hospitalizations"             "info_on_hospitalizations"
    [19] "info_on_deaths"               "food_vehicle"
    [21] "ifsac_category"               "food_contaminated_ingredient"
    [23] "animal_type"                 

``` r

waterborne[[1]]
```

    $`:id`
    [1] "row-hyg9-jcdi~yik4"

    $`:version`
    [1] "rv-vb33.4br8-pajm"

    $`:created_at`
    [1] "2024-12-20T19:57:31.962Z"

    $`:updated_at`
    [1] "2024-12-20T19:57:31.962Z"

    $year
    [1] "1971"

    $month
    [1] "2"

    $state
    [1] "California"

    $primary_mode
    [1] "Water"

    $etiology
    [1] "Copper"

    $etiology_status
    [1] "Confirmed"

    $setting
    [1] "Restaurant"

    $illnesses
    [1] "2"

    $deaths
    [1] "0"

    $water_exposure
    [1] "Drinking water"

    $water_type
    [1] "Community"

``` r

get_value <- function(record, field) {
  value <- record[[field]]
  if (is.null(value) || length(value) == 0) {
    return(NA_character_)
  }
  as.character(value[1])
}

fields <- c("primary_mode", "water_exposure", "year", "state", "illnesses")

outbreaks <- as.data.frame(
  setNames(
    lapply(fields, function(field) {
      vapply(waterborne, get_value, character(1), field = field)
    }),
    fields
  ),
  stringsAsFactors = FALSE
)

outbreaks$year <- as.numeric(outbreaks$year)
outbreaks$illnesses <- as.numeric(outbreaks$illnesses)

water_outbreaks <- subset(outbreaks, primary_mode == "Water")

dim(outbreaks)
```

    [1] 66713     5

``` r

dim(water_outbreaks)
```

    [1] 3106    5

``` r

table(water_outbreaks$water_exposure, useNA = "ifany")
```

                                                   Drinking water
                                                             1256
                         Drinking water;Other/Environmental water
                                                               11
                     Drinking water;Recreational water -- treated
                                                               14
                                Drinking water;Undetermined water
                                                                5
                                        Other/Environmental water
                                                              180
          Other/Environmental water;Recreational water -- treated
                                                                1
                                    Recreational water -- treated
                                                             1085
    Recreational water -- treated;Recreational water -- untreated
                                                                1
                                  Recreational water -- untreated
                                                              361
                                               Undetermined water
                                                              192 

``` r

colSums(is.na(water_outbreaks))
```

      primary_mode water_exposure           year          state      illnesses
                 0              0              0              0              0 

## Descriptive statistics and visualization

``` r

analysis_water <- subset(
  water_outbreaks,
  water_exposure %in% c(
    "Drinking water",
    "Recreational water -- treated"
  )
)

dim(analysis_water)
```

    [1] 2341    5

``` r

table(analysis_water$water_exposure)
```

                   Drinking water Recreational water -- treated
                             1256                          1085 

``` r

range(analysis_water$year)
```

    [1] 1971 2023

``` r

by(
  analysis_water$illnesses,
  analysis_water$water_exposure,
  summary
)
```

    analysis_water$water_exposure: Drinking water
        Min.  1st Qu.   Median     Mean  3rd Qu.     Max.
         2.0      3.0     14.0    467.2     60.0 403000.0
    ------------------------------------------------------------
    analysis_water$water_exposure: Recreational water -- treated
       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
        2.0     3.0     8.0    44.5    22.0  5697.0 

``` r

aggregate(
  illnesses ~ water_exposure,
  data = analysis_water,
  FUN = mean
)
```

                     water_exposure illnesses
    1                Drinking water 467.21338
    2 Recreational water -- treated  44.50323

``` r

library(ggplot2)

ggplot(
  analysis_water,
  aes(x = water_exposure, y = illnesses)
) +
  geom_boxplot(outlier.alpha = 0.3) +
  scale_y_log10() +
  labs(
    title = "Reported Illnesses per Waterborne Outbreak",
    x = "Water exposure",
    y = "Reported illnesses per outbreak (log scale)"
  ) +
  theme_minimal()
```

![](waterborne-analysis_files/figure-html/unnamed-chunk-2-1.png)

## Analysis and results

``` r

library(MASS)

analysis_water$water_exposure <- factor(
  analysis_water$water_exposure,
  levels = c("Drinking water", "Recreational water -- treated")
)

analysis_water$year_centered <- analysis_water$year - 2000

water_model <- glm.nb(
  illnesses ~ water_exposure + year_centered + state,
  data = analysis_water,
  control = glm.control(maxit = 100)
)

largest_outbreak <- analysis_water[
  which.max(analysis_water$illnesses),
  c("year", "state", "water_exposure", "illnesses")
]

water_without_largest <- analysis_water[
  -which.max(analysis_water$illnesses),
]

sensitivity_model <- glm.nb(
  illnesses ~ water_exposure + year_centered + state,
  data = water_without_largest,
  control = glm.control(maxit = 100)
)

model_result <- function(model) {
  term <- "water_exposureRecreational water -- treated"
  estimate <- coef(model)[term]
  se <- sqrt(diag(vcov(model)))[term]

  c(
    ratio = unname(exp(estimate)),
    lower = unname(exp(estimate - 1.96 * se)),
    upper = unname(exp(estimate + 1.96 * se))
  )
}

largest_outbreak
```

        year     state water_exposure illnesses
    872 1993 Wisconsin Drinking water    403000

``` r

round(
  rbind(
    All_outbreaks = model_result(water_model),
    Without_largest = model_result(sensitivity_model)
  ),
  3
)
```

                    ratio lower upper
    All_outbreaks   0.815 0.710 0.936
    Without_largest 0.926 0.814 1.054

``` r

water_model$converged
```

    [1] TRUE

``` r

sensitivity_model$converged
```

    [1] TRUE

## Discussion and limitations

The analysis included 2,341 reported outbreaks from 1971 through 2023:
1,256 classified as drinking water and 1,085 classified as treated
recreational water. The median number of reported illnesses per outbreak
was 14 for drinking water and 8 for treated recreational water.

In a negative binomial regression adjusting for year and state, the
estimated mean number of illnesses per outbreak for treated recreational
water was 0.815 times that for drinking water (95% confidence interval:
0.710 to 0.936). One drinking water outbreak in Wisconsin in 1993 had
403,000 reported illnesses. After excluding that outbreak, the estimated
ratio was 0.926 (95% confidence interval: 0.814 to 1.054). This
sensitivity analysis shows that the estimated comparison was affected by
the largest outbreak.

These findings describe reported outbreaks rather than the risk of
illness among everyone exposed to each type of water. Reporting and
detection may differ across locations, years, and exposure types. The
model accounts for year and state but does not include every factor that
could influence outbreak size. The observational data cannot establish
that the water exposure category caused the observed differences.
