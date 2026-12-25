# _CougarStats_: An R Shiny App for Statistical Data Analysis

## Overview

<img align="right" src="https://github.com/ashokkrish/CougarStats/blob/master/www/CougarStats.png" alt="rank" width="200" style="margin-top: 20px" />

**CougarStats** is an open-source platform-independent browser-based interface for statistical data analysis.

You can use the app on our website: <https://www.cougarstats.ca/>

or using our backup on Shinyapps.io server by clicking <https://cougarstats.shinyapps.io/CougarStats/>

The name _CougarStats_ is inspired by Mount Royal University's athletics mascot, the cougar, symbolizing strength and agility, and by the app's focus on statistics.

<!-- Alternatively you can send a pull request to download all the files in this repository and run the app by loading `global.R`, `ui.R`, and `server.R` and clicking `Run App`. Note that the ``CougarStats`` project is not on CRAN, just on github.

### Deployment notes

- Production runs on IONOS VPS+ with 4 shared vCPU and 8 GB RAM. 
- The base image is pinned to the tested R version (`rocker/shiny:4.6.1`). Change it deliberately when upgrading R.   -->

## Key features

- Calculate the descriptive statistics (ex. mean, median, mode, quartiles, IQR, standard deviation, check for potential outliers etc.)
- Construct a Boxplot, Histogram, Bar Graph and Scatterplot
- Calculate the marginal, joint, union, and conditional probabilities for a contingency table 
- Calculate exact and cumulative probabilities for Binomial, Poisson, Hypergeometric and Negative Binomial distributions
- Calculate cumulative probability and quantiles for Normal distribution
- Calculate cumulative probability and quantiles for Student's t distribution
- Sample size estimation
- Confidence interval and Hypothesis test for
    - one population mean
    - difference between two population means (independent samples)
    - population mean difference of paired populations (dependent samples)
    - one population standard deviation
    - one population proportion
    - difference between two population proportions
    - ratio of two population variances
- Wilcoxon rank sum test (or the Mann-Whitney U test)
- Wilcoxon signed rank test (dependent samples)
- One-Way Analysis of Variance (ANOVA)
- Kruskal-Wallis Test
- Chi-Square test of independence
- Fisher's Exact Test
- Simple Linear Regression and Correlation Analysis
     - Pearson's correlation coefficient
     - Spearman's rank correlation coefficient
     - Kendall's tau
- Polynomial Regression
- Multiple Linear Regression
- Binary Logistic Regression
- Machine Learning
     - Principal Component Analysis
     - k-Nearest Neighbors
     - Linear Discriminant Analysis
     - Decision Trees (CART)
     - Random Forest
     - Gradient Boosting (XGBoost)

## Who is _CougarStats_ for?

- Students enrolled in an introductory/intermediate statistics class
- Instructors wanting to use an open-source tool in their labs

## Developers
### Project supervisor
- [Ashok Krishnamurthy Ph.D.,](https://github.com/ashokkrish), Associate Professor, Mount Royal University: Template and model designer, copyright holder. See the [faculty biography page of Prof. Krishnamurthy](https://www.mtroyal.ca/ProgramsCourses/FacultiesSchoolsCentres/ScienceTechnology/Departments/MathematicsComputing/Faculty/akrishnamurthy.htm).

### Current project members
- [Jacie Bennett](https://github.com/jacie-b): Senior Developer
- Kai Agoto: Senior Developer

### Citation
- Krishnamurthy, A., et al. (2027). _CougarStats_: An R Shiny app for statistical data analysis [Web application]. https://www.cougarstats.ca/

<!-- ## Acknowledgements
| Funding Agency / Coursework | Recipient | Date(s) |
|--------|--------|--------|
| Alberta Innovates Summer Research Studentships | Kai Agoto | May 2026 through August 2026 |
| Faculty of Science and Technology (FST) Student Research Award | Murad Ahmed | May 2026 through August 2026 |
| MATH 4199: Directed Readings | Maryam Abou El Nasr | January through April 2026 |
| Alberta Innovates Summer Research Studentships | Darren Law Yan Lun | May 2025 through August 2025 |
| Faculty of Science and Technology (FST) Student Research Award | Jacie Bennett | May 2025 through August 2025 |
| Faculty of Science and Technology (FST) Student Research Award | Diana Vi | May 2025 through August 2025 |
| Provost's Teaching and Learning Enhancement Grant (TLEG) | Samantha Brian | January 2025 through May 2025 |
| Provost's Teaching and Learning Enhancement Grant (TLEG) | Bryce Carson | November 2024 through January 2025 |
| Provost's Teaching and Learning Enhancement Grant (TLEG) | Michael Myer | September 2023 through April 2024 |
| Faculty of Science and Technology (FST) Student Research Award | Michael Myer | June through August 2023 |
| COMP 5690: Senior Computer Science Project | Crystal Wai | September through December 2022 |    -->
