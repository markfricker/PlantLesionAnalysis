function appClose(app)
%APPCLOSE  Tidy up before the app closes: close its parameter editor windows.
    figs = findall(groot, 'Type', 'figure', 'Name', 'All parameters');
    delete(figs);
    app.r = struct();
end
