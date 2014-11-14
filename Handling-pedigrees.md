



## What is a _pedigree_ 

- A 3-column `data.frame` or `matrix` with the codes for each individual and its parents

- A **family** effect is easily translated into a pedigree:
    - use the **family code** as the identification of a fictitious **mother**
    - use `0` or `NA` as codes for the **unknown fathers**
    
- A pedigree sintetizes **any kind of (genetic) relationship** between individuals from one or more generations


| self| dad| mum|
|----:|---:|---:|
|   69|   0|  64|
|   70|   0|  41|
|   71|   0|  56|
|   72|   0|  55|
|   73|   0|  22|
|   74|   0|  50|


## Checking pedigrees 

- For computational reasons, the pedigree needs to meet certain conditions:
    - Completness: all the individuals (also parents) must have an entry
        - with possibly unknown parents (code `0` or `NA`)
    - The offspring must follow the parents 
    - The codes must be sorted increasingly
    - The codes must be consecutive

- So, not every 3-column `data.frame` or `matrix` with codes is a proper pedigree:


```r
set.seed(123); n.ped <- 5
ped.nightmare <- matrix(sample(30, n.ped*3), n.ped, 3,
                        dimnames = list(NULL, c('self', 'sire', 'dam')))
check_pedigree(ped.nightmare)
```

```
##          full_ped     offsp_follows      codes_sorted codes_consecutive 
##             FALSE             FALSE             FALSE             FALSE
```


## Building pedigrees

- **breedR** implements a _pedigree constructor_ that completes, sorts and recodes as necessary

- The resulting object, of class `pedigree` is guranteed to meet the conditions


```r
ped.fix <- build_pedigree(1:3, data = ped.nightmare)
```

```
## Warning in build_pedigree(1:3, data = ped.nightmare): The pedigree has
## been recoded. Check attr(ped, 'map').
```

```r
check_pedigree(ped.fix)
```

```
##          full_ped     offsp_follows      codes_sorted codes_consecutive 
##              TRUE              TRUE              TRUE              TRUE
```

```r
attr(ped.fix, 'map')  # map from old to new codes
```

```
##  [1] NA  1 NA NA NA NA NA NA  3  4 NA  7  8 NA NA NA NA NA NA  2  5  6 10
## [24] 13 15 14 11 NA 12  9
```


| self| sire| dam|
|----:|----:|---:|
|    9|    2|  20|
|   23|   13|  30|
|   12|   21|  22|
|   24|   27|  29|
|   25|   10|  26|



| self| sire| dam|
|----:|----:|---:|
|    1|   NA|  NA|
|    2|   NA|  NA|
|    3|    1|   2|
|    4|   NA|  NA|
|    5|   NA|  NA|
|    6|   NA|  NA|
|    7|    5|   6|
|    8|   NA|  NA|
|    9|   NA|  NA|
|   10|    8|   9|
|   11|   NA|  NA|
|   12|   NA|  NA|
|   13|   11|  12|
|   14|   NA|  NA|
|   15|    4|  14|


## Using a pedigree in an additive genetic effect

- just include your original pedigree information and let **breedR** fix it for you


```r
test.dat <- data.frame(ped.nightmare, y = rnorm(n.ped))
res.raw <- remlf90(fixed   = y ~ 1,
                   genetic = list(model = 'add_animal',
                                  pedigree = ped.nightmare,
                                # pedigree = test.dat[, 1:3],  # same thing
                                  var.ini = 1,
                                  id = 'self'),
                   var.ini = list(resid = 1),
                   data    = test.dat)
```

```
## Warning in build_pedigree(1:3, data = genetic$pedigree): The pedigree has
## been recoded. Check attr(ped, 'map').
```

```r
## pedigree has been recoded!
nrow(ranef(res.raw)$genetic)
```

```
## [1] 15
```

```r
## The pedigree used in the model matches the one manually built
identical(ped.fix, get_pedigree(res.raw))
```

```
## [1] TRUE
```


## Recovering Breeding Values in the original coding

```r
## PBVs of the observed individuals
# original -> final codes
map <- attr(get_pedigree(res.raw), 'map') 
recoded.self <- map[test.dat$self]
PBVs <- ranef(res.raw)$genetic[recoded.self, ]
rownames(PBVs) <- test.dat$self
## Note: this is planned to be 
## automatically obtained with
## ranef(res.raw, type = 'fit')
```


|   |      value|     s.e.|
|:--|----------:|--------:|
|9  |  0.2127157| 0.886145|
|23 | -1.2911972| 0.886145|
|12 |  0.4175305| 0.886145|
|24 | -0.1756556| 0.886145|
|25 |  0.8366066| 0.886145|

