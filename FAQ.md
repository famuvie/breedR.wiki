# Frequently Asked Questions

- [installation problems](Installation-problems)

- [How to install `breedR` manually](#manual-install)

- [Reported S.E. of variance component are different than those from `lme4`](#lme4SE)


### <a name='manual-install'></a> How to install `breedR` manually

``` r
## Where to install the packages
dest.dir <- .libPaths()[1]

## Download breedR source
## (linux or MAC, use `method = 'libcurl'`)
fn <- file.path(dest.dir, 'breedR-master.zip')
download.file('https://github.com/famuvie/breedR/archive/master.zip'
               #, method = 'libcurl'
               ,fn)
unzip(fn, exdir = dest.dir)

## Install dependencies (and their subsequent deps) in the selected destination
pkg.nms <- c("assertthat", "BH", "bitops", "caTools", "colorspace", "crayon", 
"DBI", "dichromat", "digest", "doParallel", "dplyr", "evaluate", 
"fields", "foreach", "formatR", "GGally", "ggplot2", "gtable", 
"HaploSim", "highr", "htmltools", "INLA", "iterators", "knitr", 
"labeling", "lazyeval", "lme4", "magrittr", "maps", "markdown", 
"memoise", "mime", "minqa", "munsell", "nloptr", "pedigree", 
"pedigreemm", "plyr", "proto", "R6", "RColorBrewer", "Rcpp", 
"RcppEigen", "reshape", "reshape2", "rmarkdown", "scales", "sp", 
"spam", "stringi", "stringr", "testthat", "tidyr", "yaml")

install.packages(pkg.nms, lib = dest.dir)

## Install from source in the selected destination
install.packages(file.path(dest.dir, 'breedR-master'),
                 repos = NULL, type = 'source', lib = dest.dir)
```



### <a name='lme4SE'></a> S.E. of variance component are different than those from `lme4`

- The standard deviations given by `lme4::lmer()` **are not** the standard
errors of the variance estimates, but simply their square root.

- The authors of `lme4` have **chosen** not to report standard errors for variance
estimates, since they are often rough and misleading approximations. Literally
([Bates 2010, p. 19](#bates10)):

        In most cases summarizing the precision of a variance component estimate by
        giving an approximate standard error is woefully inadequate.

- Instead, they provide alternative and more reliable methods for assessing the
variability of the parameter estimates ([Bates 2010, Section 1.5](#bates10))

- Lacking this functionality, `breedR::remlf90()` with `method = 'ai'` yields
the standard errors estimated from the average-information matrix. Take these
results with care.


## References

- <a name='bates10'></a> **Bates, Douglas M (2010)**. lme4: Mixed-effects modeling
with R. [Chapter drafts](http://lme4.r-forge.r-project.org/lMMwR/lrgprt.pdf).
