
function [xMin, xMax] = credible_intervals(chain, idx, spread)
    data = chain(:, idx);
    [pdfVals, xVals] = ksdensity(data,'Support',[0 2*max(data)]);
    dx = xVals(2) - xVals(1);% 

    % Find MAP
    [~, maxIdx] = max(pdfVals);
    MAP = xVals(maxIdx);

    % Integrate KDE to find interval
    totProb = 0;
    xMin = MAP;
    xMax = MAP;

    for i = 1:length(xVals)
        if xMin-dx > xVals(1)
            xMin = xMin - dx; % 
            totProb = totProb + pdfVals(find(xVals == xMin)) * dx; % 
        end
        if xMax+dx< xVals(end)
            xMax = xMax + dx; % 
            totProb = totProb + pdfVals(find(xVals == xMax)) * dx;
        end
        if totProb >= spread
            break;
        end
    end
end
