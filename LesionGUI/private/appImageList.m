function appImageList(app, what, event)
%APPIMAGELIST  The File tab's image lists (as AnalyzER's): scans are chosen
%   in 'In folder' (left) and moved with > / >> into Selected (right). A
%   click in Selected opens that scan, which Run current analyses; Run all
%   analyses every scan in Selected.
%   appImageList(app, what, event), what:
%     'folder'     choose a folder (event: its path, for scripting) and list
%                  its scans in 'In folder'
%     'types'      a file type tick box changed: list the folder again
%     'add'        add the highlighted 'In folder' scans to Selected (event:
%                  a cell array of file names or paths, for scripting)
%     'addAll'     add every 'In folder' scan
%                  (after either, with no scan open, the first one added
%                  is opened)
%     'remove'     remove the highlighted Selected scan
%     'removeAll'  empty Selected
%     'select'     open the Selected scan clicked (event: a file path, for
%                  scripting: add it to Selected if needed and open it,
%                  even if it is already open)
%     'loaded'     after a scan is loaded (event: its file): add it to
%                  Selected and highlight it
%   Lists show file names; their ItemsData are the full paths. Scans are
%   the folder's files (not subfolders) of the ticked types: *.tif (and
%   .tiff), *.png, *.jpg (and .jpeg), or with 'All image types' every
%   format imread reads (imformats); never images the app or the batch
%   write (*_overlay, *_leafmask, *_lesionmask). With no type ticked,
%   *.tif is ticked again.

    in = app.ImageInFolderListBox;
    sel = app.ImageSelectedListBox;
    switch what
        case 'folder'
            if ischar(event) || isstring(event)
                d = char(event);
            else
                d = uigetdir(app.state.imageFolder, 'Folder of scans');
                figure(app.MainScreen);
                if ~ischar(d), return, end
            end
            app.state.imageFolder = d;
            app.ImageFolderLabel.Text = d;
            app.ImageFolderLabel.Tooltip = d;
            list(app);
        case 'types'
            if ~any([app.ImageExtTifCheckBox.Value, app.ImageExtPngCheckBox.Value, ...
                    app.ImageExtJpgCheckBox.Value, app.ImageExtAllCheckBox.Value])
                app.ImageExtTifCheckBox.Value = true;
            end
            if ~isempty(app.state.imageFolder)
                list(app);
            end
        case 'add'
            files = in.Value;
            if iscell(event) && ~isempty(event)
                files = cellfun(@(f) pick(in, f), event, 'UniformOutput', false);
            end
            openFirst(app, addFiles(sel, files));
        case 'addAll'
            openFirst(app, addFiles(sel, in.ItemsData));
        case 'remove'
            if isempty(sel.Items) || isempty(sel.Value), return, end
            k = find(strcmp(sel.ItemsData, sel.Value), 1);
            keep = true(1, numel(sel.Items));
            keep(k) = false;
            sel.Items = sel.Items(keep);
            sel.ItemsData = sel.ItemsData(keep);
            if ~isempty(sel.Items)
                sel.Value = sel.ItemsData{min(k, numel(sel.Items))};
            end
        case 'removeAll'
            sel.Items = {};
            sel.ItemsData = {};
        case 'select'
            if ischar(event) || isstring(event)        % scripting: open this file
                appLoadImage(app, char(event));
                return
            end
            f = sel.Value;
            if isempty(f) || strcmp(f, app.state.imageFile), return, end
            appLoadImage(app, f);
            if ~strcmp(app.state.imageFile, f)          % not loaded (cancelled, or an error)
                showLoaded(app);
            end
        case 'loaded'
            addFiles(sel, {char(event)});
            showLoaded(app);
    end
end

function list(app)
% the folder's scans of the ticked types, in 'In folder'
    in = app.ImageInFolderListBox;
    d = app.state.imageFolder;
    files = scans(d, types(app));
    [~, n, e] = cellfun(@fileparts, files, 'UniformOutput', false);
    in.Items = strcat(n, e);
    in.ItemsData = files;
    in.Value = {};
    appStatus(app, sprintf('%d scans in %s', numel(files), d));
end

function ext = types(app)
% extensions (lower case, with the dot) of the ticked file types
    if app.ImageExtAllCheckBox.Value
        f = imformats;
        ext = strcat('.', [f.ext]);
        return
    end
    ext = {};
    if app.ImageExtTifCheckBox.Value, ext = [ext, {'.tif', '.tiff'}]; end
    if app.ImageExtPngCheckBox.Value, ext = [ext, {'.png'}]; end
    if app.ImageExtJpgCheckBox.Value, ext = [ext, {'.jpg', '.jpeg'}]; end
end

function files = addFiles(sel, files)
% add files (full paths) not already in the Selected list, in order;
% returns those added
    files = cellstr(files);
    files = files(~ismember(files, sel.ItemsData));
    if isempty(files), return, end
    [~, n, e] = cellfun(@fileparts, files, 'UniformOutput', false);
    sel.Items = [sel.Items, reshape(strcat(n, e), 1, [])];
    sel.ItemsData = [sel.ItemsData, reshape(files, 1, [])];
end

function openFirst(app, files)
% with no scan open, open the first of the scans just added
    if isempty(files) || ~isempty(app.state.imageFile), return, end
    appLoadImage(app, files{1});
end

function showLoaded(app)
% highlight the loaded scan in Selected, if it is listed
    sel = app.ImageSelectedListBox;
    if any(strcmp(sel.ItemsData, app.state.imageFile))
        sel.Value = app.state.imageFile;
    end
end

function f = pick(in, f)
% a file name in the folder list, or a path, as a full path
    k = find(strcmp(in.Items, f), 1);
    if ~isempty(k), f = in.ItemsData{k}; end
end

function files = scans(d, ext)
    l = dir(d);
    l = l(~[l.isdir]);
    files = fullfile(d, {l.name});
    [~, n, e] = cellfun(@fileparts, files, 'UniformOutput', false);
    keep = ismember(lower(e), ext) & ...
        ~endsWith(n, {'_overlay', '_leafmask', '_lesionmask'}, 'IgnoreCase', true);
    files = sort(files(keep));
end
