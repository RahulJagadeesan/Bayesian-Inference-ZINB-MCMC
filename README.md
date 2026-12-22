# Bayesian Inference of Bacterial Transcriptional Bursting

## Research Background

Transcription in bacteria often occurs in bursts, generating
cell-to-cell variability in mRNA abundance.

This project implements a Bayesian inference framework to estimate
transcriptional burst size, burst frequency and repression from
single-cell mRNA copy-number distributions.

The computational approach is associated with our research on
transcriptional attenuation and stochastic gene expression in
Escherichia coli and Bacillus subtilis, published in Science
Advances (2026).

## Associated Publication

Moradian, S., Ali, N., Jagadeesan, R., Behrends, V.,
Ribeiro, A. S., and Engl, C. (2026).

Premature transcription termination modulates stochastic
gene expression in bacteria.

Science Advances, 12(20), eaed0831.

https://doi.org/10.1126/sciadv.aed0831

## Statistical Model

A zero-inflated negative binomial distribution is used to
describe single-cell mRNA abundance.

| Parameter | Interpretation |
|---|---|
| r | Effective burst frequency relative to mRNA degradation |
| p | Negative binomial probability parameter |
| w | Transcriptional repression (zero-inflation probability) |
| K | Mean burst size, calculated as (1-p)/p |

## Computational Methodology

- Zero-inflated negative binomial log-likelihood
- Bayesian parameter estimation
- Gaussian proposal-based Metropolis MCMC sampling
- Half-normal prior for r
- Uniform priors for p and w
- Burn-in and thinning of posterior samples
- Kernel density estimation
- Marginal maximum a posteriori (MAP) estimation
- MAP-centered credible interval estimation
- Posterior visualization using violin plots

## Example Analysis

The example workflow estimates posterior distributions for
r, p, w and K from biological count data.

| Setting | Value |
|---|---|
| MCMC chain length | 50,000 |
| Burn-in | 10,000 |
| Thinning interval | 100 |
| Credible interval probability | 95% |
| Random seed | 0 |

These settings correspond to the example implementation in
this repository.

## Requirements

- MATLAB
- Statistics and Machine Learning Toolbox
- Violinplot-Matlab by Bastian Bechtold
  (https://github.com/bastibe/Violinplot-Matlab)

## Usage

Place the input CSV file containing single-cell count data
in the project directory.

The default input filename is PspF_High.csv.

Add the Violinplot-Matlab library to the MATLAB path and run:

    All_Analysis

The analysis generates posterior distributions, MAP estimates,
credible intervals and an Excel results table.

Use scaleProp=false for symmetric proposal sampling.

## Author

Rahul Jagadeesan
