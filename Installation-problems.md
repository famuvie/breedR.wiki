# Installation issues

- [`install_github` gives error: `couldn't connect to host`](#proxy)

- [I don't have permissions to install packages on my computer](#permissions)

- [I can't/don't-want-to install `devtools`](#devtools)



### <a name='proxy'></a> `install_github` gives error `couldn't connect to host`

Most likely you are using a proxy to connect to Internet.

**If you know your proxy settings**
``` r
install.packages('httr')
library(httr)
set_config(use_proxy("64.251.21.73", 8080)) # substitute with your own proxy settings
devtools::install_github('famuvie/breedR')
```

**If you don't know your proxy settings**
- Run the script in [How to install `breedR` manually](FAQ#manual-install).



### <a name='permissions'></a> I don't have permissions to install packages on my computer

- You can install packages wherever you have permission using the `lib` argument
of `install.packages`

- For example, you usually can write within your `HOME` directory

- Follow the script in [How to install `breedR` manually](FAQ#manual-install)
using an accesible destination directory instead of the one defined there (i.e.
replace the first two lines by the following code)

``` r
## Somwhere where I have write permission
dest.dir <- file.path(Sys.getenv('HOME'), 'lib')
dir.create(dest.dir)
```


### <a name='devtools'></a> I can't/don't-want-to install `devtools`

- If your current `R` version is a bit old and you have reasons to not upgrade
or simply because you don't want to install the many dependencies of `devtools`
you may prefere to install `breedR` without resorting to `devtools`

- `devtools` is not required at all to use `breedR`. Is only a convenient way of
installing `breedR` and its dependencies.

- Run the script in [How to install `breedR` manually](FAQ#manual-install).
