function varargout = Mgpathv1r6(varargin)
% MGPATHV1R6 M-file for Mgpathv1r6.fig
%      MGPATHV1R6, by itself, creates a new MGPATHV1R6 or raises the existing
%      singleton*.
%
%      H = MGPATHV1R6 returns the handle to a new MGPATHV1R6 or the handle to
%      the existing singleton*.
%
%      MGPATHV1R6('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MGPATHV1R6.M with the given input arguments.
%
%      MGPATHV1R6('Property','Value',...) creates a new MGPATHV1R6 or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before LeafLabv1r1_OpeningFunction gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to Mgpathv1r6_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help Mgpathv1r6

% Last Modified by GUIDE v2.5 20-Aug-2013 13:43:58

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @Mgpathv1r6_OpeningFcn, ...
    'gui_OutputFcn',  @Mgpathv1r6_OutputFcn, ...
    'gui_LayoutFcn',  [] , ...
    'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before Mgpathv1r6 is made visible.
function Mgpathv1r6_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to Mgpathv1r6 (see VARARGIN)

% Choose default command line output for Mgpathv1r6
handles.output = hObject;
% resizes controls for mac look and feel interface
if ismac;
    h = findobj(gcf,'style','popupmenu');
    for iP = 1:numel(h)
        pos = get(h(iP),'Position');
        set(h(iP),'units','pixels','Position',[pos(1)-9 pos(2) pos(3)+9 23])
    end
    h = findobj(gcf,'style','button');
    for iP = 1:numel(h)
        pos = get(h(iP),'Position');
        set(h(iP),'units','pixels','Position',[pos(1) pos(2) pos(3) 21])
    end
end
% set up the GUI size and position
figpos = get(gcf, 'position');
set(gcf, 'Units','pixels');
set(0,'Units','pixels');
screen = get(0,'ScreenSize');
% interface size = 1580 x 890
GUI_width = 1580;
GUI_height = 890;
if screen(3) < GUI_width || screen(4) < GUI_height
    % switch all controls to be resizable
    % and position GUI to almost fill screen
    set(0,'Units','normalized');
    set(gcf,'Units','normalized');
    set(gcf,'position',[0 0 GUI_width./screen(3) GUI_height./screen(4)]);
    h = findobj(gcf,'-not','type','image');
    set(h,'units','normalized');
    set(gcf,'resize','on');
    figpos = [0.01 0.01 0.98 0.98];
else
    h = findobj(gcf,'-not','type','image');
    set(h,'units','pixels')
    figpos([1 2]) = [round((screen(3)-figpos(3))/2) round((screen(4)-figpos(4))/2)];
end
set(gcf, 'Position', figpos);
% sets the default font size for all the controls on a mac or pc
h = findobj(gcf,'Type','UIControl','-or','Type','UIpanel');
set(h,'FontName','Helvetica','FontUnits','pixels','FontSize',11);
set(h,'FontUnits','normalized');
% Display controls
set(gcf,'RendererMode','auto');

% set defaults

handles.calib = 1;
set(handles.chk_rotate, 'value',0);
set(handles.chk_subsample, 'value',0);
set(handles.pop_kernel, 'enable','off');

set(handles.pop_criteria1,'value', 3);
set(handles.chk_C1, 'value',1);
set(handles.chk_C2, 'value',0);
set(handles.chk_C3, 'value',0);

set(handles.txt_C1, 'string', 1);
set(handles.txt_C2, 'string', 1);
set(handles.txt_C3, 'string', 1);
set(handles.chk_area, 'value',1);
set(handles.txt_area,'string',10000,'enable','on');

set(handles.txt_T1, 'string',0.09);
set(handles.txt_T2, 'string', 0.16);
set(handles.txt_T3, 'string', 0.17);
set(handles.txt_T4, 'string', 0.24);

set(handles.txt_cs_min, 'string', 0.08);
set(handles.txt_cs_max, 'string', 0.25);
set(handles.txt_cs_inc, 'string', 0.005);

set(handles.txt_border, 'string', 5);
set(handles.chk_veins,'value',1);
set(handles.chk_align,'value',1);

set(handles.chk_lesion_H, 'value', 1);
set(handles.chk_lesion_S, 'value', 0);
set(handles.chk_lesion_I, 'value', 1);
set(handles.txt_aspect, 'string', 3);
set(handles.txt_corr_thresh, 'string', 0.05);
set(handles.txt_int_thresh, 'string', 0.1);
set(handles.pop_scale_min,'value',2);
set(handles.pop_scale_max,'value',5);

set(handles.pop_kmeans_sample,'value',5);
set(handles.pop_kplot_sample,'value',5);

handles.normalise = 255;
set(handles.sld_white_level, 'Min', 1, 'Max', handles.normalise, 'Value', handles.normalise, 'SliderStep', [1/(handles.normalise-1) 16/(handles.normalise-1)]);
set(handles.txt_white_level, 'String', get(handles.sld_white_level, 'Value'));
set(handles.sld_black_level, 'Min', 0, 'Max', handles.normalise-1, 'Value', 0, 'SliderStep', [1/(handles.normalise-1) 16/(handles.normalise-1)]);
set(handles.txt_black_level, 'String', 0);

handles.zoom_array = [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1 2 3 4 5 6 7 8 9 10];
set(handles.sld_zoom, 'Min', 1, 'Max', 19, 'SliderStep', [1/(18) 1/(18)], 'Value', 10);
idx = get(handles.sld_zoom, 'value');
zoom = handles.zoom_array(idx);
set(handles.txt_zoom, 'String', zoom);

handles.colour_ref = repmat(double(0),[6 1]);
handles.colour_sd = repmat(double(0),[6 1]);
set(handles.pop_back, 'value',1);
set(handles.pop_kernel, 'value',1);
set(handles.pop_SD, 'value',4);
set(handles.pop_line_thickness, 'value',3);
handles.edits = struct('addline',[],'delline',[],'addarea',[],'delarea',[]);

cols = [1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1; 1 1 0];
handles.gcolor = repmat(cols, 5,1);
set(gcf,'DefaultAxesColorOrder',handles.gcolor);

handles.blank = repmat(single(0), 520);
% set up first scroll panel
handles.ax1 = axes('parent',handles.uip_im1,'position',[0 0 1 1],'Units','normalized');
hIm1 = imshow(handles.blank,'parent',handles.ax1);
handles.hSp1 = imscrollpanel(handles.uip_im1,hIm1);
% set up second scroll panel
handles.ax2 = axes('parent',handles.uip_im2,'position',[0 0 1 1],'Units','normalized');
hIm2 = imshow(handles.blank,'parent',handles.ax2, 'colormap',(jet(128)));
handles.hSp2 = imscrollpanel(handles.uip_im2,hIm2);
% Add a Magnification box
hMagBox = immagbox(handles.uip_im1,hIm1);
pos = get(hMagBox,'Position');
set(hMagBox,'Position',[0 -37 pos(3) pos(4)]);
handles.ax3 = imoverviewpanel(handles.uip_im3,hIm1);
% Update handles structure
guidata(hObject, handles);
fnc_update_colour(handles)
fnc_set_up_dual_display(handles.blank,handles.blank)
fnc_setup_colour_scale(handles)

% UIWAIT makes Mgpathv1r6 wait for user response (see UIRESUME)
% uiwait(handles.MainScreen);


% --- Outputs from this function are returned to the command line.
function varargout = Mgpathv1r6_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in btn_load.
function btn_load_Callback(hObject, eventdata, handles)
set(gcf, 'pointer', 'watch');
[handles.fname, pathname] = uigetfile({'*.jpg', 'jpg files';'*.tif','tif files';'*.png','png files'}, 'Pick an image for processing', 'Multiselect', 'off');
[pathstr,handles.sheetname, ext] = fileparts(handles.fname);
set(handles.stt_fname,'String',handles.fname);drawnow;
cd(pathname);%update the current directory
if isequal(handles.fname,0)
    errordlg('File missing','File error')
else
    set(handles.stt_status,'String','Loading image. Please wait...');drawnow; 
    handles.input = imread(handles.fname); %read in image
    if get(handles.chk_rotate, 'value') == 0;
        handles.crop = handles.input;       
    else
        handles.crop = imcomplement(handles.input);
    end
    [handles.nrows handles.ncols handles.nchannels] = size(handles.input);
    [handles.newnrows handles.newncols handles.nchannels] = size(handles.input);
    fnc_Im_display(handles)
    api1 = iptgetapi(handles.hSp1);
    api2 = iptgetapi(handles.hSp2);
    mag = api1.findFitMag();
    api1.setMagnification(mag);
end
set(gcf, 'pointer', 'arrow');
guidata(gcbo, handles);

% -------------------------------------------------------------------------
% Select region for analysis
% -------------------------------------------------------------------------
function pop_kernel_Callback(hObject, eventdata, handles)
function chk_rotate_Callback(hObject, eventdata, handles)
function chk_subsample_Callback(hObject, eventdata, handles)

function btn_crop_Callback(hObject, eventdata, handles)
options = get(handles.pop_kernel, 'String');
optionidx = get(handles.pop_kernel, 'Value');
kernel = str2double(options{optionidx});
set(handles.stt_status,'String','Please set a rectangle around the region of interest');drawnow;
axes(handles.ax1)
hr = imrect;
pos = round(wait(hr));
resume(hr);
delete(hr);
if get(handles.chk_rotate, 'value') == 0;
    tempcrop = handles.input(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3), :);
else
    tempcrop = imrotate(handles.input(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3), :),90);
end
if get(handles.chk_subsample, 'value') == 1;
    set(handles.pop_kernel, 'enable','on');
    handles.xyinc = (kernel+1)/2;
    handles.newnrows = floor(size(tempcrop,1)/handles.xyinc);
    handles.newncols = floor(size(tempcrop,2)/handles.xyinc);
    handles.crop = repmat(uint8(0), [handles.newnrows handles.newncols handles.nchannels]);
    for channel = 1:3
        temp = medfilt2(tempcrop(:,:,channel),[kernel kernel]);
        handles.crop(:,:,channel) = imresize(temp,[handles.newnrows, handles.newncols]);
    end
else
    set(handles.pop_kernel, 'enable','off');
    handles.newnrows = size(tempcrop,1);
    handles.newncols = size(tempcrop,2);
    handles.crop = repmat(uint8(0), [handles.newnrows handles.newncols handles.nchannels]);
    handles.crop = tempcrop;
end
tempcrop = [];
% set up the image arrays that will be needed
handles.HSI = repmat(double(0), [handles.newnrows handles.newncols handles.nchannels]);
handles.leaves = repmat(single(0),handles.newnrows,handles.newncols);
handles.leavesRGB = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
% --- convert to colorspace
set(handles.stt_status,'String',['Converting to HSI colour space. Please wait...']);drawnow;
%cform = makecform('srgb2lab'); %set up a colour transform to L*a*b space
%handles.Lab = applycform(handles.crop, cform);
handles.HSI = rgb2hsv(handles.crop);
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying cropped and HSI image');drawnow;
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'crop')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'HSI')));
fnc_Im_display(handles)

