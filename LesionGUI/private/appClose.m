function appClose(app)
%APPCLOSE  Tidy up before the app closes: offer to save unsaved hand
%   scores, close the parameter editor windows.
    appScoring(app, 'confirmDiscard', true);
    figs = findall(groot, 'Type', 'figure', 'Name', 'All parameters');
    delete(figs);
    app.r = struct();
end
