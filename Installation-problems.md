# Installation issues

- [`install_github` gives error: `couldn't connect to host`](#proxy)

- [I don't have permissions to install packages on my computer](#permissions)



### <a name='proxy'></a> `install_github` gives error `couldn't connect to host`

Most likely you are using a proxy to connect to Internet.

**If you know your proxy settings**
```
install.packages('httr')
library(httr)
set_config(use_proxy("64.251.21.73", 8080)) # substitute with your own proxy settings
install_github('breedR', 'famuvie')
```

**If you don't know your proxy settings**
- Download `breedR` in a [zip file](https://github.com/famuvie/breedR/archive/master.zip)
- Uncompress the file in a temporary directory
- Install the package: `devtools::install('temp_dir/breedR-master')`



### <a name='permissions'></a> I don't have permissions to install packages on my computer

- You can install packages wherever you have permission using the `lib` argument of
`install.packages`
- For example, you usually can write within your `HOME` directory

``` r
## Somwhere where I have write permission
dest.dir <- file.path(Sys.getenv('HOME'), 'lib')
dir.create(dest.dir)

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
