# finalproject

This BST260 project uses two course-approved public health datasets to
examine BMI and blood pressure in adults aged 40 and older, and reported
outbreak size for drinking-water and treated recreational-water
exposures.

- [Read the BMI and systolic blood pressure
  analysis](https://hongyuli0421.github.io/finalproject/articles/nhanes-bmi-blood-pressure.html).
- [Read the waterborne outbreak
  analysis](https://hongyuli0421.github.io/finalproject/articles/waterborne-outbreaks.html).
- [Read the original project
  proposal](https://hongyuli0421.github.io/finalproject/articles/proposal.html).

The NHANES analysis uses an educational resample rather than a research
database. The CDC analysis describes reported outbreaks and does not
estimate infection risk. Both reports document data sources, cleaning,
descriptive statistics, methods, findings, and limitations.

The source files are in `vignettes/`; the reproducible website is built
with
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
Required analysis packages are listed in `DESCRIPTION`. The waterborne
snapshot is supplied with this package; the NHANES dataset is available
from the `NHANES` R package.