% -------------------------------------------------------------------------
% Shading correction
% -------------------------------------------------------------------------
function btn_shading_Callback(hObject, eventdata, handles)
temp1 = handles.HSI(1:5:end, 1:5:end, 3); % subsample the image to save computation time
% --- set-up image arrays
mask = repmat(false,size(temp1));
temp2 = repmat(double(0),size(temp1));
temp3 = repmat(double(0),[handles.newnrows handles.newncols]);
temp4 = repmat(double(0),[handles.newnrows handles.newncols]);
temp5 = repmat(double(0),[handles.newnrows handles.newncols]);
% --
thresh = graythresh(temp1); % automatically threshold the intensity channel
mask = ~imerode(im2bw(temp1,thresh), ones(5)); % dilate the mask to cover leaf boundaries
temp1(1,:) = handles.colour_ref(6,1);
temp1(:,1) = handles.colour_ref(6,1);
temp1(end,:) = handles.colour_ref(6,1);
temp1(:,end) = handles.colour_ref(6,1);
temp2 = roifill(temp1,mask); % calculate filled background for each channel
temp2 = imfilter(temp2, ones(15)./225, 'symmetric'); % smooth the mask image
maxt2 = -1./max(temp2(:));
temp3 = imlincomb(maxt2,temp2,2); % normalise correction factor to one
temp4 = imresize(temp3, [handles.newnrows handles.newncols], 'bicubic');% resize correction image
temp5 = immultiply(handles.HSI(:,:,3),temp4); % apply divisional correction
handles.shading = temp2;
handles.HSI(:,:,3) = temp5;% reconstruct the intensity channel
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying cropped and shading corrected HSI image');drawnow;
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'crop')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'HSI')));
fnc_Im_display(handles)

% -------------------------------------------------------------------------
% Background measurement
% -------------------------------------------------------------------------

function txt_Ch1_bk_Callback(hObject, eventdata, handles)
function txt_Ch1_SD_Callback(hObject, eventdata, handles)
function txt_Ch2_bk_Callback(hObject, eventdata, handles)
function txt_Ch2_SD_Callback(hObject, eventdata, handles)
function txt_Ch3_bk_Callback(hObject, eventdata, handles)
function txt_Ch3_SD_Callback(hObject, eventdata, handles)

function pop_back_Callback(hObject, eventdata, handles)
fnc_update_colour(handles)

function btn_lesion_ref_Callback(hObject, eventdata, handles)
fnc_colour_calibration('lesion',handles)

function btn_leaf_ref_Callback(hObject, eventdata, handles)
fnc_colour_calibration('leaf',handles)

function btn_back_Callback(hObject, eventdata, handles)
fnc_colour_calibration('back',handles)

function fnc_colour_calibration(target,handles)
switch target
    case 'back'
        set(handles.stt_status,'String','Please set a rectangle for the background');drawnow;
        idx = 1;
        set(handles.pop_back, 'Value', find(strcmp(get(handles.pop_back, 'String'), 'back HSI')));
    case 'leaf'
        set(handles.stt_status,'String','Please set a rectangle for a region of healthy leaf');drawnow;
        idx = 2;
        set(handles.pop_back, 'Value', find(strcmp(get(handles.pop_back, 'String'), 'leaf HSI')));
    case 'lesion'
        set(handles.stt_status,'String','Please set a rectangle for a necrotic lesion');drawnow;
        set(handles.pop_back, 'Value', find(strcmp(get(handles.pop_back, 'String'), 'lesion HSI')));
        idx = 3;
end

axes(handles.ax1)
hr = imrect;
pos = round(wait(hr));
resume(hr);
delete(hr);

handles.colour_ref(1,idx) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.colour_sd(1,idx) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.colour_ref(2,idx) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.colour_sd(2,idx) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.colour_ref(3,idx) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.colour_sd(3,idx) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.colour_ref(4,idx) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.colour_sd(4,idx) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.colour_ref(5,idx) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.colour_sd(5,idx) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.colour_ref(6,idx) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.colour_sd(6,idx) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));

set(gcf,'Pointer','arrow')
guidata(gcbo, handles);
set(handles.stt_status,'String','Colour sample collected');drawnow;
fnc_update_colour(handles)

function fnc_update_colour(handles)

options = get(handles.pop_back, 'string');
optionidx = get(handles.pop_back, 'value');
target = options{optionidx};

if any(strfind(target, 'RGB'))
    set(handles.stt_Ch1_bk, 'string','R');
    set(handles.stt_Ch2_bk, 'string','G');
    set(handles.stt_Ch3_bk, 'string','B');
    offset = 0;
else
    set(handles.stt_Ch1_bk, 'string','H');
    set(handles.stt_Ch2_bk, 'string','S');
    set(handles.stt_Ch3_bk, 'string','I');
    offset = 3;
end

if any(strfind(target, 'back'))
    idx = 1;
elseif any(strfind(target, 'leaf'))
    idx = 2;
elseif any(strfind(target, 'lesion'))
    idx = 3;
end

set(handles.txt_Ch1_bk, 'string', num2str(handles.colour_ref(1+offset,idx), '%4.2f'));
set(handles.txt_Ch1_SD, 'string', num2str(handles.colour_sd(1+offset,idx), '%4.2f'));
set(handles.txt_Ch2_bk, 'string', num2str(handles.colour_ref(2+offset,idx), '%4.2f'));
set(handles.txt_Ch2_SD, 'string', num2str(handles.colour_sd(2+offset,idx), '%4.2f'));
set(handles.txt_Ch3_bk, 'string', num2str(handles.colour_ref(3+offset,idx), '%4.2f'));
set(handles.txt_Ch3_SD, 'string', num2str(handles.colour_sd(3+offset,idx), '%4.2f'));
set(gcf,'Pointer','arrow')
guidata(gcf, handles);

% -------------------------------------------------------------------------
% Leaf segmentation
% -------------------------------------------------------------------------
function pop_criteria1_Callback(hObject, eventdata, handles)
function pop_C1_Callback(hObject, eventdata, handles)
function txt_C1_Callback(hObject, eventdata, handles)
function chk_C1_Callback(hObject, eventdata, handles)

function pop_criteria2_Callback(hObject, eventdata, handles)
function pop_C2_Callback(hObject, eventdata, handles)
function txt_C2_Callback(hObject, eventdata, handles)
function chk_C2_Callback(hObject, eventdata, handles)

function pop_criteria3_Callback(hObject, eventdata, handles)
function pop_C3_Callback(hObject, eventdata, handles)
function txt_C3_Callback(hObject, eventdata, handles)
function chk_C3_Callback(hObject, eventdata, handles)

function txt_area_Callback(hObject, eventdata, handles)

function chk_area_Callback(hObject, eventdata, handles)
if get(handles.chk_area, 'value') == 1
    set(handles.txt_area, 'enable', 'on')
else
    set(handles.txt_area, 'enable', 'off')
end

function btn_segment_Callback(hObject, eventdata, handles)
C1 = fnc_criteria_setup(handles, 1);
C2 = fnc_criteria_setup(handles, 2);
C3 = fnc_criteria_setup(handles, 3);
chk1 = num2str(get(handles.chk_C1, 'value'));
chk2 = num2str(get(handles.chk_C2, 'value'));
chk3 = num2str(get(handles.chk_C3, 'value'));
nC = bin2dec([chk3 chk2 chk1]);
handles.idx = [];
handles.segmented = false(handles.newnrows,handles.newncols);
switch nC
    case 1
        handles.idx = find(eval(C1));
    case 2
        handles.idx = find(eval(C2));
    case 3
        handles.idx = find(eval(C1) & eval(C2));
    case 4
        handles.idx = find(eval(C3));
    case 5
        handles.idx = find(eval(C1) & eval(C3));
    case 6
        handles.idx = find(eval(C2) & eval(C3));
    case 7
        handles.idx = find(eval(C1) & eval(C2) & eval(C3));
end
handles.segmented(handles.idx) = 1;
handles.segmented = imfill(handles.segmented, 'holes');
handles.segmented = medfilt2(handles.segmented, [5 5]);

if get(handles.chk_area, 'value') == 1
    handles.segmented = bwareaopen(handles.segmented, str2double(get(handles.txt_area,'string')),8);    
end

guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying cropped and segmented leaves');drawnow;
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'crop')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

function Cstring = fnc_criteria_setup(handles, Cnumber)
options = get(eval(['handles.pop_criteria' num2str(Cnumber)]), 'String');
optionidx = get(eval(['handles.pop_criteria' num2str(Cnumber)]), 'Value');
Cim = options{optionidx};

options = get(eval(['handles.pop_C' num2str(Cnumber)]), 'String');
optionidx = get(eval(['handles.pop_C' num2str(Cnumber)]), 'Value');
Cfnc = options{optionidx};

options = get(handles.pop_SD, 'String');
optionidx = get(handles.pop_SD, 'Value');
SDfactor = str2double(options{optionidx});

switch Cim
    case 'red'
        name = 'handles.crop(:,:,1)';
        bk = handles.colour_ref(1,1);
        sd = handles.colour_sd(1,1);
        scale = 255;
    case 'green'
        name = 'handles.crop(:,:,2)';
        bk = handles.colour_ref(2,1);
        sd = handles.colour_sd(2,1);
        scale = 255;
    case 'blue'
        name = 'handles.crop(:,:,3)';
        bk = handles.colour_ref(3,1);
        sd = handles.colour_sd(3,1);
        scale = 255;
    case 'hue'
        name = 'handles.HSI(:,:,1)';
        bk = handles.colour_ref(4,1);
        sd = handles.colour_sd(4,1);
        scale = 1;
    case 'saturation'
        name = 'handles.HSI(:,:,2)';
        bk = handles.colour_ref(5,1);
        sd = handles.colour_sd(5,1);
        scale = 1;
    case 'intensity'
        name = 'handles.HSI(:,:,3)';
        bk = handles.colour_ref(6,1);
        sd = handles.colour_sd(6,1);
        scale = 1;
end
switch Cfnc
    case 'auto'
        Cval = num2str(graythresh(eval(name)).*scale);
        Cfunc = '<';
        set(eval(['handles.txt_C' num2str(Cnumber)]), 'String',Cval);
    case 'bk - SD'
        Cval = num2str(bk - SDfactor*sd);
        Cfunc = '<';
        set(eval(['handles.txt_C' num2str(Cnumber)]), 'String',Cval);
    case 'bk + SD'
        Cval = num2str(bk + SDfactor*sd);
        Cfunc = '>';
        set(eval(['handles.txt_C' num2str(Cnumber)]), 'String',Cval);
    otherwise
        Cval = get(eval(['handles.txt_C' num2str(Cnumber)]), 'String');
        Cfunc = Cfnc;
end
switch Cim
    case 'none'
        Cstring = [name ' ~= Inf'];
    otherwise
        Cstring = [name ' ' Cfunc ' ' Cval];
end

% -------------------------------------------------------------------------
% Color Analysis
% -------------------------------------------------------------------------
function txt_cs_min_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
function txt_cs_max_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
function txt_cs_inc_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)

function txt_T1_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
function txt_T2_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
function txt_T3_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
function txt_T4_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)

function btn_colour_sample_Callback(hObject, eventdata, handles)
axes(handles.ax1)
cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));
cs_inc = str2double(get(handles.txt_cs_inc, 'string'));
hbins = (cs_min:cs_inc:cs_max);
btntype = get(gcf,'selectiontype'); 
n = 0;
while strcmp(btntype, 'alt')==0
    set(handles.stt_status,'String','Please select a small sample region');drawnow;
    axes(handles.ax1)
    hr = imrect;
    pos = round(wait(hr));
    resume(hr);
    delete(hr);
    n=n+1;
    temp = handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1);
    sample(:,n) = (hist(temp(:),hbins))';
    fnc_plot_colour_sample(handles, sample, hbins)
    set(handles.stt_status,'String','Left click to select another region or Right click to exit');drawnow;
    k = waitforbuttonpress;
    btntype = get(gcf,'selectiontype');  
end
set(handles.stt_status,'String','Sample regions collected');drawnow;
set(gcf,'Pointer','arrow')
guidata(gcbo, handles);

