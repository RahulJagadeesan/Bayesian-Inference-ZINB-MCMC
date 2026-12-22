function [chainRed,acc] = mcmc_metropolis(x0, data, Lchain, varargin)
    % Parse optional parameters
    p = inputParser;
    addParameter(p, 'propStd', 0.1);
    addParameter(p, 'step', 500);
    addParameter(p, 'burn', 500);
    addParameter(p, 'printFreq', 10000);
    addParameter(p, 'prior', []);
    addParameter(p, 'verbose', true);
    addParameter(p, 'scaleProp', true); % keep this false to make Hastings corrections
    parse(p, varargin{:});
    opts = p.Results;
    
    logPfunc = @(params) log_likelihood_zi_negbinom(data, params);
%logPfunc = @(params) mixture_model(data, params);
 
        xOld = x0;

    n = length(xOld);
    chain = zeros(Lchain, n);
    chain(1, :) = xOld;
    acc = 0;

    % Evaluate initial log-probability (check this)
    logpOld = logPfunc(xOld);
    if ~isempty(opts.prior)
        for i = 1:length(opts.prior) % number of paramters here it is 3 (r,p,w)
            logpOld = logpOld + log(pdf(opts.prior{i}, xOld(i))); % calculates the pdf of prioir distributin either nrmal or boolean
        end
    end

    % MCMC loop
    %% MCMC loop iterates to calculate the likelihood of old paramters values and new paramter values after adding a new smaller noise to explore the state space
    
    for ii = 2:Lchain
        
      
        if opts.scaleProp
            proposal = opts.propStd .* xOld .* randn(1, n); % if you want to scale
        else
            if isvector(opts.propStd)
                proposal = opts.propStd .* randn(1, n); % if you dont want to scale
            else
                proposal = opts.propStd .* ones(1, n) .* randn(1, n);
            end
        end
        %% extra for zero inflatiion
        if (sum(data==0)/length(data))>0.3 % if 30% of the values is less than zero add an inflation to the data
        bias = [0, 0, 0.02]; %% 
        xNew = xOld + proposal+bias; %% 
        else
         xNew = xOld + proposal; %% 
        end
        %%

        if any(xNew < 0) % checks if there is 0 in the proposed value
            continue;
        end

        logpNew = logPfunc(xNew);
        if ~isempty(opts.prior)
            for i = 1:length(opts.prior)
                logpNew = logpNew + log(pdf(opts.prior{i}, xNew(i))); %
            end
        end
        
        % Add the prior for w 
%          w_prior = makedist('Beta', 'a', 2, 'b', 2); % Beta(2,2) is uniform over [0,1]
%          logpNew = logpNew + log(pdf(w_prior, xNew(3))); % Adjust posterior


        a = exp(logpNew - logpOld); % 
        if rand() < a 
            xOld = xNew;
            logpOld = logpNew;
            acc = acc + 1;
        end
        chain(ii, :) = xOld;

        if mod(ii, opts.printFreq) == 0 && opts.verbose
            fprintf("Completed iteration %d out of %d.\n", ii, Lchain);
        end
    end

    chainRed = chain(opts.burn:opts.step:end, :); % to eliminate the potential predictions which are closer to each other
end
