#!/usr/bin/Rscript
library(rmarkdown)

## Preprocessing

## Overview
render('Overview.Rmd',
       output_format = c('md_document', 'pdf_document'))

## GCAs and SCAs
render('General-and-Specific-Combining-Abilities.Rmd',
       output_format = c('md_document'))