function fnc_setup_colour_scale(handles)
fullcscale = ([(0:0.01:1);ones(1,101);0.8*ones(1,101)])';
cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));
cscale = hsv2rgb(fullcscale((cs_min*100)+1:(cs_max*100)+1,:));  %note first index is 1 not 0
axes(handles.axes_colour_scale)
cs_sz = get(handles.axes_colour_scale, 'position');
cscalepic = imresize(permute(cscale,[3 1 2]),[cs_sz(4) cs_sz(3)]);
cs_factor = cs_sz(3)./(cs_max-cs_min);
T1 = (str2double(get(handles.txt_T1, 'string'))-cs_min).*cs_factor;
T2 = (str2double(get(handles.txt_T2, 'string'))-cs_min).*cs_factor;
T3 = (str2double(get(handles.txt_T3, 'string'))-cs_min).*cs_factor;
T4 = (str2double(get(handles.txt_T4, 'string'))-cs_min).*cs_factor;
cla
hold off
imshow(cscalepic);%, 'Xdata',[cs_min cs_max], 'Ydata',[1 cs_sz(4)]);
axis off
hold on
plot([T1 T1],[1 cs_sz(4)], 'color','k')
plot([T2 T2],[1 cs_sz(4)], 'color','k')
plot([T1 T2],[cs_sz(4)./2 cs_sz(4)./2], 'k','linewidth',2)
plot([T3 T3],[1 cs_sz(4)], 'color','k')
plot([T4 T4],[1 cs_sz(4)], 'color','k')
plot([T3 T4],[cs_sz(4)./2 cs_sz(4)./2], 'k','linewidth',2)
guidata(gcf, handles);

function btn_analyse_colour_Callback(hObject, eventdata, handles)
fnc_analyse_colour(handles,'original')

function fnc_analyse_colour(handles,target)
fnc_setup_colour_scale(handles)
set(handles.stt_status,'String','Calculating stats. Please wait...');drawnow;
% -- now get the stats
switch target
    case 'original'
        CC = bwconncomp(handles.segmented);
        handles.leaf_stats = regionprops(CC,(handles.HSI(:,:,1)), 'Area','Perimeter','Centroid', ...
            'ConvexHull','MajorAxisLength','MinorAxisLength','BoundingBox', 'MeanIntensity','PixelIdxList','PixelValues','Orientation','Image');
        stats = regionprops(CC,(handles.HSI(:,:,3)), 'PixelValues');
    case 'aligned'
        CC = bwconncomp(handles.bwaligned);
        handles.leaf_stats = regionprops(CC,(handles.HSIaligned(:,:,1)), 'Area','Perimeter','Centroid', ...
            'ConvexHull','MajorAxisLength','MinorAxisLength','BoundingBox', 'MeanIntensity','PixelIdxList','PixelValues','Orientation','Image');
        stats = regionprops(CC,(handles.HSIaligned(:,:,3)), 'PixelValues');
end
handles.leaves = labelmatrix(CC);
handles.leavesRGB = label2rgb(handles.leaves,'hsv');
for leaf = 1:CC.NumObjects
    values = stats(leaf).PixelValues;
    ints = sort(values,'descend');
    maxint(leaf,1) = mean(ints(1:min(1000,length(ints))));
end
cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));
cs_inc = str2double(get(handles.txt_cs_inc, 'string'));
T1 = str2double(get(handles.txt_T1, 'string'));
T2 = str2double(get(handles.txt_T2, 'string'));
T3 = str2double(get(handles.txt_T3, 'string'));
T4 = str2double(get(handles.txt_T4, 'string'));
handles.hbins = (cs_min:cs_inc:cs_max);
handles.freq = [];
handles.leaf_properties = [];

handles.leaf_properties.ID(:,1) = 1:CC.NumObjects;
handles.leaf_properties.Area = cat(1,handles.leaf_stats.Area);
handles.leaf_properties.Area_mm = handles.leaf_properties.Area.*(handles.calib^2);
handles.leaf_properties.Perimeter = cat(1,handles.leaf_stats.Perimeter);
handles.leaf_properties.Perimeter_mm = handles.leaf_properties.Perimeter.*handles.calib;
cent = cat(1,handles.leaf_stats.Centroid);
handles.leaf_properties.X = cent(:,1);
handles.leaf_properties.Y = cent(:,2);
handles.leaf_properties.IDColour = impixel(handles.leavesRGB,round([handles.leaf_properties.X]),round([handles.leaf_properties.Y]));
handles.leaf_properties.MeanHue = cat(1,handles.leaf_stats.MeanIntensity);
handles.leaf_properties.MaxInt(:,1) = maxint;
for leaf = 1:CC.NumObjects
    values = handles.leaf_stats(leaf).PixelValues;
    temp = hist(values,handles.hbins);
    Y = length(find(values >= T1 & values <= T2));
    G = length(find(values >= T3 & values <= T4));
    handles.leaf_properties.GYRatio(leaf,1) = (G-Y)./(G+Y);
    handles.freq(:,leaf) = temp;
    handles.leaf_properties.MeanColour(leaf,1) = mean(values);
    [mx md] = max(temp);
    handles.leaf_properties.ModeColour(leaf,1) = handles.hbins(md);
    handles.leaf_properties.Kurtosis(leaf,1) = kurtosis(temp);
    handles.leaf_properties.Skew(leaf,1) = skewness(temp);
    handles.leaf_stats(leaf).Spectrum = temp;
end
set(handles.stt_status,'String','Finished analysis');drawnow;
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying cropped and labelled leaves');drawnow;
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'crop')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'leaves')));
fnc_Im_display(handles)
fnc_plot_convex_hull
%fnc_plot_colour(handles)

function btn_plot_colour_Callback(hObject, eventdata, handles)
fnc_plot_colour(handles)

function fnc_plot_colour(handles)
axes(handles.axes3)
cla
hold off
T1 = str2double(get(handles.txt_T1, 'string'));
T2 = str2double(get(handles.txt_T2, 'string'));
T3 = str2double(get(handles.txt_T3, 'string'));
T4 = str2double(get(handles.txt_T4, 'string'));
set(handles.axes3,'NextPlot','replacechildren')
set(handles.axes3,'ColorOrder',handles.leaf_properties.IDColour./255)
stairs(handles.hbins,handles.freq);
xlim([min(handles.hbins) max(handles.hbins)]);
xlabel('hue')
ylabel('frequency')
hold on
plot([T1 T1],ylim, 'k:');
plot([T2 T2],ylim, 'k:');
plot([T3 T3],ylim, 'k:');
plot([T4 T4],ylim, 'k:');
% ---
axes(handles.axes4)
cla
hold off
scatter(handles.leaf_properties.MeanColour,handles.leaf_properties.Skew, 64, handles.leaf_properties.IDColour./255,'Marker','*')
hold on
scatter(handles.leaf_properties.MeanColour,handles.leaf_properties.Skew, 64, 'ko')
xlim([min(handles.hbins)-0.01 max(handles.hbins)+0.01]);
text([handles.leaf_properties.MeanColour]+0.01,[handles.leaf_properties.Skew],num2str([handles.leaf_properties.ID]),'VerticalAlignment','middle', 'HorizontalAlignment','left','color','k','fontsize',8)
xlabel('mean colour')
ylabel('skewness')
% ---
axes(handles.axes5)
cla
hold off
scatter(handles.leaf_properties.ModeColour,handles.leaf_properties.Kurtosis, 64, handles.leaf_properties.IDColour./255,'Marker','*')
hold on
scatter(handles.leaf_properties.ModeColour,handles.leaf_properties.Kurtosis, 64, 'ko')
xlim([min(handles.hbins)-0.01 max(handles.hbins)+0.01]);
text([handles.leaf_properties.ModeColour]+0.01,[handles.leaf_properties.Kurtosis],num2str([handles.leaf_properties.ID]),'VerticalAlignment','middle', 'HorizontalAlignment','left','color','k','fontsize',8)
xlabel('mode colour')
ylabel('kurtosis')
% ---
set(handles.stt_status,'String','Finished plotting');drawnow;
guidata(gcbo, handles);
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'leaves')));
set(handles.pop_Im2_layer, 'Value', find(strcmp(get(handles.pop_Im2_layer, 'String'), 'all')));
fnc_Im_display(handles)
fnc_plot_convex_hull

function fnc_plot_colour_sample(handles, sample, hbins)
axes(handles.axes3)
hold off
T1 = str2double(get(handles.txt_T1, 'string'));
T2 = str2double(get(handles.txt_T2, 'string'));
T3 = str2double(get(handles.txt_T3, 'string'));
T4 = str2double(get(handles.txt_T4, 'string'));
stairs(hbins,sample);
xlim([min(hbins) max(hbins)]);
xlabel('hue')
ylabel('frequency')
hold on
plot([T1 T1],ylim, 'k:');
plot([T2 T2],ylim, 'k:');
plot([T3 T3],ylim, 'k:');
plot([T4 T4],ylim, 'k:');

% -------------------------------------------------------------------------
% Pre-processing
% -------------------------------------------------------------------------

function chk_align_Callback(hObject, eventdata, handles)
function chk_veins_Callback(hObject, eventdata, handles)
function txt_border_Callback(hObject, eventdata, handles)

function btn_process_Callback(hObject, eventdata, handles)
fnc_process(handles)

function fnc_process(handles)
% --- set up arrays
set(handles.stt_status,'String',['Setting up arrays. Please wait...']);drawnow;
handles.deveined = repmat(single(0),[handles.newnrows,handles.newncols,3]);
border = str2double(get(handles.txt_border, 'string'));
handles.bwaligned = false(handles.newnrows,handles.newncols);
tempBW = false(handles.newnrows,handles.newncols);
handles.cropaligned = repmat(uint8(0),[handles.newnrows,handles.newncols,3]);
handles.HSIaligned = repmat(double(0),[handles.newnrows,handles.newncols,3]);
offset = handles.newnrows.*handles.newncols;
if get(handles.chk_align, 'value') == 1
    set(handles.stt_status,'String',['Re-aligning individual leaves. Please wait...']);drawnow;
    for leaf = 1:max([handles.leaf_properties.ID])
        pos = round(handles.leaf_stats(leaf).BoundingBox);
        tempRGB = repmat(single(0),[pos(2)+pos(4)-1,pos(1)+pos(3)-1,3]);
        % ---
        ang = 90.*sign(handles.leaf_stats(leaf).Orientation) - handles.leaf_stats(leaf).Orientation;
        tempBW = imrotate(handles.leaf_stats(leaf).Image, ang,'nearest','crop');
        handles.bwaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1) = handles.bwaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1) | tempBW;
        CC = bwconncomp(tempBW, 8);
        stats = regionprops(CC,'PixelIdxList');
        % ---
        mask = repmat(handles.leaf_stats(leaf).Image, [1 1 3]);
        tempRGB = immultiply(handles.HSI(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:),mask);
        tempRGB = imrotate(tempRGB, ang,'bilinear','crop');
        handles.HSIaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:) = max(handles.HSIaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:),tempRGB);
        % ---
        tempRGB = immultiply(handles.crop(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:),mask);
        tempRGB = imrotate(tempRGB, ang,'bilinear','crop');
        handles.cropaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:) = max(handles.cropaligned(pos(2):pos(2)+pos(4)-1, pos(1):pos(1)+pos(3)-1,:),tempRGB);
    end
else
    handles.bwaligned = handles.segmented;
    handles.cropaligned = handles.crop;
    handles.HSIaligned = handles.HSI;
end
handles.deveined = handles.HSIaligned;
handles.mask = bwmorph(handles.bwaligned,'erode',border);
if get(handles.chk_veins, 'value') == 1
    set(handles.stt_status,'String',['Calculating deveined image. Please wait...']);drawnow;
    sz1 = 50;
    sz2 = 7;
    for layer = 2:3;%only operate on the saturation and intensity images
        temp1 = medfilt1(handles.HSIaligned(:,:,layer),sz1,[],1);
        temp2 = imfilter(temp1, ones(sz2)./(sz2^2));
        handles.deveined(:,:,layer) = imlincomb(1,handles.HSIaligned(:,:,layer),1,temp2,-1,temp1);
    end
end
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'HSI')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'deveined')));
fnc_Im_display(handles)
fnc_analyse_colour(handles,'aligned')

% -------------------------------------------------------------------------
% Lesion detection
% -------------------------------------------------------------------------

% function pop_orientation_Callback(hObject, eventdata, handles)

