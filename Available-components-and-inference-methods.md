### Spatial models

**Kronecker product of first-order autoregressive models in rows and columns (AR1 x AR1 )**
`model = 'AR'`

**Tensor product of B-splines**
`model = 'splines'`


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


### Tips

* AI-REML don't mix well with the B-splines spatial model. Use EM-REML instead