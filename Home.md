# breedR: a statistical R package for genetic evaluation

Check this [presentation](http://www.slideshare.net/FacundoMuoz/slides-29251905) for a brief description of the package goals and modules.

We are currently in an [alpha](https://en.wikipedia.org/wiki/Development_stage#Alpha) stage of development (i.e. including new features), although we also have several features already available for [beta-testing](https://en.wikipedia.org/wiki/Development_stage#Beta).

Questions? see the [FAQ](wiki/FAQ)

[Installation problems](Installation-problems)?

### Getting started

The [Getting started](wiki/Getting-started) page provides simple guide to start using breedR for your own analyses.


### Current Features
- Single and multiple quantitative traits
- Handle pedigrees (check, recode, sort)
- Linear Mixed Models
- Additive genetic effects
- Spatial autocorrelation models
- Additive genetic competition model
- Permanent environmental competition model
- Simulation infrastructure
- Isotropic and anisotropic variograms of residuals
- Prediction of missing or hypothetical observations
- Real and simulated datasets and case-studies
- Reads [metagene](http://www.igv.fi.cnr.it/noveltree/) simulated datasets

More details:
* Check the latest additions in the [NEWS](https://github.com/famuvie/breedR/blob/master/NEWS) file
* Check the [available components and inference methods](wiki/Available-components-and-inference-methods)


### Future features
- Random-regression models (see the [UI specifications](doc/UI_spec_multitrait.pdf))
- Bayesian inference (Gibbs sampling)
- Genomic evaluation ([GS3](https://github.com/alegarra/gs3)): for the moment, see the R package [rgs3](https://github.com/INRA/rgs3)


### Testing scenarios

We will build up a collection of datasets that are representative of most common scenarios in breeding and forest genetics. We will conduct beta testing using these datasets.

The scenarios, datasets and beta-testers will be organized through the [Testing scenarios](wiki/Testing-scenarios) page.
