-   [Missing response](#missing-response)
-   [Missing value for a fixed effect](#missing-value-for-a-fixed-effect)
-   [Missing value for a random effect](#missing-value-for-a-random-effect)
-   [Missing values in genetic effects](#missing-values-in-genetic-effects)
-   [Missing values in coordinates of spatial effects](#missing-values-in-coordinates-of-spatial-effects)

The handling of missing values (i.e. `NA`) depends on *where* they are.

Missing response
----------------

It is perfectly valid to have missing vaules in the dependent variable. There is no need of removing those individuals from the dataset. Furthermore, including them will yield \[predictions\](<https://github.com/famuvie/breedR/wiki/Overview#prediction> for their phenotype, based on the predictive variables.

``` r
library(breedR)

N <- 1e3
x <- rep(1:4, each = N/4)
dat <- data.frame(y = x + rnorm(N),
                  x = factor(letters[x]))
dat$y[1] <- NA
head(dat)
```

    ##            y x
    ## 1         NA a
    ## 2 -0.4353729 a
    ## 3  0.7163737 a
    ## 4  2.5747497 a
    ## 5  0.3462407 a
    ## 6 -0.1408092 a

``` r
res <- remlf90(y ~ x, data = dat)

## The predicted phenotype for y[1] is the estimated effect
## of the corresponding level of x
fitted(res)[1] == fixef(res)$x['a', 'value']
```

    ##    1 
    ## TRUE

Missing value for a fixed effect
--------------------------------

This is not allowed, as it would yield an underdetermined system of equations. `breedR` issues a warning if missing values are detected.

``` r
N <- 1e3
x <- rep(1:4, each = N/4)
dat <- data.frame(y = x + rnorm(N),
                  x = factor(letters[x]))
dat$x[c(1, 3, 5)] <- NA
head(dat)
```

    ##            y    x
    ## 1  2.6482973 <NA>
    ## 2  0.4062515    a
    ## 3  2.5960302 <NA>
    ## 4  3.6319398    a
    ## 5 -0.5391884 <NA>
    ## 6 -0.1504242    a

``` r
res <- remlf90(y ~ x, data = dat)
```

    ## Error in progsf90(mf, effects, opt = union("sol se", progsf90.options), : 
    ## Missing values in covariates are not allowed
    ## check individuals: 1, 3, 5

Idem for a regression variable.

``` r
N <- 1e3
x <- runif(N)
dat <- data.frame(y = 1 + 2*x + rnorm(N),
                  x = x)
dat$x[c(1, 3, 5)] <- NA
head(dat)
```

    ##          y         x
    ## 1 1.715298        NA
    ## 2 1.787441 0.8408736
    ## 3 1.322091        NA
    ## 4 2.952345 0.4144275
    ## 5 1.136397        NA
    ## 6 2.330324 0.1986426

``` r
res <- remlf90(y ~ x, data = dat)
```

    ## Error in progsf90(mf, effects, opt = union("sol se", progsf90.options), : 
    ## Missing values in covariates are not allowed
    ## check individuals: 1, 3, 5

Missing value for a random effect
---------------------------------

These **are** allowed. The incidence matrix will have a row of zeros for the corresponding individual.

``` r
N <- 1e3
N.blk <- 20
blk.effects <- rnorm(N.blk, sd = 2)
blk.idx <- sample(seq_len(N.blk), N, replace = TRUE)
dat <- data.frame(y = 1 + blk.effects[blk.idx] + rnorm(N),
                  blk = factor(blk.idx))
dat$blk[1] <- NA
head(dat)
```

    ##           y  blk
    ## 1 -2.801809 <NA>
    ## 2  2.786537   11
    ## 3  1.167042    2
    ## 4  1.656977   10
    ## 5  1.985405    6
    ## 6  1.134888    2

``` r
res <- remlf90(y ~ 1, random = ~ blk, data = dat)

sum(model.matrix(res)$blk[1,])
```

    ## [1] 0

As a consequence, the predicted phenotype will be based on the remaining available effects. In this case, the global mean.

``` r
fitted(res)[1] == fixef(res)$Intercept[1, 'value']
```

    ##    1 
    ## TRUE

The spatial block effect is another way of writing the previous experiment. So it works in the same way.

``` r
coord <- expand.grid(row = 1:20, col = 1:50)
res <- remlf90(y ~ 1,
               spatial = list(model = 'blocks',
                              coord = coord,
                              id    = 'blk'), 
               data = dat)

c(sum(model.matrix(res)$spatial[1,]) == 0,
fitted(res)[1] == fixef(res)$Intercept[1, 'value'])
```

    ##         1 
    ## TRUE TRUE

However, the empirical residuals of the individuals with missing values of the random effects will have an increased variance. We can show that by replicating the previous experiment and computing the variance of the residual for the first observation.

``` r
resid_sample <- replicate(1e3, sample_first_residual())
var(resid_sample)
```

    ## [1] 3.228761

This can be important when fitting several random effects. See below.

Missing values in genetic effects
---------------------------------

For an additive genetic effect, the relationship between individuals is given in the pedigree. It is legitimate not knowing the relatives for some individual. This is what happens with founders, for example.

Use `NA` for unknown relatives. If both are unknown (e.g. founders), the genetic effect (Breeding Value) will be predicted based on its phenotype, the other effects, and the estimated heritability.

``` r
dat <- breedR.sample.phenotype(
  fixed = c(mu = 10, x = 2),
  genetic = list(model    = 'add_animal',
                 Nparents = c(10, 10),
                 sigma2_a = 2,
                 check.factorial = FALSE),
  N = 1e3)
head(dat)
```

    ##   self sire dam X.mu       X.x         BV       resid phenotype
    ## 1    1   NA  NA    1 0.3405111 -1.4363507 -0.34030985  8.904362
    ## 2    2   NA  NA    1 0.1337893 -3.1749255  0.93665181  8.029305
    ## 3    3   NA  NA    1 0.9303454  1.4253176  0.60397906 13.889988
    ## 4    4   NA  NA    1 0.4008013  0.8579932  1.18015975 12.839756
    ## 5    5   NA  NA    1 0.9928482 -1.8739538  0.07242984 10.184172
    ## 6    6   NA  NA    1 0.5222004 -0.2950935 -0.48776459 10.261543

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               genetic = list(model = 'add_animal',
                              pedigree = dat[, 1:3],
                              id    = 'self'),
               data = dat)

str(ranef(res)$genetic)
```

    ##  atomic [1:1020] -0.511 -2.163 2.366 1.979 -1.593 ...
    ##  - attr(*, "se")= num [1:1020] 0.456 0.461 0.461 0.455 0.45 ...

**Important issue** Having random effects with missing values in **combination** with genetic models, can yield spurious predictions of Breeding Values. This is due to the higher variability of the residual term, for the individuals with missing values in random effects.

Missing values in coordinates of spatial effects
------------------------------------------------

Are allowed. Just like in any other random effect. For those cases, the spatial component will not participate in the prediction.

``` r
dat <- breedR.sample.phenotype(
  fixed = c(mu = 10, x = 2),
  spatial = list(model     = 'AR',
                 grid.size = c(10, 5),
                 rho       = c(.2, .8),
                 sigma2_s  = 1)
)
dat$Var1[1] <- NA
head(dat)
```

    ##   X.mu       X.x Var1 Var2     spatial      resid phenotype
    ## 1    1 0.5768513   NA    1 -1.48152719  1.3641072 11.036283
    ## 2    1 0.1854528   10    4  1.34858276 -0.6183854 11.101103
    ## 3    1 0.2302230    1    2  0.03217573 -1.1581239  9.334498
    ## 4    1 0.9626907    9    2 -0.17702476  0.6278469 12.376203
    ## 5    1 0.2666601    8    4  0.61358657 -1.3412689  9.805638
    ## 6    1 0.1597500    3    2 -0.06981555 -0.4456910  9.803994

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               spatial = list(model = 'AR',
                              coord = dat[, c('Var1', 'Var2')],
                              rho   = c(0.2, 0.8)),
               data = dat)

sum(model.matrix(res)$spatial[1,])
```

    ## [1] 0