function chk_lesion_S_Callback(hObject, eventdata, handles)
function chk_lesion_I_Callback(hObject, eventdata, handles)
function chk_lesion_H_Callback(hObject, eventdata, handles)
function pop_sign_S_Callback(hObject, eventdata, handles)
function pop_sign_I_Callback(hObject, eventdata, handles)
function pop_sign_H_Callback(hObject, eventdata, handles)

function pop_scale_min_Callback(hObject, eventdata, handles)
function pop_scale_max_Callback(hObject, eventdata, handles)
function txt_int_thresh_Callback(hObject, eventdata, handles)
function txt_corr_thresh_Callback(hObject, eventdata, handles)

function btn_lesions_Callback(hObject, eventdata, handles)
% options = get(handles.pop_orientation, 'String');
% optionidx = get(handles.pop_orientation, 'Value');
% orientation = options{optionidx};

options = get(handles.pop_sign_H, 'String');
optionidx = get(handles.pop_sign_H, 'Value');
sign_H = options{optionidx};

options = get(handles.pop_sign_S, 'String');
optionidx = get(handles.pop_sign_S, 'Value');
sign_S = options{optionidx};

options = get(handles.pop_sign_I, 'String');
optionidx = get(handles.pop_sign_I, 'Value');
sign_I = options{optionidx};

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

int_thresh = str2double(get(handles.txt_int_thresh, 'string'));
corr_thresh = str2double(get(handles.txt_corr_thresh, 'string'));
aspect = str2double(get(handles.txt_aspect, 'string'));

cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));

% --- set up arrays
set(handles.stt_status,'String',['Setting up arrays. Please wait...']);drawnow;
handles.lesions = repmat(single(0),handles.newnrows,handles.newncols);
handles.bwlesions = false(handles.newnrows,handles.newncols);
handles.lesion_max = repmat(single(0),handles.newnrows,handles.newncols);
handles.lesion_size = repmat(single(0),handles.newnrows,handles.newncols);
handles.final = repmat(single(0),[handles.newnrows,handles.newncols,3]);
enhanced = repmat(single(0),[handles.newnrows,handles.newncols,3]);
match_int = repmat(single(0), [handles.newnrows handles.newncols 1+floor((scale_max-scale_min)./2)]);
match_size = repmat(single(0), [handles.newnrows handles.newncols]);
final_match = repmat(single(0), [handles.newnrows handles.newncols]);
final_size = repmat(single(0), [handles.newnrows handles.newncols]);
handles.lesion_properties = [];
% --- filter with a (compressed) mexican-hat filter at different length scales
n = 0;
for scale = scale_min:2:scale_max
    n = n+1;
    set(handles.stt_status,'String',['Processing scale : ' num2str(scale) ' of : ' num2str(scale_max)]);drawnow;
   
    ksize = scale.*3 ;%kernel needs to be 3 times bigger than the object to get the full mexican hat filter
    pkernel = del2(-fspecial('gaussian',[ksize ksize],ksize./6.67));%sets up a mexican hat filter
    pkernel = imresize(pkernel,[ksize ksize./aspect],'bicubic');%resize and change aspect ratio
    pkernel = pkernel./sum(sum(pkernel(pkernel>0)));%normalise the kernel intensity
    axes(handles.axes5)
    hold off
    imshow(pkernel, [])
    fmode = 'corr';
    handles.enhanced = handles.deveined;
    if get(handles.chk_lesion_H,'value') == 1
        leaf = imadjust(handles.deveined(:,:,1),[cs_min;cs_max],[0;1]);
        handles.enhanced(:,:,1) = 1-leaf;
        switch sign_H
            case 'pos'
                enhanced(:,:,1) = imfilter(leaf,pkernel, 'replicate',fmode);
            case 'neg'
                enhanced(:,:,1) = imfilter(1-leaf,pkernel, 'replicate',fmode);
        end
    end
    if get(handles.chk_lesion_S,'value') == 1
        switch sign_S
            case 'pos'
                enhanced(:,:,2) = imfilter(handles.deveined(:,:,2),pkernel, 'replicate',fmode);
            case 'neg'
                enhanced(:,:,2) = imfilter(1-handles.deveined(:,:,2),pkernel, 'replicate',fmode);
        end
    end
    if get(handles.chk_lesion_I,'value') == 1
        max_leaf = mean([handles.leaf_properties.MaxInt]);
        leaf = imadjust(handles.deveined(:,:,3), [0; max_leaf],[0;1]); 
        handles.enhanced(:,:,3) = 1-leaf;
        switch sign_I
            case 'pos'
                enhanced(:,:,3) = imfilter(leaf,pkernel, 'replicate',fmode);
            case 'neg'
                enhanced(:,:,3) = imfilter(1-leaf,pkernel, 'replicate',fmode);
        end
    end
    layers = double([get(handles.chk_lesion_H,'value') get(handles.chk_lesion_S,'value') get(handles.chk_lesion_I,'value')]);
    match = sum(enhanced, 3)./sum(layers);
    match(match<0) = 0;
    match_int(:,:,n) = match;
end
[final_match, match_size] = max(match_int,[], 3);
final_size = (((match_size-1).*2)+scale_min)./2;%as radius

handles.lesion_max(handles.mask) = final_match(handles.mask);
handles.lesion_size(handles.mask) = final_size(handles.mask);
% ---
set(handles.stt_status,'String',['Watershed segmentation of each lesion. Please wait...']);drawnow;
idx = handles.lesion_max < corr_thresh;
handles.lesion_max(idx) = 0;
% --- separate all objects using a watershed
L = watershed(imcomplement(handles.lesion_max));
stats = [];% reset the stats array
stats = regionprops(L,handles.lesion_max, 'PixelValues','PixelIdxList','MaxIntensity'); % get the stats for each object
for loopR = 1:length(stats)
    thresh = stats(loopR).MaxIntensity.*int_thresh;% use a threshold of the local maximum in each object
    idx = find(stats(loopR).PixelValues > thresh);% find all the pixel values in a region above the threshold
    nidx = stats(loopR).PixelIdxList(idx);% get the linear index of the selected pixels
    handles.lesions(nidx) = stats(loopR).MaxIntensity;
    handles.bwlesions(nidx) = 1;
end
% ---
set(handles.stt_status,'String',['Extracting data for each lesion. Please wait...']);drawnow;
CC = bwconncomp(handles.bwlesions);
Istats  = regionprops(CC,(imcomplement(handles.HSIaligned(:,:,3))), 'Area', 'WeightedCentroid','MaxIntensity','MeanIntensity','MinIntensity','MajorAxisLength','MinorAxisLength');
Sstats = regionprops(CC,(handles.HSIaligned(:,:,2)), 'MaxIntensity','MeanIntensity','MinIntensity');
Hstats = regionprops(CC,(handles.HSIaligned(:,:,1)), 'MaxIntensity','MeanIntensity','MinIntensity');
Rstats = regionprops(CC,(handles.cropaligned(:,:,1)), 'MaxIntensity','MeanIntensity','MinIntensity');
Gstats = regionprops(CC,(handles.cropaligned(:,:,2)), 'MaxIntensity','MeanIntensity','MinIntensity');
Bstats = regionprops(CC,(handles.cropaligned(:,:,3)), 'MaxIntensity','MeanIntensity','MinIntensity');
Lstats = regionprops(CC,handles.leaves,'MaxIntensity');

cent = cat(1,Istats.WeightedCentroid);
handles.lesion_properties.ID(:,1) = 1:CC.NumObjects;
handles.lesion_properties.Leaf = cat(1,Lstats.MaxIntensity);
handles.lesion_properties.Area = cat(1,Istats.Area);
handles.lesion_properties.Area_mm = handles.lesion_properties.Area.*(handles.calib^2);

handles.lesion_properties.X = cent(:,1);
handles.lesion_properties.Y = cent(:,2);
handles.lesion_properties.MajorAx = cat(1,Istats.MajorAxisLength);
handles.lesion_properties.MajorAx_mm = handles.lesion_properties.MajorAx.*handles.calib;
handles.lesion_properties.MinorAx = cat(1,Istats.MinorAxisLength);
handles.lesion_properties.MinorAx_mm = handles.lesion_properties.MinorAx.*handles.calib;

handles.lesion_properties.MaxRed = cat(1,Rstats.MaxIntensity);
handles.lesion_properties.MeanRed = cat(1,Rstats.MeanIntensity);
handles.lesion_properties.MinRed = cat(1,Rstats.MinIntensity);

handles.lesion_properties.MaxGreen = cat(1,Gstats.MaxIntensity);
handles.lesion_properties.MeanGreen = cat(1,Gstats.MeanIntensity);
handles.lesion_properties.MinGreen = cat(1,Gstats.MinIntensity);

handles.lesion_properties.MaxBlue = cat(1,Bstats.MaxIntensity);
handles.lesion_properties.MeanBlue = cat(1,Bstats.MeanIntensity);
handles.lesion_properties.MinBlue = cat(1,Bstats.MinIntensity);

handles.lesion_properties.MaxHue = cat(1,Hstats.MaxIntensity);
handles.lesion_properties.MeanHue = cat(1,Hstats.MeanIntensity);
handles.lesion_properties.MinHue = cat(1,Hstats.MinIntensity);

handles.lesion_properties.MaxSat = cat(1,Sstats.MaxIntensity);
handles.lesion_properties.MeanSat = cat(1,Sstats.MeanIntensity);
handles.lesion_properties.MinSat = cat(1,Sstats.MinIntensity);

handles.lesion_properties.MaxInt = cat(1,Istats.MaxIntensity);
handles.lesion_properties.MeanInt = cat(1,Istats.MeanIntensity);
handles.lesion_properties.MinInt = cat(1,Istats.MinIntensity);

% --- use the maximum leaf intensity to normalise the lesion intensities,

for leaf = 1:length([handles.leaf_properties.ID])
    idx = find([handles.lesion_properties.Leaf] == leaf);
    handles.lesion_properties.MaxNormInt(idx,1) = handles.lesion_properties.MaxInt(idx,1)-1+handles.leaf_properties.MaxInt(leaf,1);
    handles.lesion_properties.MeanNormInt(idx,1) = handles.lesion_properties.MeanInt(idx,1)-1+handles.leaf_properties.MaxInt(leaf,1);
    handles.lesion_properties.MinNormInt(idx,1) = handles.lesion_properties.MinInt(idx,1)-1+handles.leaf_properties.MaxInt(leaf,1);
end

handles.final = handles.cropaligned;
handles.final(:,:,3) = max(handles.final(:,:,3),uint8(bwperim(handles.bwlesions)).*255);
handles.final(:,:,3) = max(handles.final(:,:,3),uint8(bwperim(handles.mask)).*255);
handles.final(:,:,1) = max(handles.final(:,:,1),uint8(bwperim(handles.mask)).*255);
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'final')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'lesion_max')));
set(handles.stt_status,'String',['Lesion analysis complete']);drawnow;
fnc_Im_display(handles)
fnc_draw_lesions(handles)

function chk_overlay_Callback(hObject, eventdata, handles)
fnc_draw_lesions(handles)

function pop_overlay_Callback(hObject, eventdata, handles)
fnc_draw_lesions(handles)

function pop_overlay_mode_Callback(hObject, eventdata, handles)
fnc_draw_lesions(handles)

function fnc_draw_lesions(handles)
if get(handles.chk_overlay, 'value') == 0
    h = findobj(handles.ax1,'type','line');
    delete(h)
    h = findobj(handles.ax1,'type','text');
    delete(h)
    set(handles.pop_overlay, 'enable','off')
else
    set(handles.pop_overlay, 'enable','on')
    options = get(handles.pop_overlay, 'String');
    optionidx = get(handles.pop_overlay, 'Value');
    overlay = options{optionidx};
    
    options = get(handles.pop_overlay_mode, 'String');
    optionidx = get(handles.pop_overlay_mode, 'Value');
    overlay_mode = options{optionidx};
    
