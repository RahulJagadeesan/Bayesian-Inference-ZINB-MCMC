function logLik = log_likelihood_zi_negbinom(X, prms)
    % Parameters
    r = prms(1); % 
    p = prms(2); % 
    w = prms(3); % 

    % Validate parameters
    if r <= 0 || p <= 0 || p >= 1 || w < 0 || w > 1
        logLik = -Inf; % 
        return;
    end

   
    negbinPdf = @(x) nbinpdf(x, r, p); % 
    zeroInflatedPdf = @(x) w * (x == 0) + (1 - w) *negbinPdf(x);% %

    % Compute log-likelihood
    pdfValues = arrayfun(zeroInflatedPdf, X); % 
    logLik = sum(log(pdfValues)); % 
end
