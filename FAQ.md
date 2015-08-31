# Frequently Asked Questions

- [installation problems](Installation-problems)

- [How to install `breedR` manually](#manual-install)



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


[proxy]: http://example.com/"Title"