%     options = get(handles.pop_orientation, 'String');
%     optionidx = get(handles.pop_orientation, 'Value');
%     orientation = options{optionidx};
    
    x0 = handles.lesion_properties.X;
    y0 = handles.lesion_properties.Y;
    axes(handles.ax1)
    
    h = findobj(handles.ax1,'color','r');
    delete(h); drawnow
    h = findobj(handles.ax1,'color','g');
    delete(h); drawnow
    
    options = get(handles.pop_scale_min, 'String');
    optionidx = get(handles.pop_scale_min, 'Value');
    scale_min = str2double(options{optionidx});
    
    options = get(handles.pop_scale_max, 'String');
    optionidx = get(handles.pop_scale_max, 'Value');
    scale_max = str2double(options{optionidx});
    
    switch overlay
        case {'ID'; 'Area'; 'MajorAx'; 'MinorAx'; 'Leaf'}
            overlay_mode = '';
    end
    val = eval(['handles.lesion_properties.' overlay_mode overlay]);
    
    hold on
    ra = handles.lesion_properties.MajorAx./2;
    rb = handles.lesion_properties.MinorAx./2;
    ang(1:length(ra)) = pi./2;
    C = 'r';
    ang(1:length(ra)) = pi./2;
    offset = rb;
    ellipse(ra,rb,ang,x0,y0,C,50);
    switch overlay
        case {'ID';'Area';'Red';'Green';'Blue';'Leaf'}
            text(x0+offset,y0,num2str(val, '%6.0f'),'color','g','fontunits','pixels','fontsize',12)
        otherwise
            text(x0+offset,y0,num2str(val, '%6.2f'),'color','g','fontunits','pixels','fontsize',12)
    end
end

% -------------------------------------------------------------------------
% Lesion Model
% -------------------------------------------------------------------------
function txt_aspect_Callback(hObject, eventdata, handles)

function btn_lesion_sample_Callback(hObject, eventdata, handles)
set(gcf,'DefaultAxesColorOrder',[1 0 0;0 1 0;0 0 1])
set(handles.stt_status,'String',['Select a lesion for modelling']);drawnow;
options = get(handles.pop_sign_H, 'String');
optionidx = get(handles.pop_sign_H, 'Value');
template = options{optionidx};
options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});
options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});
LT = str2double(get(handles.txt_int_thresh, 'string'));
but = 1;
n = 0;
fnc_erase_overlay(handles.axes3)
while but == 1
    [x, y, but] = ginput(1);
    if but == 3
        break
    end
    xpix = round(x);
    ypix = round(y);
    n = n+1;
    r = round(scale_max*1.5);
    lesionHSI = handles.HSI(ypix-r:ypix+r,xpix-r:xpix+r,:);
    lesionRGB = handles.crop(ypix-r:ypix+r,xpix-r:xpix+r,:);
    axes(handles.axes3)
        hold off
    imshow(lesionRGB)
    hold on
    plot(xlim,[r+1,r+1], 'r:')
    plot([r+1,r+1],ylim, 'b:')
    
    axes(handles.axes4)
    hold off
    xsect = lesionHSI(r+1,:,1:3);
    plot(squeeze(xsect))
    hold on
    xlim([0 1+(2*r)]);
    
    axes(handles.axes5)
    hold off
    ysect = lesionHSI(:,r+1,1:3);
    plot(squeeze(ysect))
    hold on
    xlim([0 1+(2*r)]);
end

% -------------------------------------------------------------------------
% Calculate additional local criterion for k-means
% -------------------------------------------------------------------------

function pop_criteria_Callback(hObject, eventdata, handles)
function pop_criteria_channel_Callback(hObject, eventdata, handles)
function pop_criteria_size_Callback(hObject, eventdata, handles)

function btn_criteria_Callback(hObject, eventdata, handles)
options = get(handles.pop_criteria, 'String');
optionidx = get(handles.pop_criteria, 'Value');
criteria = options{optionidx};

options = get(handles.pop_criteria_channel, 'String');
optionidx = get(handles.pop_criteria_channel, 'Value');
criteria_channel = options{optionidx};

options = get(handles.pop_criteria_size, 'String');
optionidx = get(handles.pop_criteria_size, 'Value');
criteria_size = str2double(options{optionidx});
nhood = ones(criteria_size);

handles.local = repmat(zeros,handles.newnrows,handles.newncols);

switch criteria_channel
    case 'Red'
        channel = 'double(handles.cropaligned(:,:,1))./255';
    case 'Green'
        channel = 'double(handles.cropaligned(:,:,2))./255';
    case 'Blue'
        channel = 'double(handles.cropaligned(:,:,3))./255';
    case 'Hue'
        channel = 'handles.HSIaligned(:,:,1)';
    case 'Saturation'
        channel = 'handles.HSIaligned(:,:,2)';
    case 'Intensity'
        channel = 'handles.HSIaligned(:,:,3)';
end
switch criteria
    case 'none'
    case 'local variance'
        f = @(x) stdfilt(eval(channel),nhood);
    case 'local range'
        f = @(x) rangefilt(eval(channel),nhood);
    case 'local entropy'
        f = @(x) entropyfilt(eval(channel),nhood);
    case 'local intensity'
        f = @(x) imfilter(eval(channel),nhood./(criteria_size.^2),'replicate');
end
switch criteria
    case 'none'
    otherwise
        handles.local = roifilt2(eval(channel),handles.mask,f);
        handles.local(handles.mask==0) = 0;
end
guidata(gcbo, handles);
set(handles.stt_status,'String','Finished local processing');drawnow;
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'local')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'lesion_max')));
fnc_Im_display(handles)


% -------------------------------------------------------------------------
% kmeans clustering
% -------------------------------------------------------------------------

function chk_Ch1_C_Callback(hObject, eventdata, handles)
function chk_Ch2_C_Callback(hObject, eventdata, handles)
function chk_Ch3_C_Callback(hObject, eventdata, handles)
function chk_L_Callback(hObject, eventdata, handles)
function chk_C_Callback(hObject, eventdata, handles)
function pop_nClust_Callback(hObject, eventdata, handles)
function pop_K_kernel_Callback(hObject, eventdata, handles)
function pop_Kdistance_Callback(hObject, eventdata, handles)
function pop_kmeans_sample_Callback(hObject, eventdata, handles)
function pop_kplot_sample_Callback(hObject, eventdata, handles)

function pop_Kmode_Callback(hObject, eventdata, handles)
options = get(handles.pop_Kmode, 'string');
optionidx = get(handles.pop_Kmode, 'value');
Kmode = options{optionidx};
switch Kmode
    case 'RGB'
        set(handles.chk_Ch1_C, 'string','R');
        set(handles.chk_Ch2_C, 'string','G');
        set(handles.chk_Ch3_C, 'string','B');
    case {'HSI'; 'enhanced'}
        set(handles.chk_Ch1_C, 'string','H');
        set(handles.chk_Ch2_C, 'string','S');
        set(handles.chk_Ch3_C, 'string','I');
end

function btn_kmeans_Callback(hObject, eventdata, handles)
options = get(handles.pop_nClust, 'String');
optionidx = get(handles.pop_nClust, 'Value');
nClust = str2double(options{optionidx});

options = get(handles.pop_kernel, 'String');
optionidx = get(handles.pop_kernel, 'Value');
kernel = str2double(options{optionidx});

options = get(handles.pop_Kmode, 'string');
optionidx = get(handles.pop_Kmode, 'value');
Kmode = options{optionidx};

options = get(handles.pop_Kdistance, 'string');
optionidx = get(handles.pop_Kdistance, 'value');
Kdistance = options{optionidx};

options = get(handles.pop_kmeans_sample, 'string');
optionidx = get(handles.pop_kmeans_sample, 'value');
sampling = str2double(options{optionidx});
% ---
handles.kmeans = repmat(uint8(0),handles.newnrows,handles.newncols);
handles.rgbkmeans = repmat(double(0),[handles.newnrows handles.newncols 3]);
offset = handles.newnrows*handles.newncols;
rgbscale = ([0 0 0; 1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1; 1 1 0]);
set(handles.stt_status,'String',['setting up arrays']);drawnow;
bwidx = find(handles.mask);
% ---
switch Kmode
    case 'RGB'
        handles.KM1 = double(handles.cropaligned(bwidx(1:sampling:end)));
        handles.KM2 = double(handles.cropaligned(bwidx(1:sampling:end)+offset));
        handles.KM3 = double(handles.cropaligned(bwidx(1:sampling:end)+2*offset));
    case 'HSI'
        handles.KM1 = handles.HSIaligned(bwidx(1:sampling:end));
        handles.KM2 = handles.HSIaligned(bwidx(1:sampling:end)+offset);
        handles.KM3 = handles.HSIaligned(bwidx(1:sampling:end)+2*offset);
    case 'enhanced'
        handles.KM1 = handles.enhanced(bwidx(1:sampling:end));
        handles.KM2 = handles.enhanced(bwidx(1:sampling:end)+offset);
        handles.KM3 = handles.enhanced(bwidx(1:sampling:end)+2*offset);        
end
temp = [];
if get(handles.chk_Ch1_C, 'value') == 1
    temp = [temp handles.KM1];
end
if get(handles.chk_Ch2_C, 'value') == 1
    temp = [temp handles.KM2];
end
if get(handles.chk_Ch3_C, 'value') == 1
    temp = [temp handles.KM3];
end
if get(handles.chk_L, 'value') == 1
    handles.KM4 = handles.lesion_max(bwidx);
    temp = [temp handles.KM4];
end
if get(handles.chk_C, 'value') == 1
    handles.KM5 = handles.local(bwidx);
    temp = [temp handles.KM5];
end
set(handles.stt_status,'String',['Calculating kmeans for ' num2str(nClust) ' regions. Please wait...']);drawnow;
[handles.ClassIdx, handles.Ccentre] = kmeans(temp,nClust, 'distance',Kdistance,'Replicates',nClust+1);
handles.kmeans(bwidx(1:sampling:end)) = handles.ClassIdx;
handles.test = handles.kmeans;
handles.RGBkmeans = ind2rgb(handles.kmeans,rgbscale);
set(handles.stt_status,'String','Finished kmeans calculation');drawnow;
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'cropaligned')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'kmeans')));
fnc_Im_display(handles)
fnc_plot_kmeans(handles)

% -------------------------------------------------------------------------
% Plots of kmeans data
% -------------------------------------------------------------------------

function btn_kplot_Callback(hObject, eventdata, handles)
fnc_plot_kmeans(handles)

function fnc_plot_kmeans(handles)
set(handles.stt_status,'String','Calculating scatter plots for kmeans. Please wait...');drawnow;
options = get(handles.pop_Kmode, 'string');
optionidx = get(handles.pop_Kmode, 'value');
Kmode = options{optionidx};
options = get(handles.pop_kplot_sample, 'string');
optionidx = get(handles.pop_kplot_sample, 'value');
sampling = str2double(options{optionidx});
switch Kmode
    case 'RGB'
        KM1label = 'Red Intensity';
        KM2label = 'Green Intensity';
        KM3label = 'Blue Intensity';
    case 'HSI'
        KM1label = 'Hue';
        KM2label = 'Sat';
        KM3label = 'Int';
    case 'enhanced'
        KM1label = 'scaled Hue';
        KM2label = 'scaled Sat';
        KM3label = 'scaled Int';        
end
KM4label = 'lesion';
KM5label = 'criteria';
cols = ([1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1; 1 1 0]);
axes(handles.axes3)
cla
hold off
scatter(handles.KM1(1:sampling:end),handles.KM3(1:sampling:end), 16, cols(handles.ClassIdx(1:sampling:end),:),'marker','.')
xlabel(KM1label)
ylabel(KM3label)
axes(handles.axes4)
cla
hold off
scatter(handles.KM1(1:sampling:end),handles.KM2(1:sampling:end), 16, cols(handles.ClassIdx(1:sampling:end),:),'marker','.')
xlabel(KM1label)
ylabel(KM2label)
axes(handles.axes5)
cla
hold off
scatter(handles.KM2(1:sampling:end),handles.KM3(1:sampling:end), 16, cols(handles.ClassIdx(1:sampling:end),:),'marker','.')
xlabel(KM2label)
ylabel(KM3label)
guidata(gcbo, handles);
set(handles.stt_status,'String','Kmeans Scatter plots complete');drawnow;


