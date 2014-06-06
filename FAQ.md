# Frequently Asked Questions

- [`install_github` gives error: `couldn't connect to host`](#proxy)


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

[proxy]: http://example.com/"Title"
