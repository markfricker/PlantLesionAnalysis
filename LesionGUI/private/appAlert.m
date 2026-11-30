function appAlert(app, msg, err)
%APPALERT  Report a problem: a dialog when the app is visible, otherwise an error.
%   appAlert(app, msg) / appAlert(app, msg, err). When the window is
%   hidden (scripted use, tests) the message is raised as an error so it
%   is not lost; err, if given, is rethrown with its stack.
    appStatus(app, strtok(msg, newline));
    if strcmp(app.MainScreen.Visible, 'on')
        uialert(app.MainScreen, msg, 'Plant Lesion Analysis');
    elseif nargin > 2
        rethrow(err);
    else
        error('LesionApp:alert', '%s', msg);
    end
end