function btn_calibrate_Callback(hObject, eventdata, handles)
% prompts for two input points and the distance in mm between them
handles = guidata(gcbo);
set(handles.stt_status, 'string','Please select two calibration points');
hl = imline(handles.ax1);
pos = wait(hl);
resume(hl)
%[x y] = ginput(2);
dist = inputdlg('calibration length (mm)');
delete(hl);
handles.calib = str2double(dist{1})/sqrt((pos(1,1)-pos(2,1))^2 + (pos(1,2)-pos(2,2))^2);
set(handles.stt_status, 'string',['The calibration is ' num2str(handles.calib) ' mm per pixel']);
set(handles.stt_calibration, 'string', [num2str(handles.calib) ' mm per pixel']);
guidata(gcbo, handles);

% -------------------------------------------------------------------------
% Plotting routines
% -------------------------------------------------------------------------

function chk_log_Callback(hObject, eventdata, handles)
fnc_plot_lesions2

function chk_calib_Callback(hObject, eventdata, handles)

function btn_plot_lesions_Callback(hObject, eventdata, handles)
fnc_plot_lesions(handles)

function fnc_plot_lesions(handles)

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

nbins = length(scale_min:2:scale_max);

set(handles.stt_status,'String','Plotting graphs. Please wait...');drawnow;
if get(handles.chk_calib, 'value')
    leafareas = [handles.leaf_properties.Area_mm];
    totleaf = sum(leafareas);
    areas = [handles.lesion_properties.Area_mm];
    totlesionarea = sum(areas);
    units = '(mm^2)';
else
    leafareas = [handles.leaf_properties.Area];
    totleaf = sum(leafareas);
    areas = [handles.lesion_properties.Area];
    totlesionarea = sum(areas);
    units = '(pixels)';
end
mx = [handles.lesion_properties.MaxInt];
totlesionint = sum(mx);

lh = [handles.lesion_properties.MeanHue];
ls = [handles.lesion_properties.MeanSat];
li = [handles.lesion_properties.MeanInt];

axes(handles.axes3)
cla
hold off
if get(handles.chk_log,'value')
    hist(log(areas),25);
    xlabel(['log lesion area ' units])
else
    hist(areas,25)
    xlabel(['lesion area ' units])
end
ylabel('frequency')

axes(handles.axes4)
cla
hold off
if get(handles.chk_log,'value')
    hist(log(mx),25);
    xlabel('log max lesion int.')
else
    hist(mx,25)
    xlabel('lesion int.')
end
ylabel('frequency')

axes(handles.axes5)
cla
hold off
plot(li,mx, '*')
xlabel('mean lesion intensity')
ylabel('max lesion intensity')
set(handles.stt_status,'String',['% area = ' num2str(100*totlesionarea./totleaf) ' for ' num2str(length([handles.lesion_properties.ID])) ' lesions with total intensity ' num2str(totlesionint)]);drawnow;
guidata(gcbo, handles);

function btn_plot_lesions2_Callback(hObject, eventdata, handles)
fnc_plot_lesions2

function fnc_plot_lesions2
handles = guidata(gcf);
set(handles.stt_status,'String','Plotting graphs. Please wait...');drawnow;

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

if get(handles.chk_calib, 'value')
    areas = [handles.lesion_properties.Area_mm];
    units = '(mm^2)';
else
    areas = [handles.lesion_properties.Area];
    units = '(pixels)';
end

axes(handles.axes3)
cla
hold off
if get(handles.chk_log, 'value') == 1
    hist(log([handles.lesion_properties.MaxInt]),25);
    xlabel('log maximum lesion intensity')
else
    hist([handles.lesion_properties.MaxInt],25);
    xlabel('maximum lesion intensity')
end
ylabel('frequency')

axes(handles.axes4)
cla
hold off
if get(handles.chk_log, 'value') == 1
    hist(log([handles.lesion_properties.MeanInt]),25);
    xlabel('log average lesion intensity')
else
    hist([handles.lesion_properties.MeanInt],25);
    xlabel('average lesion intensity')
end
ylabel('frequency')

axes(handles.axes5)
cla
hold off
if get(handles.chk_log, 'value') == 1
    hist(log([handles.lesion_properties.MeanInt].*areas),25);
    xlabel('log total lesion intensity')
else
    hist([handles.lesion_properties.MeanInt].*areas,25);
    xlabel('total lesion intensity')
end
ylabel('frequency')

%set(handles.stt_status,'String',['% area = ' num2str(100*totlesionarea./totleaf) ' for ' num2str(length(handles.bwlesionsstats)) ' lesions with total intensity ' num2str(totlesionint)]);drawnow;
guidata(gcbo, handles);

function fnc_plot_convex_hull
handles = guidata(gcf);
set(handles.stt_status,'String','Plotting regions. Please wait...');drawnow;
axes(handles.ax2)
text(handles.leaf_properties.X, handles.leaf_properties.Y, num2str(handles.leaf_properties.ID),'color','k');
for leaf = 1:length([handles.leaf_properties.ID])
    hold on
    plot(handles.leaf_stats(leaf).ConvexHull(:,1), handles.leaf_stats(leaf).ConvexHull(:,2), '-g');
end
set(handles.stt_status,'String','Finished plotting');drawnow;
guidata(gcbo, handles);

function btn_plot_leaves_Callback(hObject, eventdata, handles)
fnc_plot_leaves(handles)

function fnc_plot_leaves(handles)
set(handles.stt_status,'String','Plotting graphs. Please wait...');drawnow;

axes(handles.axes3)
hold off
cla
if get(handles.chk_calib,'value')
    areas = [handles.leaf_properties.Area_mm];
    units = '(mm^2)';
else
    areas = [handles.leaf_properties.Area];
    units = '(pixels)';
end
h = bar([handles.leaf_properties.ID],diag(areas),'stacked');
for loopC = 1:length(h)
    set(h(loopC),'facecolor',handles.leaf_properties.IDColour(loopC,:)./255)
end
xlabel('leaf number')
ylabel(['leaf area ' units])
xlim([0 length(areas)+1]);

axes(handles.axes4)
cla
MeanHue = [handles.leaf_properties.MeanHue];
h =bar([handles.leaf_properties.ID],diag(MeanHue),'stacked');
for loopC = 1:length(h)
    set(h(loopC),'facecolor',handles.leaf_properties.IDColour(loopC,:)./255)
end
xlabel('leaf number')
ylabel('average colour')
xlim([0 length(MeanHue)+1]);

axes(handles.axes5)
cla
GYRatio = [handles.leaf_properties.GYRatio];
h = bar([handles.leaf_properties.ID],diag(GYRatio),'stacked');
for loopC = 1:length(h)
    set(h(loopC),'facecolor',handles.leaf_properties.IDColour(loopC,:)./255)
end
xlabel('leaf number')
ylabel('green to yellow ratio')
xlim([0 length(GYRatio)+1]);
set(handles.stt_status,'String','Finished plotting');drawnow;
guidata(gcbo, handles);
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'leaves')));
set(handles.pop_Im2_layer, 'Value', find(strcmp(get(handles.pop_Im2_layer, 'String'), 'all')));
fnc_Im_display(handles)
fnc_plot_convex_hull

% -------------------------------------------------------------------------
% Scatter plots
% -------------------------------------------------------------------------

function pop_axes3_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes3_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes3_ymode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes3_xmode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes4_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes4_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes4_ymode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes4_xmode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes5_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function pop_axes5_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function pop_axes5_ymode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function pop_axes5_xmode_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function fnc_scatter_plot(handles, naxes)
offset = handles.newnrows*handles.newncols;
axes(eval(['handles.' naxes]))
cla

options = get(eval(['handles.pop_' naxes '_x']), 'string');
optionsidx = get(eval(['handles.pop_' naxes '_x']), 'value');
x = options{optionsidx};
options = get(eval(['handles.pop_' naxes '_xmode']), 'string');
optionsidx = get(eval(['handles.pop_' naxes '_xmode']), 'value');
xmode = options{optionsidx};
options = get(eval(['handles.pop_' naxes '_y']), 'string');
optionsidx = get(eval(['handles.pop_' naxes '_y']), 'value');
y = options{optionsidx};
options = get(eval(['handles.pop_' naxes '_ymode']), 'string');
optionsidx = get(eval(['handles.pop_' naxes '_ymode']), 'value');
ymode = options{optionsidx};

names = {'Red','Green','Blue','Hue','Sat','Int'};
        cs_min = str2double(get(handles.txt_cs_min, 'string'));
        cs_max = str2double(get(handles.txt_cs_max, 'string'));
        
switch x
    case {'Area';'MajorAx';'MinorAx'}
        xmode = '';
        xlim('auto')
    case 'Leaf'
        xmode = '';
        xlim([0.5 max([handles.leaf_properties.ID])+0.5])
    case {'Red','Green','Blue'};
        xlim([0 255])
    case {'Sat','Int','NormInt'};
        xlim([0 1])
    case 'Hue'
        xlim([cs_min cs_max])
end
switch y
    case {'Area';'MajorAx';'MinorAx'}
        ymode = '';
        ylim('auto')
    case 'Leaf'
        ymode = '';
        ylim([0.5 max([handles.leaf_properties.ID])+0.5])        
    case {'Red','Green','Blue'};
        ylim([0 255])
    case {'Sat','Int','NormInt'};
        ylim([0 1])
    case 'Hue'
        ylim([cs_min cs_max])
end
if get(handles.chk_calib, 'value')==1
    switch y
        case {'Area'}
            ysuffix = '_mm';
            yunits = '(mm^2)';
        case {'MajorAx'; 'MinorAx'}
            ysuffix = '_mm';
            yunits = '(mm)';
        otherwise
            ysuffix = '';
            yunits = '';
    end
    switch x
        case {'Area'}
            xsuffix = '_mm';
            xunits = '(mm^2)';
        case {'MajorAx'; 'MinorAx'}
            xsuffix = '_mm';
            xunits = '(mm)';
        otherwise
            xsuffix = '';
            xunits = '';
    end
else
    ysuffix = '';
    xsuffix = '';
    switch y
        case {'Area';'MajorAx';'MinorAx'}
            yunits = '(pixels)';
        otherwise
            yunits = '';
    end
    switch x
        case {'Area';'MajorAx';'MinorAx'}
            xunits = '(pixels)';
        otherwise
            xunits = '';
    end
end
yval = single(eval(['[handles.lesion_properties.' ymode y ysuffix ']']));

switch xmode
    case 'hist'
        set(eval(['handles.pop_' naxes '_x']), 'enable','off')
        hist(yval,16)
        lim = ylim;
        ylim('auto');
        xlim(lim);
        switch y
            case 'Leaf'
                xlabel([ymode ' ' y ' ' yunits])
            otherwise
                xlabel(['Lesion ' ymode ' ' y ' ' yunits])
        end
        ylabel('frequency')
    otherwise
        xval = single(eval(['[handles.lesion_properties.' xmode x xsuffix ']']));
        set(eval(['handles.pop_' naxes '_x']), 'enable','on')
        scatter(xval, yval, 'r.');
        switch x
            case 'Leaf'
                xlabel([xmode ' ' x ' ' xunits])
            otherwise
                xlabel(['Lesion ' xmode ' ' x ' ' xunits])
        end
        switch y
            case 'Leaf'
                ylabel([ymode ' ' y ' ' yunits])
            otherwise
                ylabel(['Lesion ' ymode ' ' y ' ' yunits])
        end
