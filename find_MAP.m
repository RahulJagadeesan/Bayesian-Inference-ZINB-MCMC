function MAP = find_MAP(chain, idx)
    data = chain(:, idx);

    % KDE estimation
    [pdfVals, xVals] = ksdensity(data,'Support',[0 2*max(data)]); % it give sthe oribability of most likely value
    [~, maxIdx] = max(pdfVals);
    MAP = xVals(maxIdx);
end
%  function MAP = find_MAP(chain, idx)
%     % Extract data for the specific parameter
%     data = chain(:, idx);
% 
%     % Kernel Density Estimation (KDE) using fitdist
%     kdeObj = kde_wrpr(data);
% 
%     % Evaluate the KDE over a fine grid
%     x = linspace(min(data), max(data), 10000); % Fine grid for density evaluation
%     pdfVals = pdf(kdeObj, x);
% 
%     % Find the value of x corresponding to the maximum density
%     [~, maxIdx] = max(pdfVals);
%     MAP = x(maxIdx);
%  end