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

    ##             y x
    ## 1          NA a
    ## 2  1.84733949 a
    ## 3  1.88099701 a
    ## 4  1.79422264 a
    ## 5 -1.08604910 a
    ## 6  0.01374712 a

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
    ## 1  1.9990198 <NA>
    ## 2  1.2190739    a
    ## 3  0.8364420 <NA>
    ## 4 -0.7173632    a
    ## 5  2.5392673 <NA>
    ## 6 -0.7170512    a

``` r
res <- remlf90(y ~ x, data = dat)
```

    ## Error in progsf90(mf, weights = weights, effects, opt = union("sol se", : 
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

    ##           y          x
    ## 1 2.7405874         NA
    ## 2 0.6417312 0.02827841
    ## 3 2.5254307         NA
    ## 4 2.3092262 0.92394814
    ## 5 2.3454655         NA
    ## 6 0.7300509 0.28072871

``` r
res <- remlf90(y ~ x, data = dat)
```

    ## Error in progsf90(mf, weights = weights, effects, opt = union("sol se", : 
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

    ##             y  blk
    ## 1 -0.22575498 <NA>
    ## 2 -0.01895685   10
    ## 3 -0.26013422   13
    ## 4  4.08649188   11
    ## 5 -0.08502311    9
    ## 6  3.91294040    7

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

    ## [1] 3.13637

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

    ##   self sire dam X.mu       X.x        BV      resid phenotype
    ## 1    1   NA  NA    1 0.7474343 0.5651512  0.4313506  12.49137
    ## 2    2   NA  NA    1 0.3975442 1.1371401 -1.8354782  10.09675
    ## 3    3   NA  NA    1 0.1607635 0.3269581 -0.2208411  10.42764
    ## 4    4   NA  NA    1 0.2672263 1.5618630  0.4989893  12.59530
    ## 5    5   NA  NA    1 0.1835175 0.4021490  1.3262882  12.09547
    ## 6    6   NA  NA    1 0.3868315 0.5513032  1.5980219  12.92299

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               genetic = list(model = 'add_animal',
                              pedigree = dat[, 1:3],
                              id    = 'self'),
               data = dat)

str(ranef(res)$genetic)
```

    ##  atomic [1:1020] 0.956 0.859 -0.192 1.241 0.415 ...
    ##  - attr(*, "se")= num [1:1020] 0.431 0.428 0.437 0.437 0.434 ...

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

    ##   X.mu       X.x Var1 Var2     spatial       resid phenotype
    ## 1    1 0.4035658   NA    3 -0.63418920 -2.20149011  7.971452
    ## 2    1 0.8883349    3    5 -2.25578557 -1.32942435  8.191460
    ## 3    1 0.2130366    3    1 -0.04474884  0.04348638 10.424811
    ## 4    1 0.8753493    2    5 -1.17605607  0.92722074 11.501863
    ## 5    1 0.9667775    8    5  1.06970713  0.37120038 13.374463
    ## 6    1 0.8662999    3    4 -0.99737964  0.36953201 11.104752

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               spatial = list(model = 'AR',
                              coord = dat[, c('Var1', 'Var2')],
                              rho   = c(0.2, 0.8)),
               data = dat)

sum(model.matrix(res)$spatial[1,])
```

    ## [1] 0
