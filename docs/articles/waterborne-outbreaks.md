# Water Exposure and Reported Outbreak Size

## Research question

Among reported U.S. waterborne outbreaks in the course dataset, how does
the number of reported illnesses per outbreak differ between
drinking-water and treated recreational-water outbreaks?

## Data provenance and unit of analysis

The `waterborne` object is provided in this project’s course-template
package. It is a local snapshot of CDC’s [National Outbreak Reporting
System (NORS)
dataset](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data),
documented in the template as retrieved through the [CDC
API](https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json). We analyze
the packaged snapshot, not a live query, so these results remain
reproducible if CDC revises its dashboard. The snapshot contains 66713
outbreak records covering multiple transmission modes; its embedded
record timestamps and the CDC dataset metadata indicate data last
updated in December 2024. Each record is a reported outbreak, not an
individual illness. Reporting jurisdictions include states, territories,
and other categories; `state` is retained as supplied.

CDC describes NORS as a system through which public health agencies
report outbreaks. [CDC notes](https://www.cdc.gov/nors/data/index.html)
that reporting is voluntary and outbreaks are likely underreported.
Waterborne surveillance has existed since 1971; reporting practices and
systems have changed over time. Therefore this is a comparison of
**reported outbreak size**, not population incidence, infection
probability, or a comparison of the safety of drinking and recreational
water.

## Data preparation and descriptive statistics

The source is a list whose records can contain different fields. A
reusable function, `waterborne_table`, extracts the fields used here
into a rectangular data frame and preserves absent values as missing. We
keep records where `primary_mode` is exactly `Water`, and compare the
two exact, single-category values `Drinking water` and
`Recreational water -- treated`. Multiple or other exposure categories
and unknown exposures are excluded, not forced into either group. The
outcome `illnesses` is a count; negative, nonnumeric, missing, or
noninteger counts are excluded from the model rather than treated as
zero. Year and jurisdiction are included as prespecified adjustment
variables. This is the same strategy described in the proposal.

| step                                        | records |
|:--------------------------------------------|--------:|
| All transmission modes                      |   66713 |
| Water as primary mode                       |    3106 |
| One of the two exact exposure categories    |    2341 |
| Valid illness count, year, and jurisdiction |    2341 |

Selection of outbreak records for the main analysis. {.table
.caption-top}

The analysis includes **2341 outbreaks** from 1971 through 2023. Of the
3106 waterborne records, 0 have missing exposure; 765 are outside the
two exact categories, including missing, other, and multiple exposures.
Among the target exposure records, 0 were excluded for missing or
invalid model variables. These counts refer to records, not people.

| exposure                     | outbreaks | median_IQR      |  mean | maximum |
|:-----------------------------|----------:|:----------------|------:|--------:|
| Drinking water               |      1256 | 14.0 (3.0–60.0) | 467.2 |  403000 |
| Recreational water – treated |      1085 | 8.0 (3.0–22.0)  |  44.5 |    5697 |

Reported illnesses per outbreak. IQR is the 25th to 75th percentile.
{.table .caption-top}

``` r

set.seed(260)
ggplot(d, aes(exposure, illnesses, colour = exposure)) +
  geom_jitter(width = .18, height = 0, alpha = .18, size = .9) +
  scale_y_log10() + guides(colour = "none") +
  labs(x = NULL, y = "Reported illnesses per outbreak (log10 scale)") + theme_minimal() +
  theme(axis.text.x = element_text(angle = 12, hjust = 1))
```

![](waterborne-outbreaks_files/figure-html/fig-outbreak-size-1.png)

Figure 1: Reported illnesses per outbreak by water exposure. A log10
scale is used because the distribution is highly right-skewed; dots show
individual reported outbreaks.

``` r

ggplot(d, aes(year, fill = exposure)) + geom_histogram(binwidth = 5, boundary = 1970, position = "dodge") +
  labs(x = "Outbreak year (five-year intervals)", y = "Number of reported outbreaks", fill = "Exposure") + theme_minimal()
```

![](waterborne-outbreaks_files/figure-html/fig-time-1.png)

Figure 2: Counts of included outbreaks over time. Different reporting
and surveillance practices can affect these counts; no population
denominator is available.

## Analysis and findings

We fit a negative binomial regression for illness counts, with exposure
category, centered year (linear term), and jurisdiction indicators. It
accommodates overdispersion relative to a Poisson model. The exposure
coefficient is reported as a ratio of expected **reported illnesses per
outbreak**, comparing treated recreational water with drinking water,
holding the included year and jurisdiction terms fixed. The interval is
a model-based Wald 95% confidence interval; it relies on the negative
binomial variance and mean specifications and should be interpreted
cautiously.

| analysis                            | ratio_and_95_CI     |
|:------------------------------------|:--------------------|
| All eligible outbreaks              | 0.82 (0.71 to 0.94) |
| Excluding largest reported outbreak | 0.93 (0.81 to 1.05) |

Estimated ratio of expected reported illnesses: treated recreational
water versus drinking water. {.table .caption-top}

In the main model, the estimated ratio was **0.82 (0.71 to 0.94)**
(estimate and 95% confidence interval). The largest recorded outbreak
had 403,000 reported illnesses and occurred in Wisconsin in 1993.
Removing this one record changes the estimated ratio to 0.93 (0.81 to
1.05). This sensitivity illustrates that the mean-based comparison can
be strongly influenced by extreme outbreak sizes; neither result should
be interpreted as a causal effect.

## Limitations and next steps

Outbreak detection, investigation, reporting, and changes in
surveillance can differ by water exposure, location, and year. These
records do not provide a consistent count of people exposed, so they
cannot estimate risk per exposure or population rates. Pathogen,
setting, intervention, and investigation intensity may differ between
categories and remain unadjusted. Location and year adjustment cannot
remove all confounding; a linear year effect may oversimplify long-term
changes. Illness counts are often highly skewed, and even the negative
binomial model may not describe the tail adequately. Missing or excluded
exposures can introduce selection bias. Future work should examine
reporting completeness, explore flexible time trends, confirm the large
outbreak against original reporting documentation, and compare robust
summaries or stratified results.
