#!/usr/bin/Rscript
library(rmarkdown)

## Preprocessing

## Overview
render('vignettes/Overview.Rmd',
       output_format = c('md_document', 'pdf_document'), clean = FALSE)

## GCAs and SCAs
render('vignettes/General-and-Specific-Combining-Abilities.Rmd',
       output_format = c('md_document'))
