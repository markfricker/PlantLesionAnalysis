function lesionAxesFill(ax, xl, yl)
%LESIONAXESFILL  Keep an image axes filling its whole box when zoomed.
%   lesionAxesFill(ax)          from now on, whenever ax's limits change
%                               (zoom, pan, code), widen them so the view
%                               fills the axes box at square pixels
%   lesionAxesFill(ax, xl, yl)  also show (at least) xl x yl
%
%   With imshow's default the plot box takes the shape of the limits, so a
%   tall narrow crop gives a tall narrow box and zooming keeps that narrow
%   strip. Here the limits take the shape of the box instead: a zoomed view
%   uses the full width, and the image may sit in a margin when it is
%   narrower than the box.
%   Code that moves the view should call lesionAxesFill(ax, xl, yl) rather
%   than set XLim and YLim one at a time.
%   setappdata(ax, 'lesionAxesFillAfter', fcn) runs fcn() after each
%   zoom or pan has been refitted (e.g. to draw the view's extent
%   elsewhere).

    % (re)installed every call: imshow / newplot reset the axes' properties
    if ~isappdata(ax, 'lesionAxesFill')
        setappdata(ax, 'lesionAxesFill', false);          % true while refitting
        setappdata(ax, 'lesionAxesFillPending', false);
    end
    ax.DataAspectRatio = [1 1 1];
    ax.XAxis.LimitsChangedFcn = @(~, ~) later(ax);
    ax.YAxis.LimitsChangedFcn = @(~, ~) later(ax);
    % the view asked for (by code, or by the last zoom / pan); every refit
    % starts from it, so refits after resizing do not keep widening the view
    if nargin >= 3
        setappdata(ax, 'lesionAxesFillWant', [xl(:)' yl(:)']);
    elseif ~isappdata(ax, 'lesionAxesFillWant')
        setappdata(ax, 'lesionAxesFillWant', [ax.XLim ax.YLim]);
    end
    refit(ax);
end

function later(ax)
% A zoom or pan sets XLim and YLim one after the other; refit once both are
% set, i.e. when MATLAB next processes events.
    if getappdata(ax, 'lesionAxesFill') || getappdata(ax, 'lesionAxesFillPending')
        return
    end
    setappdata(ax, 'lesionAxesFillPending', true);
    t = timer('StartDelay', 0.01, 'TimerFcn', @(t, ~) fire(t, ax));
    start(t);
end

function fire(t, ax)
    stop(t);
    delete(t);
    if isvalid(ax)
        setappdata(ax, 'lesionAxesFillPending', false);
        now = [ax.XLim ax.YLim];
        mine = getappdata(ax, 'lesionAxesFillSet');
        % LimitsChangedFcn can arrive after our own refit: only a change by
        % someone else (a zoom, a pan) is a new view to keep
        if ~isequal(now, mine)
            setappdata(ax, 'lesionAxesFillWant', now);
        end
        refit(ax);
        if isappdata(ax, 'lesionAxesFillAfter')
            after = getappdata(ax, 'lesionAxesFillAfter');
            after();
        end
    end
end

function refit(ax)
    if ~isvalid(ax) || getappdata(ax, 'lesionAxesFill')
        return
    end
    % the space for the plot box: the outer box less the title's space
    % (InnerPosition is no use - it follows the limits' shape)
    u = ax.Units;
    ax.Units = 'pixels';
    pos = ax.OuterPosition;
    ax.Units = u;
    pos(3) = pos(3) - 10;
    pos(4) = pos(4) - 10;
    if ~isempty(ax.Title.String)
        pos(4) = pos(4) - 32;
    end
    if pos(3) < 2 || pos(4) < 2
        return
    end
    target = pos(3) / pos(4);
    want = getappdata(ax, 'lesionAxesFillWant');
    xl = want(1:2);
    yl = want(3:4);
    w = diff(xl);
    h = diff(yl);
    if w / h < target
        xl = mean(xl) + [-1 1] * h * target / 2;
    else
        yl = mean(yl) + [-1 1] * w / target / 2;
    end
    if max(abs([xl yl] - [ax.XLim ax.YLim])) < 1e-9 * max(w, h)
        setappdata(ax, 'lesionAxesFillSet', [ax.XLim ax.YLim]);
        return
    end
    setappdata(ax, 'lesionAxesFill', true);
    c = onCleanup(@() setappdata(ax, 'lesionAxesFill', false));
    ax.XLim = xl;
    ax.YLim = yl;
    setappdata(ax, 'lesionAxesFillSet', [ax.XLim ax.YLim]);
end
