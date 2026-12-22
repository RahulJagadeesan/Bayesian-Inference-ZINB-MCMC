% Main script for running MCMC on PspF_High.csv
clc
clear all 
close all

%%
rng(0)
load_data=readtable('PspF_data.csv');

%%paramters
x0 = [1.0, 0.5, 0.5]; % initial guess for r,p,w
logPfunc = @(params) log_likelihood_zi_negbinom(data, params);
Lchain = 50000;

step = 100;
burn = 10000;
% use truncate
prior = {truncate(makedist('Normal', 'mu', 0, 'sigma', 20),0,Inf) ...
         makedist('Uniform', 'lower', 0, 'upper', 1), ...
         makedist('Uniform', 'lower', 0, 'upper', 1)};
spread = 0.95;
 %%    
est={'r','p','w','K'};
tc={'MAP','min','max'};
results=table;
%%
for i=1:length(load_data.Properties.VariableNames)
propStd = 0.05;
% Load the data
eval(sprintf("data = load_data.%s;",cell2mat(load_data.Properties.VariableNames(i))))
data=data(~isnan(data));
% Set MCMC parameters
acc_id=0.81;
n=0;
while acc_id>0.8
    n=n+1;
    if n>1
       propStd=propStd+0.02;
    end
% Run the MCMC
[chain,acc] = mcmc_metropolis(x0, data, Lchain, ...
    'propStd', propStd, 'step', step, 'burn', burn, 'prior', prior, 'verbose', true);
acc_id=acc/Lchain;
end
clear n

tmp=(1-chain(:,2))./chain(:,2);
chain(:,4)=tmp;
% Analyze the results

r_MAP = find_MAP(chain, 1);
p_MAP = find_MAP(chain, 2);
w_MAP = find_MAP(chain, 3);
K_MAP=find_MAP(chain,4);


[r_min, r_max] = credible_intervals(chain, 1, spread);
[p_min, p_max] = credible_intervals(chain, 2, spread);
[w_min, w_max] = credible_intervals(chain, 3, spread);
[K_min, K_max] = credible_intervals(chain, 4, spread);

results.Conditions(i)=convertCharsToStrings(load_data.Properties.VariableNames(i));

for j=1:size(est,2)

for k=1:size(tc,2)
    eval(sprintf("results.est_%s_%s(i)=%s_%s;",est{1,j},tc{1,k},est{1,j},tc{1,k}))
end  
end
results.Acr(i)=acc;
%clear chain data K_* r_* w_* p_* tmp acc

end
writetable(results,'MAP_estimates.xlsx')


figure

MAP = [r_MAP, p_MAP, w_MAP, K_MAP];
minVals = [r_min, p_min, w_min, K_min];
maxVals = [r_max, p_max, w_max, K_max];

for j = 1:4

    subplot(2,2,j)

    violinplot(chain(:,j),1)

    hold on

    % MAP estimate
    plot(1,MAP(j),'ko','MarkerFaceColor','k')

    % 80% credible interval
    plot([1 1],[minVals(j) maxVals(j)],'k-','LineWidth',2)

    title(est{j})
    
    xticks([])
    xlim([0.5 1.5])

    hold off

end

sgtitle("Posterior Distributions of ZINB Parameters (PspF data)")