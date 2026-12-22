function kdeObj = kde_wrpr(data)
    % KDE wrapper
    kdeObj = fitdist(data, 'Kernel', 'Kernel', 'normal');
end