end
% add reference lines
hold on
yidx = find(strcmp(y,names));
xidx = find(strcmp(x,names));
switch x
    case {'Red','Green','Blue','Hue','Sat'}
        %plot([handles.colour_ref(xidx,1) handles.colour_ref(xidx,1)],ylim,'b:')
        plot([handles.colour_ref(xidx,2) handles.colour_ref(xidx,2)],ylim,'g-')
        plot([handles.colour_ref(xidx,3) handles.colour_ref(xidx,3)],ylim,'m-')
    case 'Int'
        %plot([handles.colour_ref(xidx,1) handles.colour_ref(xidx,1)],ylim,'b:')
        plot([1-handles.colour_ref(xidx,2) 1-handles.colour_ref(xidx,2)],ylim,'g-')
        plot([1-handles.colour_ref(xidx,3) 1-handles.colour_ref(xidx,3)],ylim,'m-')
end
switch y
    case {'Red','Green','Blue','Hue','Sat'}
        if strcmp(xmode,'hist') == 1
            %plot([handles.colour_ref(yidx,1) handles.colour_ref(yidx,1)],ylim,'b:')
            plot([handles.colour_ref(yidx,2) handles.colour_ref(yidx,2)],ylim,'g-')
            plot([handles.colour_ref(yidx,3) handles.colour_ref(yidx,3)],ylim,'m-')
        else
            %plot(xlim,[handles.colour_ref(xidx,1) handles.colour_ref(xidx,1)],'b:')
            plot(xlim,[handles.colour_ref(yidx,2) handles.colour_ref(yidx,2)],'g-')
            plot(xlim,[handles.colour_ref(yidx,3) handles.colour_ref(yidx,3)],'m-')
        end
    case 'Int'
        if strcmp(xmode,'hist') == 1
            %plot([handles.colour_ref(yidx,1) handles.colour_ref(yidx,1)],ylim,'b:')
            plot([1-handles.colour_ref(yidx,2) 1-handles.colour_ref(yidx,2)],ylim,'g:')
            plot([1-handles.colour_ref(yidx,3) 1-handles.colour_ref(yidx,3)],ylim,'m:')
        else
            %plot(xlim,[handles.colour_ref(xidx,1) handles.colour_ref(xidx,1)],'b:')
            plot(xlim,[1-handles.colour_ref(yidx,2) 1-handles.colour_ref(yidx,2)],'g:')
            plot(xlim,[1-handles.colour_ref(yidx,3) 1-handles.colour_ref(yidx,3)],'m:')        
        end
end

% -------------------------------------------------------------------------
% Manual Editing Routines
% -------------------------------------------------------------------------
function pop_line_thickness_Callback(hObject, eventdata, handles)
function pop_colourmap_Callback(hObject, eventdata, handles)

% --- Executes on button press in btn_draw_region.
function btn_draw_region_Callback(hObject, eventdata, handles)
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'segmented')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)
fnc_draw_region(handles.segmented, 1, 0, handles);

% --- Executes on button press in btn_erase_region.
function btn_erase_region_Callback(hObject, eventdata, handles)
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'segmented')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)
fnc_draw_region(handles.segmented, 0, 0, handles);

function fnc_draw_region(BWinput, BorW, pos, handles)
handles.BWundo = BWinput;
if pos == 0
    hl = impoly(handles.ax1);
    pos = round(wait(hl));
    pos(end+1,:) = pos(1,:);
    resume(hl);
    delete(hl);
end
BW = poly2mask(pos(:,1), pos(:,2), handles.newnrows, handles.newncols);
if BorW == 1
    handles.segmented = or(BWinput, BW);
    line(round(pos(:,1)), round(pos(:,2)), 'color','g');
    n = length(handles.edits.addarea)+1;
    handles.edits.addarea{n} = pos;
else
    handles.segmented =  and(BWinput, imcomplement(BW));
    line(round(pos(:,1)), round(pos(:,2)), 'color','r');
    n = length(handles.edits.delarea)+1;
    handles.edits.delarea{n} = pos;
end
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'pre-edit')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

% --- Executes on button press in btn_erase_line.
function btn_erase_line_Callback(hObject, eventdata, handles)
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'segmented')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)
fnc_draw_line(handles.segmented, 0,0, handles);

% --- Executes on button press in btn_draw_line.
function btn_draw_line_Callback(hObject, eventdata, handles)
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'segmented')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)
fnc_draw_line(handles.segmented, 1,0, handles);

function fnc_draw_line(BWinput, BorW, pos, handles);
handles.BWundo = BWinput;
BWtemp = repmat(0, [handles.newnrows handles.newncols]);
BWtemp2 = repmat(0, [handles.newnrows handles.newncols]);
if pos == 0;
    hl = impoly(handles.ax1);
    pos = round(wait(hl));
    delete(hl);
end
[cx, cy, ci] = improfile(BWinput, pos(:,1), pos(:,2),'nearest');
idx = sub2ind([handles.newnrows handles.newncols],round(cy),round(cx));
BWtemp(idx) = 1;
options = get(handles.pop_line_thickness, 'String');
option_index = get(handles.pop_line_thickness, 'Value');
option = (str2double(options{option_index})-1);
se = strel('disk', option);
BWtemp2 = imdilate(BWtemp, se);
if BorW == 1
    handles.segmented = or(BWtemp2, BWinput);
    line(round(pos(:,1)), round(pos(:,2)), 'color','g');
    n = length(handles.edits.addline)+1;
    handles.edits.addline{n} = pos;
else
    handles.segmented = and(imcomplement(BWtemp2), BWinput);
    line(round(pos(:,1)), round(pos(:,2)), 'color','r');
    n = length(handles.edits.delline)+1;
    handles.edits.delline{n} = pos;
end
BWtemp = [];
BWtemp2 = [];
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'pre-edit')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

% --- Executes on button press in btn_select_regions.
function btn_select_regions_Callback(hObject, eventdata, handles)
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'segmented')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)
handles.BWundo = handles.segmented;
axes(handles.axes5)
handles.segmented = bwselect(handles.segmented, 4);
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'pre-edit')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

function btn_undo_Callback(hObject, eventdata, handles);
temp = handles.segmented;
handles.segmented = handles.BWundo;
handles.BWundo = temp;
guidata(gcbo, handles);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'pre-edit')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

function btn_load_edit_Callback(hObject, eventdata, handles)
[filein, pathname] = uigetfile({'*.mat', 'edit mask files'}, 'Please enter name for edit mask', 'Multiselect', 'off');
temp = load(filein);
handles.edits = temp.edits;
guidata(gcf, handles);
fnc_plot_edits;

function btn_save_edit_Callback(hObject, eventdata, handles)
edits = handles.edits;
[fout,PathName] = uiputfile('*.mat','Save mask');
[pathstr, name, ext] = fileparts(fout);
fileout = [name '.mat'];
save(fileout, 'edits');

function btn_apply_editmask_Callback(hObject, eventdata, handles)
set(handles.stt_status,'String','Calculating edit masks. Please wait...');drawnow;
handles.BWundo = handles.segmented;
for loop = 1:length(handles.edits.addline)
    handles = guidata(gcf);
    fnc_draw_line(handles.segmented, 1,handles.edits.addline{loop}, handles);
end
for loop = 1:length(handles.edits.delline)
    handles = guidata(gcf);
    fnc_draw_line(handles.segmented, 0,handles.edits.delline{loop}, handles);
end
for loop = 1:length(handles.edits.addarea)
    handles = guidata(gcf);
    fnc_draw_region(handles.segmented, 1,handles.edits.addarea{loop}, handles);
end
for loop = 1:length(handles.edits.delarea)
    handles = guidata(gcf);
    fnc_draw_region(handles.segmented, 0,handles.edits.delarea{loop}, handles);
end
handles = guidata(gcf);
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'pre-edit')));
set(handles.pop_Im2, 'Value', find(strcmp(get(handles.pop_Im2, 'String'), 'segmented')));
fnc_Im_display(handles)

function fnc_plot_edits
handles = guidata(gcf);
axes(handles.ax1)
hold on
for loop = 1:length(handles.edits.addline)
    plot(handles.edits.addline{loop}(:,1), handles.edits.addline{loop}(:,2), 'g')
end
hold on
for loop = 1:length(handles.edits.delline)
    plot(handles.edits.delline{loop}(:,1), handles.edits.delline{loop}(:,2), 'r')
end
hold on
for loop = 1:length(handles.edits.addarea)
    plot(handles.edits.addarea{loop}(:,1), handles.edits.addarea{loop}(:,2), 'c')
end
hold on
for loop = 1:length(handles.edits.delarea)
    plot(handles.edits.delarea{loop}(:,1), handles.edits.delarea{loop}(:,2), 'm')
end
guidata(gcbo, handles);


function fnc_set_up_dual_display(Im1,Im2)
handles = guidata(gcf);
% Get APIs from the scroll panels
api1 = iptgetapi(handles.hSp1);
api2 = iptgetapi(handles.hSp2);
api1.replaceImage(Im1, 'PreserveView',1)
api2.replaceImage(Im2, 'PreserveView',1)
% Synchronize left and right scroll panels
api1.setMagnification(api2.getMagnification())
api1.setVisibleLocation(api2.getVisibleLocation())
% When magnification changes on left scroll panel, tell right scroll panel
api1.addNewMagnificationCallback(api2.setMagnification);
% When magnification changes on right scroll panel, tell left scroll panel
api2.addNewMagnificationCallback(api1.setMagnification);
% When location changes on left scroll panel, tell right scroll panel
api1.addNewLocationCallback(api2.setVisibleLocation);
% When location changes on right scroll panel, tell left scroll panel
api2.addNewLocationCallback(api1.setVisibleLocation);
guidata(gcf, handles);

function btn_fit_Callback(hObject, eventdata, handles)
% --- set the image magnifcation to fit fully on screen
api1 = iptgetapi(handles.hSp1);
api2 = iptgetapi(handles.hSp2);
mag = api1.findFitMag();
api1.setMagnification(mag);
set(handles.sld_zoom,'value',mag)
set(handles.txt_zoom,'string',num2str(mag, '%4.2f'))

function btn_100_Callback(hObject, eventdata, handles)
% --- set the image magnifcation to 100%
api1 = iptgetapi(handles.hSp1);
api1.setMagnification(1);
set(handles.sld_zoom,'value',1)
set(handles.txt_zoom,'string',num2str(1))

function fnc_Im_display(handles)
fnc_Im_setup(1,handles)
fnc_Im_setup(2,handles)

function fnc_single_display(Im,Imaxis,handles)
set(handles.stt_status,'String','Setting up display. Please wait...');drawnow;
low = round(get(handles.sld_black_level, 'Value'))./handles.normalise;
high = round(get(handles.sld_white_level, 'Value'))./handles.normalise;
switch Imaxis
    case 1
        fnc_erase_overlay(handles.ax1)
        api = iptgetapi(handles.hSp1);
        api.replaceImage(Im, 'PreserveView',true,'DisplayRange', [low high])
    case 2
        fnc_erase_overlay(handles.ax2)
        api = iptgetapi(handles.hSp2);
        api.replaceImage(Im, 'PreserveView',true,'DisplayRange', [low high])
end
fnc_draw_lesions(handles)
set(handles.stt_status,'String','finished');drawnow;
guidata(gcf, handles);

function pop_Im1_Callback(hObject, eventdata, handles)
fnc_Im_setup(1,handles)

function pop_Im1_layer_Callback(hObject, eventdata, handles)
fnc_Im_setup(1,handles)

function pop_Im2_Callback(hObject, eventdata, handles)
fnc_Im_setup(2,handles)

function pop_Im2_layer_Callback(hObject, eventdata, handles)
fnc_Im_setup(2,handles)

