function appStatus(app, msg)
%APPSTATUS  Show a message in the status bar.
    app.StatusLabel.Text = msg;
    drawnow limitrate
end
