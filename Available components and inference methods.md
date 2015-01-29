### Spatial models

**Kronecker product of first-order autoregressive models in rows and columns (AR1 x AR1 )** `model = 'AR'`

(Dutkowski et al., 2002)

**Tensor product of B-splines** `model = 'splines'`

(Cappa and Cantet, 2007)


### Inference methods

**Expectation-Maximization (EM) REML**
`method = 'em'`

* More robust (with some [risks](http://nce.ads.uga.edu/wiki/doku.php?id=readme.reml#does_remlf90_always_converge))

**Average-Information (AI) REML**
`method = 'ai'`

* Faster
* Returns the Standard Errors of the variance estimates
* Returns the covariance matrix,
* Allows the computation of the standard error of the heritability estimate, via delta method (not implemented yet, but manually feasible).
* Makes an approximation of normality of Fisher Information matrix. For small data sets or in the limits of the boundary space, this approximation fails. Then EM is a safer procedure.


### Tips

* AI-REML don't mix well with the B-splines spatial model. Use EM-REML instead

### References
**E Cappa and R Cantet (2007)** Bayesian estimation of a surface to account for a spatial trend using penalized splines in an individual-tree mixed model. [_Canadian Journal of Forest Research_, **37**(12): 2677-2688](http://dx.doi.org/10.1139/x07-116)

**G W Dutkowski, J Costa e Silva, A R Gilmour, G A López (2002)** Spatial analysis methods for forest genetic trials. [_Canadian Journal of Forest Research_, **32**(12):2201-2214](http://dx.doi.org/10.1139/x02-111)