function fnc_Im_setup(Imaxis,handles)
switch Imaxis
    case 1
        options = get(handles.pop_Im1, 'String');
        option_index = get(handles.pop_Im1, 'Value');
        Im = options{option_index};
        options = get(handles.pop_Im1_layer, 'String');
        option_index = get(handles.pop_Im1_layer, 'Value');
        Ly = options{option_index};
    case 2
        options = get(handles.pop_Im2, 'String');
        option_index = get(handles.pop_Im2, 'Value');
        Im = options{option_index};
        options = get(handles.pop_Im2_layer, 'String');
        option_index = get(handles.pop_Im2_layer, 'Value');
        Ly = options{option_index};
end
switch Ly
    case 'all'
        layer = '(:,:,:)';
    case 'layer 1'
        layer = '(:,:,1)';
    case 'layer 2'
        layer = '(:,:,2)';
    case 'layer 3'
        layer = '(:,:,3)';
    case 'invert'
        layer = '(:,:,:)';
end
switch Ly
    case 'invert'
        prefix = 'imcomplement(';
        suffix = ')';
    otherwise
        prefix = '';
        suffix = '';
end

switch Im
    case 'initial'
        name = 'handles.input';
        prefix = 'double(';
        suffix = ')./255';
    case 'crop'
        name = 'handles.crop';
        prefix = 'double(';
        suffix = ')./255';
    case 'cropaligned'
        name = 'handles.cropaligned';
        prefix = 'double(';
        suffix = ')./255';
    case 'HSI'
        name = 'handles.HSI';
    case 'HSIaligned'
        name = 'handles.HSIaligned';
    case 'segmented'
        name = 'handles.segmented';
        suffix = '.*handles.normalise';
    case 'bwaligned'
        name = 'handles.bwaligned';
        suffix = '.*handles.normalise';        
    case 'pre-edit'
        name = 'handles.BWundo';
        suffix = '.*handles.normalise';
    case 'leaves'
        name = 'handles.leavesRGB';
    case 'deveined'
        name = 'handles.deveined';
    case 'lesions'
        name = 'handles.lesions';
    case 'enhanced'
        name = 'handles.enhanced';  
    case 'lesion_max'
        name = 'handles.lesion_max';
        suffix = './max(handles.lesion_max(:))';
    case 'lesion_size'
        name = 'handles.lesion_size';
        suffix = './max(handles.lesion_size(:))';
    case 'test'
        name = 'handles.test';
    case 'Lab'
        name = 'handles.Lab';
    case 'local'
        name = 'handles.local';
        suffix = './max(handles.local(:))';
    case 'kmeans'
        name = 'handles.RGBkmeans';
    case 'filtered'
        name = 'handles.corr';
    case 'edited'
        name = 'handles.BW';
    case 'final'
        name = 'handles.final';
    case 'mask'
        name = 'handles.mask';
    case 'edit mask'
        name = 'handles.editmask';
    case 'shading'
        name = 'handles.shading';        
end
fnc_single_display(eval([prefix name layer suffix]), Imaxis, handles)

function fnc_dual_histogram(Im1,Im2,title1,title2)
handles = guidata(gcf);
[counts,x] = imhist(Im1);
axes(handles.axes3);
bar(x,counts);
title(title1)
[counts,x] = imhist(Im2);
axes(handles.axes4);
bar(x,counts);
title(title2)

function fnc_erase_overlay(axes_name)
axes(axes_name);
title ([]);
h = findobj(gca, 'Type', 'text');
delete(h);
h = findobj(gca, 'Type', 'line');
delete(h);

% -------------------------------------------------------------------------
% FILE I/O FUNCTIONS
% -------------------------------------------------------------------------

function btn_save_data_Callback(hObject, eventdata, handles)
[fout,PathName] = uiputfile('*.xlsx','Data output');
[pathstr, name, ext] = fileparts(fout);
fileout = [name '.xlsx'];
if exist(fileout) == 2
    [typ, desc, fmt] = xlsfinfo(fileout);
    n = 0;
    while any(strcmp(sheetname, desc)) == 1;
        n = n+1;
        sheetname = [sheetname '-' num2str(n)];
    end
end
set(handles.stt_status,'String','Saving data to Excel. Please wait...');drawnow;
sheetname = [handles.sheetname '_lesions'];
lesion_headings = fields(handles.lesion_properties);
lesion_data = zeros(length(handles.lesion_properties.ID),length(lesion_headings));
for loopP = 1:length(lesion_headings)
    lesion_data(:,loopP) = getfield(handles.lesion_properties,lesion_headings{loopP});    
end
xlswrite(fileout,lesion_headings',sheetname,'A1')
xlswrite(fileout,lesion_data,sheetname,'A3')

sheetname = [handles.sheetname '_leaves'];
leaf_headings = fields(handles.leaf_properties);
leaf_data = zeros(length(handles.leaf_properties.ID),length(leaf_headings));
for loopP = 1:length(leaf_headings)
    if strcmp(leaf_headings{loopP},'IDColour') == 0
    leaf_data(:,loopP) = getfield(handles.leaf_properties,leaf_headings{loopP});
    end
end
xlswrite(fileout,leaf_headings',sheetname,'A1')
xlswrite(fileout,leaf_data,sheetname,'A3')
set(handles.stt_status,'String','Data saved');drawnow;

function btn_save_image_Callback(hObject, eventdata, handles)
[fout,PathName] = uiputfile('*.tif','Data output');
[pathstr, name, ext] = fileparts(fout);
set(handles.stt_status,'String','Saving screen image. Please wait...');drawnow;
fileout = [name '_screen.tif'];
F = getframe(gcf);
imwrite(F.cdata,fileout,'tif','Compression','none','WriteMode', 'overwrite');
%print(handles.MainScreen, fileout, '-r600', '-dmeta');
%set up page
% set(gcf, 'InvertHardCopy', 'off', 'color', [1 1 1], 'RendererMode', 'Manual', 'Renderer', 'painters');
% set(gcf, 'PaperType', 'A4', 'PaperOrientation', 'landscape', 'PaperPositionMode', 'auto');
% fileout = [name '_screen'];
% print(gcf, fileout,'-r600', '-dpdf');
set(handles.stt_status,'String','Saving final image. Please wait...');drawnow;
fileout = [name '_final.tif'];
imwrite(handles.final,fileout,'tif','Compression','none','WriteMode', 'overwrite');
if isfield(handles,'kmeans')
    set(handles.stt_status,'String','Saving kmeans image. Please wait...');drawnow;
    fileout = [name '_kmeans.tif'];
    imwrite(handles.kmeans,fileout,'tif','Compression','none','WriteMode', 'overwrite');
    fileout = [name '_RGBkmeans.tif'];
    imwrite(handles.RGBkmeans,fileout,'tif','Compression','none','WriteMode', 'overwrite');
end
set(handles.stt_status,'String','Images saved');drawnow;

function btn_figure_Callback(hObject, eventdata, handles)

LeafROSprintv1r1(handles.sheetname, handles.calib, handles.input, handles.rgbkmeans, handles.ClassIndex, handles.HSI, handles.bwlesions, handles.dataout);

% -------------------------------------------------------------------------
% IMAGE DISPLAY FUNCTIONS
% -------------------------------------------------------------------------

function sld_white_level_Callback(hObject, eventdata, handles)
set(handles.txt_white_level, 'String', round(get(hObject, 'Value')));
guidata(gcbo, handles);
fnc_Im_display(handles)

function sld_black_level_Callback(hObject, eventdata, handles)
set(handles.txt_black_level, 'String', round(get(hObject, 'Value')));
guidata(gcbo, handles);
fnc_Im_display(handles)

function txt_white_level_Callback(hObject, eventdata, handles)
fnc_update_txt(handles.sld_white_level, handles.txt_white_level, handles)
fnc_Im_display(handles)

function txt_black_level_Callback(hObject, eventdata, handles)
fnc_update_txt(handles.sld_black_level, handles.txt_black_level, handles)
fnc_Im_display(handles)

% --- zoom
function sld_zoom_Callback(hObject, eventdata, handles)
set(handles.txt_zoom, 'String', handles.zoom_array(round(get(hObject, 'Value'))));
guidata(gcbo, handles);
fnc_zoom(handles)

function txt_zoom_Callback(hObject, eventdata, handles)
fnc_update_txt(handles.sld_zoom, handles.txt_zoom, handles)
fnc_zoom(handles)

function fnc_zoom(handles)
idx = get(handles.sld_zoom, 'value');
zoom = handles.zoom_array(idx);
api = iptgetapi(handles.hSp1);
api.setMagnification(zoom);

% ----
function fnc_update_txt(sld_name, txt_name, handles)
NewVal = round(str2double(get(txt_name, 'String')));
Max = get(sld_name, 'Max');
Min = get(sld_name, 'Min');
if isempty(NewVal) | (NewVal > Max) | (NewVal < Min),
    OldVal = round(get(sld_name, 'Value'));
    set(txt_name, 'String', OldVal);
else
    set(sld_name, 'Value', NewVal);
    set(txt_name, 'String', NewVal);
end

function fnc_set_slider_limits(slider, sldmin, sldmax, sldvalue, sldtext, handles)
if sldmax > 1
    set(slider, 'min', sldmin, 'max', sldmax, 'sliderstep', [1/(sldmax-sldmin) 1/(sldmax-sldmin)], 'Value', sldvalue);
    set(sldtext, 'String', sldvalue);
else
    set(slider, 'min', 1, 'max', 10, 'sliderstep', [1/9 1/9], 'Value', 1,'enable','off');
    set(sldtext, 'String', 1,'enable','off');
end

guidata(gcbo, handles);

% -------------------------------------------------------------------------
% ALL OBJECT CREATION FUNCTIONS
% -------------------------------------------------------------------------

function fnc_slider_background(hObject, usewhitebg)
if usewhitebg
    set(hObject,'BackgroundColor',[.9 .9 .9]);
else
    set(hObject,'BackgroundColor',get(0,'defaultUicontrolBackgroundColor'));
end

function fnc_textbox_background(hObject)
if ispc
    set(hObject,'BackgroundColor','white');
else
    set(hObject,'BackgroundColor',get(0,'defaultUicontrolBackgroundColor'));
end


% --- load create functions
function pop_kernel_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

% --- background create functions
function pop_back_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch1_bk_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch1_SD_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch2_bk_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch2_SD_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch3_bk_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_Ch3_SD_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_SD_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

% --- background segmentation create functions
function pop_criteria1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_C1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_C1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_criteria2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_C2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_C2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_criteria3_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_C3_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_C3_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_area_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

% function pop_orientation_CreateFcn(hObject, eventdata, handles)
% fnc_textbox_background(hObject)
function pop_sign_H_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_sign_S_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_sign_I_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_scale_min_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_scale_max_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_int_thresh_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_corr_thresh_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function txt_border_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function txt_cs_max_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_cs_min_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_cs_inc_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_T1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_T2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_T3_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_T4_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function txt_aspect_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_nClust_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_criteria_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_criteria_channel_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_criteria_size_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Kdistance_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Kmode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_K_kernel_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_kmeans_sample_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_kplot_sample_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_Im1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im1_layer_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im2_layer_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function sld_white_level_CreateFcn(hObject, eventdata, handles)
fnc_slider_background(hObject, 1);
function sld_black_level_CreateFcn(hObject, eventdata, handles)
fnc_slider_background(hObject, 1);
function txt_white_level_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function txt_black_level_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function sld_zoom_CreateFcn(hObject, eventdata, handles)
fnc_slider_background(hObject, 1);
function txt_zoom_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_overlay_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_overlay_mode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_line_thickness_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_axes3_x_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes3_y_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes4_x_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes4_y_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes5_x_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes5_y_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_axes3_ymode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes3_xmode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes4_ymode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes4_xmode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes5_ymode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_axes5_xmode_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)


function btn_to_base_Callback(hObject, eventdata, handles)
assignin('base','BW',handles.BW)
assignin('base','crop',handles.crop)
assignin('base','local',handles.local)
assignin('base','lesions',handles.lesions)
assignin('base','HSI',handles.HSI)
assignin('base','stats',handles.leaf_stats)






