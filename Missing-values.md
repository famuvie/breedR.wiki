-   [Missing response](#missing-response)
-   [Missing value for a fixed effect](#missing-value-for-a-fixed-effect)
-   [Missing value for a random effect](#missing-value-for-a-random-effect)
-   [Missing values in genetic effects](#missing-values-in-genetic-effects)
-   [Missing values in coordinates of spatial effects](#missing-values-in-coordinates-of-spatial-effects)

The handling of missing values (i.e. `NA`) depends on *where* they are.

Missing response
----------------

It is perfectly valid to have missing vaules in the dependent variable. There is no need of removing those individuals from the dataset. Furthermore, including them will yield [predictions](https://github.com/famuvie/breedR/wiki/Overview#prediction) for their phenotype, based on the predictive variables.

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
    ## 2  1.3659562 a
    ## 3 -0.2007005 a
    ## 4  2.4907041 a
    ## 5  1.8651416 a
    ## 6  0.2046212 a

``` r
res <- remlf90(y ~ x, data = dat)

## The predicted phenotype for y[1] is the estimated effect
## of the corresponding level of x
fitted(res)[1] == fixef(res)$x['a']
```

    ##    1 
    ## TRUE

Missing value for a fixed effect
--------------------------------

This is not allowed, as it would yield an underdetermined system of equations. `breedR` issues an error if missing values are detected.

``` r
N <- 1e3
x <- rep(1:4, each = N/4)
dat <- data.frame(y = x + rnorm(N),
                  x = factor(letters[x]))
dat$x[c(1, 3, 5)] <- NA
head(dat)
```

    ##            y    x
    ## 1  0.6819719 <NA>
    ## 2  0.9295647    a
    ## 3  0.2022623 <NA>
    ## 4  0.6408156    a
    ## 5  0.9416540 <NA>
    ## 6 -0.2733551    a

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

    ##            y         x
    ## 1  2.9595615        NA
    ## 2  0.7905105 0.6627091
    ## 3  4.1045963        NA
    ## 4  3.4347916 0.9649933
    ## 5 -1.0284857        NA
    ## 6  2.2688294 0.5862379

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

    ##            y  blk
    ## 1 -0.8654396 <NA>
    ## 2 -2.0564114    6
    ## 3  0.5952339   13
    ## 4 -0.2811092    3
    ## 5 -1.7871147   15
    ## 6 -0.9411009    1

``` r
res <- remlf90(y ~ 1, random = ~ blk, data = dat)

sum(model.matrix(res)$blk[1,])
```

    ## [1] 0

As a consequence, the predicted phenotype will be based on the remaining available effects. In this case, the global mean.

``` r
fitted(res)[1] == fixef(res)$Intercept[1]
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
fitted(res)[1] == fixef(res)$Intercept[1])
```

    ##         1 
    ## TRUE TRUE

However, the empirical residuals of the individuals with missing values of the random effects will have an increased variance. We can show that by replicating the previous experiment and computing the variance of the residual for the first observation.

``` r
resid_sample <- replicate(1e2, sample_first_residual())
var(resid_sample)
```

    ## [1] 2.880874

This can be important when fitting several random effects. See below.

Missing values in genetic effects
---------------------------------

For an additive genetic effect, the relationship between individuals is given in
the pedigree. It is legitimate not knowing the relatives for some individual.
This is what happens with founders, for example.

Use `NA` for unknown relatives. If both are unknown (e.g. founders), the genetic
effect (Breeding Value) will be predicted based on its phenotype, the other
effects, and the estimated heritability.

Note, however, that if there are many missing relationships the genetic variance
(and the heritability) can be underestimated (see this [toy
example](https://github.com/famuvie/breedR/issues/96)) since they will be
treated as founders.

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

    ##   self sire dam X.mu         X.x          BV      resid phenotype
    ## 1    1   NA  NA    1 0.805577340 -1.27761138 -1.0653130  9.268230
    ## 2    2   NA  NA    1 0.196255313 -1.39289150 -0.5567525  8.442867
    ## 3    3   NA  NA    1 0.042430018  0.32934806 -1.6235362  8.790672
    ## 4    4   NA  NA    1 0.717280720  2.75253296 -0.7898687 13.397226
    ## 5    5   NA  NA    1 0.205027404  0.03371948 -1.2342589  9.209515
    ## 6    6   NA  NA    1 0.003756753 -1.83745138  1.0876953  9.257757

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               genetic = list(model = 'add_animal',
                              pedigree = dat[, 1:3],
                              id    = 'self'),
               data = dat)

str(ranef(res)$genetic)
```

    ##  atomic [1:1020] -1.3739 -0.9841 -0.0708 2.4706 0.2474 ...
    ##  - attr(*, "se")= Named num [1:1020] 0.48 0.471 0.49 0.476 0.486 ...
    ##   ..- attr(*, "names")= chr [1:1020] "3" "4" "5" "6" ...

**Important issue** Having random effects with missing values in **combination**
with genetic models, can yield spurious predictions of Breeding Values. This is
due to the higher variability of the residual term, for the individuals with
missing values in random effects.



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

    ##   X.mu       X.x Var1 Var2      spatial      resid phenotype
    ## 1    1 0.6338147   NA    2 -1.686467037 -1.8377523  7.743410
    ## 2    1 0.8827253    6    1 -0.361659987 -0.9051862 10.498604
    ## 3    1 0.3238274    3    4 -0.739135255 -0.5556912  9.352828
    ## 4    1 0.7892305    5    5 -1.410719369  0.2267213 10.394463
    ## 5    1 0.2519412    3    3 -0.921131108  0.7668383 10.349590
    ## 6    1 0.8336139    2    2 -0.007591199 -0.1675591 11.492078

``` r
res <- remlf90(phenotype ~ 1 + X.x,
               spatial = list(model = 'AR',
                              coord = dat[, c('Var1', 'Var2')],
                              rho   = c(0.2, 0.8)),
               data = dat)

sum(model.matrix(res)$spatial[1,])
```

    ## [1] 0
