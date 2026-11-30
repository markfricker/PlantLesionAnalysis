function varargout = Mgpathv1r3(varargin)
% MGPATHV1R3 M-file for Mgpathv1r3.fig
%      MGPATHV1R3, by itself, creates a new MGPATHV1R3 or raises the existing
%      singleton*.
%
%      H = MGPATHV1R3 returns the handle to a new MGPATHV1R3 or the handle to
%      the existing singleton*.
%
%      MGPATHV1R3('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MGPATHV1R3.M with the given input arguments.
%
%      MGPATHV1R3('Property','Value',...) creates a new MGPATHV1R3 or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before LeafLabv1r1_OpeningFunction gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to Mgpathv1r3_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help Mgpathv1r3

% Last Modified by GUIDE v2.5 02-Sep-2011 16:24:14

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @Mgpathv1r3_OpeningFcn, ...
    'gui_OutputFcn',  @Mgpathv1r3_OutputFcn, ...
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


% --- Executes just before Mgpathv1r3 is made visible.
function Mgpathv1r3_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to Mgpathv1r3 (see VARARGIN)

% Choose default command line output for Mgpathv1r3
handles.output = hObject;
% sets position of window in the middle of the screen
set(gcf, 'Units','pixels');
figpos = get(gcf, 'position');
set(0,'Units','pixels')
screen = get(0,'ScreenSize');
figpos([1 2]) = [round((screen(3)-figpos(3))/2) round((screen(4)-figpos(4))/2)];
set(gcf, 'Position', figpos);
handles.calib = 1;
set(handles.chk_invert, 'value',0);
set(handles.chk_subsample, 'value',1);
set(handles.pop_criteria1,'value', 3);
set(handles.chk_C1, 'value',1);
set(handles.chk_C2, 'value',0);
set(handles.chk_C3, 'value',0);

set(handles.txt_C1, 'string', 1);
set(handles.txt_C2, 'string', 1);
set(handles.txt_C3, 'string', 1);

set(handles.txt_T1, 'string',0.15);
set(handles.txt_T2, 'string', 0.18);
set(handles.txt_T3, 'string', 0.19);
set(handles.txt_T4, 'string', 0.22);

set(handles.txt_cs_min, 'string', 0.12);
set(handles.txt_cs_max, 'string', 0.25);
set(handles.txt_cs_inc, 'string', 0.005);

handles.back = repmat(double(0),[6 1]);
handles.sd = repmat(double(0),[6 1]);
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
fnc_update_back(handles)
fnc_set_up_dual_display(handles.blank,handles.blank)
fnc_setup_colour_scale(handles)

% UIWAIT makes Mgpathv1r3 wait for user response (see UIRESUME)
% uiwait(handles.MainScreen);


% --- Outputs from this function are returned to the command line.
function varargout = Mgpathv1r3_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in btn_load.
function btn_load_Callback(hObject, eventdata, handles)
set(gcf, 'pointer', 'watch');
[handles.fname, pathname] = uigetfile({'*.jpg', 'jpg files';'*.tif','tif files'}, 'Pick an image for processing', 'Multiselect', 'off');
[pathstr,handles.sheetname, ext] = fileparts(handles.fname);
set(handles.stt_fname,'String',handles.fname);drawnow;
cd(pathname);%update the current directory
if isequal(handles.fname,0)
    errordlg('File missing','File error')
else
    set(handles.stt_status,'String','Loading image. Please wait...');drawnow;
    handles.input = imread(handles.fname); %read in image
    [handles.nrows handles.ncols handles.nchannels] = size(handles.input);
    [handles.newnrows handles.newncols handles.nchannels] = size(handles.input);
    fnc_dual_display(handles.input,handles.blank)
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
function chk_invert_Callback(hObject, eventdata, handles)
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
if get(handles.chk_invert, 'value') == 0;
    tempcrop = handles.input(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3), :);
else
    tempcrop = imcomplement(handles.input(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3), :));
end
if get(handles.chk_subsample, 'value') == 1;
    handles.xyinc = (kernel+1)/2;
    handles.newnrows = floor(size(tempcrop,1)/handles.xyinc);
    handles.newncols = floor(size(tempcrop,2)/handles.xyinc);
    handles.crop = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
    for channel = 1:3
        temp = wiener2(tempcrop(:,:,channel),[kernel kernel]);
        handles.crop(:,:,channel) = imresize(temp,[handles.newnrows, handles.newncols]);
    end
else
    handles.newnrows = size(tempcrop,1);
    handles.newncols = size(tempcrop,2);
    handles.crop = repmat(uint8(0), [handles.newnrows handles.newncols handles.nchannels]);
    handles.crop = tempcrop;
end
tempcrop = [];
% set up all the image arrays that will be needed
%handles.Lab = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
handles.HSI = repmat(double(0), [handles.newnrows handles.newncols handles.nchannels]);
%handles.GBIm = zeros(handles.newnrows, handles.newncols);
%handles.GRIm = zeros(handles.newnrows, handles.newncols);
%handles.RBIm = zeros(handles.newnrows, handles.newncols);
handles.selected = repmat(false,handles.newnrows,handles.newncols);
handles.BW = repmat(false,handles.newnrows,handles.newncols);
handles.BWundo = repmat(false,handles.newnrows,handles.newncols);

%handles.mask = zeros(handles.newnrows,handles.newncols);
%handles.maskBW = repmat(false,handles.newnrows,handles.newncols);
%handles.editmask = repmat(false,handles.newnrows,handles.newncols);
%handles.IIm = zeros(handles.newnrows, handles.newncols);

%handles.edited = zeros(handles.newnrows, handles.newncols);

% set(handles.stt_status,'String',['Converting to Lab and HSI colour space. Please wait...']);drawnow;
% cform = makecform('srgb2lab'); %set up a colour transform to L*a*b space
% handles.Lab = applycform(handles.crop, cform);
% handles.HSI = rgb2hsv(handles.crop);
% guidata(gcbo, handles);
% set(handles.stt_status,'String','Displaying original and Lab image');drawnow;
% fnc_dual_display(handles.crop,handles.HSI)

handles.labelRGB = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
handles.plants = repmat(single(0),handles.newnrows,handles.newncols);
% --- convert to colorspace
set(handles.stt_status,'String',['Converting to HSI colour space. Please wait...']);drawnow;
%cform = makecform('srgb2lab'); %set up a colour transform to L*a*b space
%handles.Lab = applycform(handles.crop, cform);
handles.HSI = rgb2hsv(handles.crop);
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying cropped and HSI image');drawnow;
fnc_dual_display(handles.crop,handles.HSI)
set(handles.pop_Im2, 'value',2)


% -------------------------------------------------------------------------
% Shading correction
% -------------------------------------------------------------------------
function btn_shading_Callback(hObject, eventdata, handles)
temp1 = handles.HSI(1:10:end, 1:10:end, 3); % subsample the image to save computation time
% --- set-up image arrays
mask = repmat(false,size(temp1));
temp2 = repmat(double(0),size(temp1));
temp3 = repmat(double(0),[handles.newnrows handles.newncols]);
temp4 = repmat(double(0),[handles.newnrows handles.newncols]);
temp5 = repmat(double(0),[handles.newnrows handles.newncols]);
% --
thresh = graythresh(temp1); % automatically threshold the intensity channel
mask = imerode(im2bw(temp1,thresh), ones(5)); % dilate the mask to cover leaf boundaries
temp2 = roifill(temp1,~mask); % calculate filled background for each channel
temp2 = imfilter(temp2, ones(15)./225, 'symmetric'); % smooth the mask image
maxt2 = -1./max(temp2(:));
temp3 = imresize(temp2, [handles.newnrows handles.newncols], 'bicubic');% resize correction image
temp4 = imlincomb(maxt2,temp3,2); % normalise correction factor to one
temp5 = immultiply(handles.HSI(:,:,3),temp4); % apply divisional correction
handles.HSI(:,:,3) = temp5;% reconstruct the 8-bit intensity channel
fnc_dual_display(handles.crop,handles.HSI)
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying original and shading corrected image');drawnow;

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
fnc_update_back(handles)


function btn_back_Callback(hObject, eventdata, handles)
set(handles.stt_status,'String','Please set a rectangle for the background');drawnow;
axes(handles.ax1)
hr = imrect;
pos = round(wait(hr));
resume(hr);
delete(hr);
handles.back(1,1) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.sd(1,1) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.back(2,1) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.sd(2,1) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.back(3,1) = mean2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.sd(3,1) = std2(handles.crop(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.back(4,1) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.sd(4,1) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),1));
handles.back(5,1) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.sd(5,1) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),2));
handles.back(6,1) = mean2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
handles.sd(6,1) = std2(handles.HSI(pos(2):pos(2)+pos(4), pos(1):pos(1)+pos(3),3));
set(gcf,'Pointer','arrow')
guidata(gcbo, handles);
fnc_update_back(handles)

function fnc_update_back(handles)
% --- update text boxes
options = get(handles.pop_back, 'string');
optionidx = get(handles.pop_back, 'value');
colourscale = options{optionidx};
switch colourscale
    case 'RGB'
        set(handles.stt_Ch1_bk, 'string','R');
        set(handles.stt_Ch2_bk, 'string','G');
        set(handles.stt_Ch3_bk, 'string','B');
        set(handles.txt_Ch1_bk, 'string', num2str(handles.back(1,1), '%4.2f'));
        set(handles.txt_Ch1_SD, 'string', num2str(handles.sd(1,1), '%4.2f'));
        set(handles.txt_Ch2_bk, 'string', num2str(handles.back(2,1), '%4.2f'));
        set(handles.txt_Ch2_SD, 'string', num2str(handles.sd(2,1), '%4.2f'));
        set(handles.txt_Ch3_bk, 'string', num2str(handles.back(3,1), '%4.2f'));
        set(handles.txt_Ch3_SD, 'string', num2str(handles.sd(3,1), '%4.2f'));
        set(handles.stt_status, 'string', ['red back : ' num2str(handles.back(1,1), '%4.2f') ' green back: ' num2str(handles.back(2,1), '%4.2f') ' blue back: ' num2str(handles.back(3,1), '%4.2f')]);drawnow;
    case 'HSI'
        set(handles.stt_Ch1_bk, 'string','H');
        set(handles.stt_Ch2_bk, 'string','S');
        set(handles.stt_Ch3_bk, 'string','I');
        set(handles.txt_Ch1_bk, 'string', num2str(handles.back(4,1), '%4.3f'));
        set(handles.txt_Ch1_SD, 'string', num2str(handles.sd(4,1), '%4.4f'));
        set(handles.txt_Ch2_bk, 'string', num2str(handles.back(5,1), '%4.3f'));
        set(handles.txt_Ch2_SD, 'string', num2str(handles.sd(5,1), '%4.4f'));
        set(handles.txt_Ch3_bk, 'string', num2str(handles.back(6,1), '%4.3f'));
        set(handles.txt_Ch3_SD, 'string', num2str(handles.sd(6,1), '%4.4f'));
        set(handles.stt_status, 'string', ['hue back : ' num2str(handles.back(4,1), '%4.2f') ' saturation back: ' num2str(handles.back(5,1), '%4.2f') ' intensity back: ' num2str(handles.back(6,1), '%4.2f')]);drawnow;
end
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


%function chk_area_Callback(hObject, eventdata, handles)
function txt_area_Callback(hObject, eventdata, handles)
function chk_area_Callback(hObject, eventdata, handles)

function btn_leaf_segmentation_Callback(hObject, eventdata, handles)
C1 = fnc_criteria_setup(handles, 1);
C2 = fnc_criteria_setup(handles, 2);
C3 = fnc_criteria_setup(handles, 3);
chk1 = num2str(get(handles.chk_C1, 'value'));
chk2 = num2str(get(handles.chk_C2, 'value'));
chk3 = num2str(get(handles.chk_C3, 'value'));
nC = bin2dec([chk3 chk2 chk1]);
handles.idx = [];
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
handles.BW = false(handles.newnrows,handles.newncols);
handles.BW(handles.idx) = 1;
if get(handles.chk_area, 'value') == 1
    handles.BW = bwareaopen(handles.BW, str2double(get(handles.txt_area,'string')));    
end
handles.BW = imfill(handles.BW, 'holes');
handles.BW = imerode(handles.BW, ones(5));
handles.BW = medfilt2(handles.BW, [5 5]);
%handles.BW = bwmorph(handles.BW,'shrink',5);
handles.BW = bwmorph(handles.BW,'spur');
guidata(gcbo, handles);
fnc_dual_display(handles.BW, handles.HSI(:,:,3))
set(handles.pop_Im2, 'value',3)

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
        bk = handles.back(1,1);
        sd = handles.sd(1,1);
        scale = 255;
    case 'green'
        name = 'handles.crop(:,:,2)';
        bk = handles.back(2,1);
        sd = handles.sd(2,1);
        scale = 255;
    case 'blue'
        name = 'handles.crop(:,:,3)';
        bk = handles.back(3,1);
        sd = handles.sd(3,1);
        scale = 255;
    case 'hue'
        name = 'handles.HSI(:,:,1)';
        bk = handles.back(4,1);
        sd = handles.sd(4,1);
        scale = 1;
    case 'saturation'
        name = 'handles.HSI(:,:,2)';
        bk = handles.back(5,1);
        sd = handles.sd(5,1);
        scale = 1;
    case 'intensity'
        name = 'handles.HSI(:,:,3)';
        bk = handles.back(6,1);
        sd = handles.sd(6,1);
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

function btn_get_sample_Callback(hObject, eventdata, handles)
%fnc_single_display(handles.crop, 1)
set(handles.stt_status,'String','Please select a small sample region');drawnow;
axes(handles.ax1)
h = findobj('type','line');
delete(h)
hold on
type = get(gcf,'selectiontype');
n = 0;
cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));
cs_inc = str2double(get(handles.txt_cs_inc, 'string'));
handles.hbins = (cs_min:cs_inc:cs_max);
while strcmp(type,'alt')==0
    set(gcf,'Pointer','crosshair')
    k = waitforbuttonpress;
    type = get(gcf,'selectiontype');
    if strcmp(type,'alt')
        break
    end
    n=n+1;
    point1 = get(gca,'CurrentPoint');    % button down detected
    finalRect = rbbox;                   % return figure units
    point2 = get(gca,'CurrentPoint');    % button up detected
    point1 = point1(1,1:2);              % extract x and y
    point2 = point2(1,1:2);
    pos = min(point1,point2);             % calculate locations
    offset = abs(point1-point2);         % and dimensions
    x = [pos(1) pos(1)+offset(1) pos(1)+offset(1) pos(1) pos(1)];
    y = [pos(2) pos(2) pos(2)+offset(2) pos(2)+offset(2) pos(2)];
    hold on
    plot(x,y,'color', handles.gcolor(n,:))
    temp = handles.HSI(pos(2):pos(2)+offset(2), pos(1):pos(1)+offset(1), 1);
    sample(:,n) = (hist(temp(:),handles.hbins))';
    fnc_plot_colour(handles, sample)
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
hold on
plot([T1 T1],[1 cs_sz(4)], 'color','k')
plot([T2 T2],[1 cs_sz(4)], 'color','k')
plot([T1 T2],[cs_sz(4)./2 cs_sz(4)./2], 'k','linewidth',2)
plot([T3 T3],[1 cs_sz(4)], 'color','k')
plot([T4 T4],[1 cs_sz(4)], 'color','k')
plot([T3 T4],[cs_sz(4)./2 cs_sz(4)./2], 'k','linewidth',2)
guidata(gcf, handles);

function btn_analyse_colour_Callback(hObject, eventdata, handles)
fnc_setup_colour_scale(handles)
set(handles.stt_status,'String','Calculating stats. Please wait...');drawnow;
handles.bwidx = find(handles.BW);
handles.leaves = bwlabel(handles.BW,8);
handles.labelRGB = label2rgb(handles.leaves);
fnc_single_display(handles.labelRGB, 2)
set(handles.pop_Im2, 'value', 5);

% -- now get the stats
CC = bwconncomp(handles.leaves);
handles.bwstats = regionprops(CC,(handles.HSI(:,:,1)), 'area','perimeter','centroid', ...
    'ConvexHull','MajorAxisLength','MinorAxisLength','PixelIdxList', 'MeanIntensity','PixelValues');
cs_min = str2double(get(handles.txt_cs_min, 'string'));
cs_max = str2double(get(handles.txt_cs_max, 'string'));
cs_inc = str2double(get(handles.txt_cs_inc, 'string'));
T1 = str2double(get(handles.txt_T1, 'string'));
T2 = str2double(get(handles.txt_T2, 'string'));
T3 = str2double(get(handles.txt_T3, 'string'));
T4 = str2double(get(handles.txt_T4, 'string'));
handles.hbins = (cs_min:cs_inc:cs_max);
handles.freq = [];
for leaf = 1:CC.NumObjects
    values = handles.bwstats(leaf).PixelValues;
    temp = hist(values,handles.hbins);
    Y = length(find(values >= T1 & values <= T2));
    G = length(find(values >= T3 & values <= T4));
    handles.bwstats(leaf).YGRatio = (Y-G)./(G+Y);
    handles.freq(:,leaf) = temp;
    handles.bwstats(leaf).MeanColour = mean([values]);
    [mx md] = max(temp);
    handles.bwstats(leaf).ModeColour = md;
    handles.bwstats(leaf).Kurtosis = kurtosis(temp);
    handles.bwstats(leaf).Skew = skewness(temp);
    handles.bwstats(leaf).Spectrum = temp;
end
set(handles.stt_status,'String','Finished analysis');drawnow;
guidata(gcbo, handles);
fnc_plot_convex_hull
fnc_plot_colour(handles, handles.freq)

function btn_plot_colours_Callback(hObject, eventdata, handles)
fnc_plot_colour(handles, handles.freq)

function fnc_plot_colour(handles, data)
axes(handles.axes3)
hold off
T1 = str2double(get(handles.txt_T1, 'string'));
T2 = str2double(get(handles.txt_T2, 'string'));
T3 = str2double(get(handles.txt_T3, 'string'));
T4 = str2double(get(handles.txt_T4, 'string'));
stairs(handles.hbins,data);
xlim([min(handles.hbins) max(handles.hbins)]);

hold on
plot([T1 T1],ylim, 'k:');
plot([T2 T2],ylim, 'k:');
plot([T3 T3],ylim, 'k:');
plot([T4 T4],ylim, 'k:');
hold off
% ---
nleaves = 1:size(data,2);
mn = mean(data);
[mx md] = max(data);
kurt = kurtosis(data);
skew = skewness(data);
axes(handles.axes4)
plot(mn,skew, 'r*')
text(mn,skew,num2cell(nleaves),'VerticalAlignment','middle', 'HorizontalAlignment','left','color','k','fontsize',10)
xlabel('mean colour')
ylabel('skewness')
axes(handles.axes5)
plot(handles.hbins(md),kurt, 'b*')
text(handles.hbins(md),kurt,num2cell(nleaves),'VerticalAlignment','middle', 'HorizontalAlignment','left','color','k','fontsize',10)
xlabel('mode colour')
ylabel('kurtosis')
xlim([min(handles.hbins(md))-0.01 max(handles.hbins(md))+0.01]);

% -------------------------------------------------------------------------
% Lesion detection
% -------------------------------------------------------------------------
function pop_orientation_Callback(hObject, eventdata, handles)

function chk_lesion_S_Callback(hObject, eventdata, handles)
function chk_lesion_I_Callback(hObject, eventdata, handles)
function chk_lesion_H_Callback(hObject, eventdata, handles)
function pop_sign_S_Callback(hObject, eventdata, handles)
function pop_sign_I_Callback(hObject, eventdata, handles)
function pop_sign_H_Callback(hObject, eventdata, handles)

function pop_combine_Callback(hObject, eventdata, handles)

function pop_scale_min_Callback(hObject, eventdata, handles)
function pop_scale_max_Callback(hObject, eventdata, handles)
function txt_LT_Callback(hObject, eventdata, handles)


function btn_lesions_Callback(hObject, eventdata, handles)
options = get(handles.pop_orientation, 'String');
optionidx = get(handles.pop_orientation, 'Value');
orientation = options{optionidx};

options = get(handles.pop_sign_H, 'String');
optionidx = get(handles.pop_sign_H, 'Value');
sign_H = options{optionidx};

options = get(handles.pop_sign_S, 'String');
optionidx = get(handles.pop_sign_S, 'Value');
sign_S = options{optionidx};

options = get(handles.pop_sign_I, 'String');
optionidx = get(handles.pop_sign_I, 'Value');
sign_I = options{optionidx};

options = get(handles.pop_combine, 'String');
optionidx = get(handles.pop_combine, 'Value');
combine = options{optionidx};

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

LT = str2double(get(handles.txt_LT, 'string'));
aspect = str2double(get(handles.txt_aspect, 'string'));

% --- set up arrays
handles.lesion_max = repmat(single(0),handles.newnrows,handles.newncols);
handles.lesion_size = repmat(single(0),handles.newnrows,handles.newncols);

if get(handles.chk_lesion_H,'value') == 1
    match_H = repmat(single(0), [handles.newnrows handles.newncols 1+scale_max-scale_min]);
    best_match_H = repmat(single(0), [handles.newnrows handles.newncols]);
    best_size_H = repmat(single(0), [handles.newnrows handles.newncols]);
end
if get(handles.chk_lesion_S,'value') == 1
    match_S = repmat(single(0), [handles.newnrows handles.newncols 1+scale_max-scale_min]);
    best_match_S = repmat(single(0), [handles.newnrows handles.newncols]);
    best_size_S = repmat(single(0), [handles.newnrows handles.newncols]);
end
if get(handles.chk_lesion_I,'value') == 1
    match_I = repmat(single(0), [handles.newnrows handles.newncols 1+scale_max-scale_min]);
    best_match_I = repmat(single(0), [handles.newnrows handles.newncols]);
    best_size_I = repmat(single(0), [handles.newnrows handles.newncols]);
end

switch combine
    case 'sum'
        final_match = repmat(single(0), [handles.newnrows handles.newncols]);
    case 'product'
        final_match = repmat(single(0), [handles.newnrows handles.newncols]);
end

final_size = repmat(single(0), [handles.newnrows handles.newncols]);
handles.lesion_properties = [];
n = 0;
for scale = scale_min:2:scale_max
    n = n+1;
    set(handles.stt_status,'String',['Processing scale' num2str(scale) ' of' num2str(scale_max)]);drawnow;
    %ksize = round(scale.*3);%kernel needs to be 3 times bigger than the object to get the full mexican hat filter
    ksize = scale;
    % --- positive kernel
    pkernel = del2(-fspecial('gaussian',[ksize ksize],ksize./6.67));%sets up a mexican hat filter
    pkernel = imresize(pkernel,[ksize./aspect ksize],'bicubic');%resize and change aspect ratio
    pkernel = pkernel./max(pkernel(:));%normalise the kernel to a maximum of one
    pkernel = pkernel./ksize;%adjust weight to give comparable correlation
    nkernel = del2(fspecial('gaussian',[ksize ksize],ksize./6.67));
    nkernel = imresize(nkernel,[ksize./aspect ksize],'bicubic');
    nkernel = nkernel./abs(min(nkernel(:)));
    nkernel = nkernel./ksize;
    weight = sum(sum(pkernel>0));
    switch orientation
        case 'vertical'
            pkernel = pkernel';
            nkernel = nkernel';
    end
    axes(handles.axes5)
    hold off
    imshow(pkernel, [])
    if get(handles.chk_lesion_H,'value') == 1
        switch sign_H
            case 'pos'
                match_H(:,:,n) = imfilter(handles.HSI(:,:,1), pkernel./weight, 'replicate','corr');
            case 'neg'
                match_H(:,:,n) = imfilter(handles.HSI(:,:,1), nkernel./weight, 'replicate','corr');
        end
    end
    if get(handles.chk_lesion_S,'value') == 1
        switch sign_S
            case 'pos'
                match_S(:,:,n) = imfilter(handles.HSI(:,:,2), pkernel./weight, 'replicate','corr');
            case 'neg'
                match_S(:,:,n) = imfilter(handles.HSI(:,:,2), nkernel./weight, 'replicate','corr');
        end
    end
    if get(handles.chk_lesion_I,'value') == 1
        switch sign_I
            case 'pos'
                match_I(:,:,n) = imfilter(handles.HSI(:,:,3), pkernel./weight, 'replicate','corr');
            case 'neg'
                match_I(:,:,n) = imfilter(handles.HSI(:,:,3), nkernel./weight, 'replicate','corr');
        end
    end
end

if get(handles.chk_lesion_H,'value') == 1
    [best_match_H best_size_H] = max(match_H,[], 3);
end
if get(handles.chk_lesion_S,'value') == 1
    [best_match_S best_size_S] = max(match_S,[], 3);
end
if get(handles.chk_lesion_I,'value') == 1
    [best_match_I best_size_I] = max(match_I,[], 3);
end
switch combine
    case 'sum'
        if get(handles.chk_lesion_H,'value') == 1
            final_match = imadd(final_match,best_match_H);
            final_size = imadd(final_size,single(best_size_H));
        end
        if get(handles.chk_lesion_S,'value') == 1
            final_match = final_match + best_match_S;
            final_size = final_size + best_size_S;
        end
        if get(handles.chk_lesion_I,'value') == 1
            final_match = final_match + best_match_I;
            final_size = final_size + best_size_I;
        end
    case 'product'
        if get(handles.chk_lesion_H,'value') == 1
            final_match = final_match .* best_match_H;
            final_size = final_size + best_size_H;
        end
        if get(handles.chk_lesion_S,'value') == 1
            final_match = final_match .* best_match_S;
            final_size = final_size + best_size_S;
        end
        if get(handles.chk_lesion_I,'value') == 1
            final_match = final_match .* best_match_I;
            final_size = final_size + best_size_I;
        end
        
end

handles.lesion_max(handles.bwidx) = final_match(handles.bwidx);
handles.lesion_size(handles.bwidx) = (scale_min+(final_size(handles.bwidx)-1))./6.67;

handles.lesion_idx = find(imregionalmax(handles.lesion_max));
idx2 = handles.lesion_max(handles.lesion_idx)<=graythresh(handles.lesion_max).*LT;
handles.lesion_idx(idx2) = [];
handles.lesion_properties(:,1) = handles.lesion_size(handles.lesion_idx);
handles.lesion_properties(:,2) = handles.lesion_max(handles.lesion_idx);
handles.lesion_properties(:,3) = handles.HSI(handles.lesion_idx);
handles.lesion_properties(:,4) = handles.HSI((handles.newnrows.*handles.newncols) + handles.lesion_idx);
handles.lesion_properties(:,5) = handles.HSI((handles.newnrows.*handles.newncols.*2) + handles.lesion_idx);

handles.bwlesions = im2bw(handles.lesion_max,graythresh(handles.lesion_max).*LT) & handles.BW;
CC = bwconncomp(handles.bwlesions);
handles.bwlesionsstats = regionprops(CC,(1-handles.HSI(:,:,3)), 'area', 'meanintensity');
for leaf = 1:max(handles.leaves(:))
    temp = false(handles.newnrows, handles.newncols);
    temp(handles.bwstats(leaf).PixelIdxList) = 1;
    lesionsperleaf = handles.bwlesions & temp;
    
    CC2 = bwconncomp(lesionsperleaf);
    stats = regionprops(CC2,(1-handles.HSI(:,:,3)), 'Area', 'MeanIntensity');
    handles.bwstats(leaf).LesionNo = CC2.NumObjects;
    handles.bwstats(leaf).LesionArea = sum([stats.Area]);
    handles.bwstats(leaf).LesionIntensity = sum([stats.MeanIntensity]);
end
handles.final = handles.crop;
handles.final(:,:,3) = max(handles.final(:,:,3),uint8(bwperim(handles.bwlesions)).*255);
options = get(handles.pop_Im1, 'String');
set(handles.pop_Im1, 'Value', find(strcmp(get(handles.pop_Im1, 'String'), 'lesion max')));
guidata(gcbo, handles);
fnc_Im_setup(1)
%fnc_draw_lesions(handles)

function fnc_draw_lesions(handles)
[y x] = ind2sub(size(handles.lesion_max),handles.lesion_idx);

axes(handles.ax1)
h = findobj(handles.ax1,'color','r');
delete(h); drawnow

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

hold on
area = handles.lesion_properties(:,1);
scatter(x,y,area,'r')


% -------------------------------------------------------------------------
% Lesion Model
% -------------------------------------------------------------------------
function txt_aspect_Callback(hObject, eventdata, handles)

function btn_model_Callback(hObject, eventdata, handles)
set(gcf,'DefaultAxesColorOrder',[1 0 0;0 1 0;0 0 1])
set(handles.stt_status,'String',['Select a lesion for modelling']);drawnow;
options = get(handles.pop_orientation, 'String');
optionidx = get(handles.pop_orientation, 'Value');
orientation = options{optionidx};
options = get(handles.pop_sign_H, 'String');
optionidx = get(handles.pop_sign_H, 'Value');
template = options{optionidx};
options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});
options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});
options = get(handles.pop_orientation, 'String');
optionidx = get(handles.pop_orientation, 'Value');
orientation = options{optionidx};
LT = str2double(get(handles.txt_LT, 'string'));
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

function dummy
switch orientation
    case {'both', 'horiz'}
        axes(handles.axes4)
    case 'vert'
        axes(handles.axes5)
end
nsigma = 0;
naspect = 0;
nscale = 0;
maxcorr = [];
for scale = scale_min:2:scale_max
    nscale = round(1+(scale-scale_min));
    sigma = scale./6.67;
    set(handles.stt_status,'String',['processing scale : ' num2str(scale) '. Please wait...']); drawnow
    for aspect = 1:0.2:2
        naspect = round(1+(aspect-1)*5);
        %for sigma = 2:0.2:3
        %   nsigma = round(1+(sigma - 2)*5);
        pkernel = del2(-fspecial('gaussian',[ksize ksize],ksize./6.67));%sets up a mexican hat filter
        pkernel = imresize(pkernel,[ksize./aspect ksize],'bicubic');%resize and change aspect ratio
        pkernel = pkernel./max(pkernel(:));%normalise the kernel to a maximum of one
        pkernel = pkernel./ksize;
        nkernel = del2(fspecial('gaussian',[ksize ksize],ksize./6.67));
        nkernel = imresize(nkernel,[ksize./aspect ksize],'bicubic');
        nkernel = nkernel./abs(min(nkernel(:)));
        nkernel = nkernel./ksize;
        
        
        %xcorr = imfilter(lesionHSI(:,:,3),kernel,'replicate');
        switch orientation
            case 'vertical'
                %temp = imfilter(handles.leaf,kernel,'replicate');
                nxcorr = normxcorr2(pkernel, handles.leaf);
            case 'horizontal'
                %temp = imfilter(handles.leaf,kernel','replicate');
                nxcorr = normxcorr2(pkernel',handles.leaf);
            case 'both'
                %temp = imfilter(handles.leaf,kernel,'replicate');
                temp = normxcorr2(pkernel,handles.leaf);
                handles.lesions = max(temp,handles.lesions);
                %temp = imfilter(handles.leaf,kernel','replicate');
                nxcorr = normxcorr2(pkernel',handles.leaf);
        end;
        maxcorr(nscale,naspect,nsigma) = max(nxcorr(:));
        xsect = kernel(:,1+round(size(kernel,2)./2));
        xsect = xsect*50+0.5;
        offset = round((r+1-length(xsect)./2));
        plot(offset:length(xsect)+offset-1,xsect, 'm:')
        xlim([0 1+(2*r)]);
        %end
    end
end
assignin('base','mxcorr',maxcorr)
[v idx] = max(maxcorr(:));
[mxs mxa mxsi] = ind2sub(size(maxcorr),idx);
mxscale = 1*(mxs-1) + scale_min;
mxaspect = 0.2*(mxa-1) + 1;
mxsigma = 0.2*(mxsi-1) + 2;
set(handles.txt_sigma, 'string',mxsigma);
set(handles.txt_aspect, 'string',mxaspect);
set(handles.stt_status,'String',['max correlation : ' num2str(v) ' at scale : ' num2str(mxscale) ', aspect : ' num2str(mxaspect) ' and sigma : ' num2str(mxsigma)]);drawnow;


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
temp = repmat(zeros,handles.newnrows,handles.newncols);
temp2 = repmat(zeros,handles.newnrows,handles.newncols);
offset = handles.newnrows*handles.newncols;
mask = imerode(handles.BW, ones(5));
switch criteria_channel
    case 'Red'
        channel = 'handles.crop(:,:,1)';
    case 'Green'
        channel = 'handles.crop(:,:,2)';
    case 'Blue'
        channel = 'handles.crop(:,:,3)';
    case 'Hue'
        channel = 'handles.HSI(:,:,1)';
    case 'Saturation'
        channel = 'handles.HSI(:,:,2)';
    case 'Intensity'
        channel = 'handles.HSI(:,:,3)';
end
switch criteria
    case 'none'
        handles.local = [];
    case 'local variance'
        f = @(x) stdfilt(eval(channel),nhood);
        temp = roifilt2(eval(channel),mask,f);
        temp(mask==0) = 0;
        temp2 =imfill(temp);
        handles.local = temp;
    case 'local range'
        f = @(x) rangefilt(eval(channel),nhood);
        temp = roifilt2(eval(channel),mask,f);
        temp(mask==0) = 0;
        temp2 = imfill(temp);
        handles.local = temp2;
    case 'local entropy'
        f = @(x) single(entropyfilt(eval(channel),nhood));
        temp = roifilt2(eval(channel),mask,f);
        temp(mask==0) = 0;
        temp2 =imfill(temp);
        handles.local = temp2;
    case 'local intensity'
        if max(max(eval(channel))) > 1
            f = @(x) imfilter(eval(channel),nhood./(criteria_size.^2),'replicate');
        else
            f = @(x) imfilter(eval(channel).*255,nhood./(criteria_size.^2),'replicate');
        end
        temp = roifilt2(eval(channel),mask,f);
        temp(handles.BW==0) = 0;
        temp2 =imfill(temp);
        handles.local = temp2;
end

handles.final = cat(3,handles.crop(:,:,1), handles.crop(:,:,2), handles.local.*255/max(handles.local(:)));
fnc_single_display(handles.local, 1)
set(handles.stt_status,'String','Finished local processing');drawnow;
guidata(gcbo, handles);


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

function pop_Kmode_Callback(hObject, eventdata, handles)
options = get(handles.pop_Kmode, 'string');
optionidx = get(handles.pop_Kmode, 'value');
Kmode = options{optionidx};
switch Kmode
    case 'RGB'
        set(handles.chk_Ch1_C, 'string','R');
        set(handles.chk_Ch2_C, 'string','G');
        set(handles.chk_Ch3_C, 'string','B');
    case 'HSI'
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
options = get(handles.pop_criteria, 'string');
optionidx = get(handles.pop_criteria, 'value');
C4 = options{optionidx};

% ---
handles.kmeans = repmat(single(0),handles.newnrows,handles.newncols);
handles.rgbkmeans = repmat(single(0),[handles.newnrows handles.newncols 3]);
offset = handles.newnrows*handles.newncols;
rgbscale = ([0 0 0; 1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1; 1 1 0]);
colormap(rgbscale(1:nClust+1,:));
cols = ['r' 'g' 'b' 'c' 'm' 'y'];
set(handles.stt_status,'String',['setting up arrays']);drawnow;
switch Kmode
    case 'RGB'
        KM1 = handles.crop(handles.bwidx);
        KM2 = handles.crop(handles.bwidx+offset);
        KM3 = handles.crop(handles.bwidx+2*offset);
    case 'HSI'
        KM1 = handles.HSI(handles.bwidx);
        KM2 = handles.HSI(handles.bwidx+offset);
        KM3 = handles.HSI(handles.bwidx+2*offset);
end
KM4 = handles.lesions(handles.bwidx);
KM5 = handles.local(handles.bwidx);
temp = [];
if get(handles.chk_Ch1_C, 'value') == 1
    temp = [temp KM1];
end
if get(handles.chk_Ch2_C, 'value') == 1
    temp = [temp KM2];
end
if get(handles.chk_Ch3_C, 'value') == 1
    temp = [temp KM3];
end
if get(handles.chk_L, 'value') == 1
    temp = [temp KM4];
end
if get(handles.chk_C, 'value') == 1
    temp = [temp KM5];
end
temp = single(temp);
set(handles.stt_status,'String',['Calculating kmeans for ' num2str(nClust) ' regions. Please wait...']);drawnow;
[handles.ClassIndex, handles.Ccentre] = kmeans(temp,nClust, 'distance',Kdistance,'Replicates',nClust+1);
handles.kmeans(handles.bwidx) = handles.ClassIndex;
handles.rgbkmeans = ind2rgb(handles.kmeans,rgbscale);
guidata(gcbo, handles);

Caxis([0 nClust]);

axes(handles.axes3)
cla
hold off
axes(handles.axes4)
cla
hold off
axes(handles.axes5)
cla
hold off
for loopR = 1:nClust
    V1 = KM1(handles.ClassIndex==loopR);
    V2 = KM2(handles.ClassIndex==loopR);
    V3 = KM3(handles.ClassIndex==loopR);
    V4 = KM4(handles.ClassIndex==loopR);
    V5 = KM5(handles.ClassIndex==loopR);
    axes(handles.axes3)
    plot(V1(1:10:end),V3(1:10:end), 'Marker', '.', 'MarkerFaceColor', cols(loopR), 'MarkerEdgeColor', cols(loopR), 'MarkerSize', 12, 'LineStyle', 'none')
    hold on
    axes(handles.axes4)
    plot(V1(1:10:end),V4(1:10:end), 'Marker', '.', 'MarkerFaceColor', cols(loopR), 'MarkerEdgeColor', cols(loopR), 'MarkerSize', 12, 'LineStyle', 'none')
    hold on
    axes(handles.axes5)
    plot(V4(1:10:end),V5(1:10:end), 'Marker', '.', 'MarkerFaceColor', cols(loopR), 'MarkerEdgeColor', cols(loopR), 'MarkerSize', 12, 'LineStyle', 'none')
    hold on
end
axes(handles.axes3)
plot(handles.Ccentre(:,1),handles.Ccentre(:,3),'ko', 'MarkerSize', 16)
for loopR = 1:nClust
    text(double(handles.Ccentre(loopR,1)),double(handles.Ccentre(loopR,3)),num2str(loopR), 'HorizontalAlignment','center','VerticalAlignment','middle')
end
xlim([min(V1(:)) max(V1(:))]);
ylim([min(V3(:)) max(V3(:))]);
xlabel('Colour plane a')
ylabel('Color plane c')
axes(handles.axes4)
%plot(handles.Ccentre(:,1),handles.Ccentre(:,4),'ko', 'MarkerSize', 16)
% for loopR = 1:nClust
%     text(double(handles.Ccentre(loopR,1)),double(handles.Ccentre(loopR,4)),num2str(loopR), 'HorizontalAlignment','center','VerticalAlignment','middle')
% end
xlim([min(V1(:)) max(V1(:))]);
ylim([min(V4(:)) max(V4(:))]);
xlabel('Colour plane a')
ylabel('Local criteria')
axes(handles.axes5)
% plot(handles.Ccentre(:,3),handles.Ccentre(:,4),'ko', 'MarkerSize', 16)
% %plot(handles.Ccentre(:,2),handles.Ccentre(:,3),'kx', 'MarkerSize', 16)
% for loopR = 1:nClust
% text(double(handles.Ccentre(loopR,3)),double(handles.Ccentre(loopR,4)),num2str(loopR), 'HorizontalAlignment','center','VerticalAlignment','middle')
% end
xlim([min(V4(:)) max(V4(:))]);
ylim([min(V5(:)) max(V5(:))]);
xlabel('lesions')
ylabel('local critera')
guidata(gcbo, handles);
set(handles.stt_status,'String','Displaying Hue and kmeans image');
fnc_dual_display(handles.crop,handles.rgbkmeans)

% -------------------------------------------------------------------------
% Histograms of output data
% -------------------------------------------------------------------------

function btn_histograms_Callback(hObject, eventdata, handles)
options = get(handles.pop_nClust, 'String');
optionidx = get(handles.pop_nClust, 'Value');
nClust = str2double(options{optionidx});
options = get(handles.pop_kernel, 'String');
optionidx = get(handles.pop_kernel, 'Value');
kernel = str2double(options{optionidx});
calib = handles.calib*kernel;
offset = handles.newnrows*handles.newncols;
h = handles.HSI(handles.bwidx)./max(handles.HSI(handles.bwidx));
s = handles.HSI(handles.bwidx+offset);
v = handles.HSI(handles.bwidx+2*offset);
l = handles.lesions(handles.bwidx)./max(handles.lesions(handles.bwidx));
c = handles.local(handles.bwidx)./max(handles.local(handles.bwidx));
hedges = [0:0.1:1];
cols = ['r' 'g' 'b' 'c' 'm' 'y'];
for loopR = 1:nClust
    th = h(handles.ClassIndex==loopR);
    ts = l(handles.ClassIndex==loopR);
    tv = c(handles.ClassIndex==loopR);
    handles.dataout(loopR,:) = [loopR,length(th),length(th).*calib.^2,mean(th), mean(ts),mean(tv),sum(tv)];
    Hhist(:,loopR) = hist(th, hedges);
    Shist(:,loopR) = hist(ts, hedges);
    Vhist(:,loopR) = hist(tv, hedges);
end
axes(handles.axes3)
hold off
bar(hedges,Hhist, 'group')
Title('Hue')
xlim([0 1]);
axes(handles.axes4)
hold off
bar(hedges,Shist, 'group')
Title('lesions')
xlim([0 1]);
axes(handles.axes5)
hold off
bar(hedges,Vhist, 'group')
Title('local')
xlim([0 1]);
rgbscale = ([1 0 0; 0 1 0; 0 0 1; 0 1 1; 1 0 1; 1 1 0]);
colormap(rgbscale(1:nClust,:));
set(handles.stt_status,'String','Finished histograms');drawnow;

guidata(gcbo, handles);

%function btn_segment_Callback(hObject, eventdata, handles)

% -------------------------------------------------------------------------
% Filtering routines
% -------------------------------------------------------------------------



% function btn_wiener_Callback(hObject, eventdata, handles)
% options = get(handles.pop_kernel, 'String');
% optionidx = get(handles.pop_kernel, 'Value');
% wkernel = str2double(options{optionidx});
% set(handles.stt_status,'String','Wiener filtering underway. Please wait...');drawnow;
%
% if get(handles.chk_subsample, 'value') == 1;
%     handles.xyinc = (wkernel+1)/2;
%     handles.newnrows = floor(handles.nrows/handles.xyinc);
%     handles.newncols = floor(handles.ncols/handles.xyinc);
% else
%     handles.newnrows = handles.nrows;
%     handles.newncols = handles.ncols;
% end
% % set up all the image arrays that will be needed
% handles.mask = zeros(handles.newnrows,handles.newncols);
% handles.maskBW = repmat(false,handles.newnrows,handles.newncols);
% handles.editmask = repmat(false,handles.newnrows,handles.newncols);
% handles.weiner = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
% handles.selected = repmat(false,handles.newnrows,handles.newncols);
% handles.GBIm = zeros(handles.newnrows, handles.newncols);
% handles.GRIm = zeros(handles.newnrows, handles.newncols);
% handles.RBIm = zeros(handles.newnrows, handles.newncols);
% handles.IIm = zeros(handles.newnrows, handles.newncols);
% handles.BW = repmat(false,handles.newnrows,handles.newncols);
% handles.BWundo = repmat(false,handles.newnrows,handles.newncols);
% handles.edited = zeros(handles.newnrows, handles.newncols);
% handles.labelRGB = repmat(single(0), [handles.newnrows handles.newncols handles.nchannels]);
% handles.plants = repmat(single(0),handles.newnrows,handles.newncols);
% for channel = 1:3
%     temp = wiener2(handles.input(:,:,channel),[wkernel wkernel]);
%     handles.wiener(:,:,channel) = imresize(temp,[handles.newnrows, handles.newncols]);
% end
% set(handles.stt_status,'string', ['Finished filtering. Image size : ' num2str(handles.newncols) 'x' num2str(handles.newnrows)]);drawnow;
% set(handles.pop_Im2, 'value',2)
% guidata(gcbo, handles);
% fnc_dual_display(handles.wiener,handles.wiener);
% % --- set the image maginifcation to fit fully on screen
% api1 = iptgetapi(handles.hSp1);
% api2 = iptgetapi(handles.hSp2);
% mag = api1.findFitMag();
% api1.setMagnification(mag);

% function btn_boundaries_Callback(hObject, eventdata, handles)
% fnc_boundaries
%
% function fnc_boundaries
% handles = guidata(gcf);
% % --- set the image maginifcation to fit fully on screen
% api1 = iptgetapi(handles.hSp1);
% api2 = iptgetapi(handles.hSp2);
% mag = api1.findFitMag();
% api1.setMagnification(mag);
% % --- get a rectangle that encloses the tray
% set(handles.stt_status,'String','Please set a rectangle that encloses the tray');drawnow;
% axes(handles.ax1)
% hr = imrect;
% handles.boundaries = round(wait(hr));
% resume(hr);
% delete(hr);
% set(handles.stt_status,'String','Boundaries established');drawnow;
% guidata(gcbo, handles);
%
% function pop_array_size_Callback(hObject, eventdata, handles)
% options = get(handles.pop_array_size, 'String');
% optionidx = get(handles.pop_array_size, 'Value');
% array_size = options{optionidx};
% switch array_size
%     case'6 x 4'
%         handles.xnum = 6; handles.ynum = 4;
%     case '3 x 4'
%         handles.xnum = 3; handles.ynum = 4;
%     case '4 x 3'
%         handles.xnum = 4; handles.ynum = 3;
%     case 'other'
%         asz = inputdlg({'Enter x size:','Enter y size:'},'Size of array',1);
%         handles.xnum = str2double(asz{1});
%         handles.ynum = str2double(asz{2});
% end;
% guidata(gcbo, handles);
% fnc_setup_mask
%
% function btn_setup_mask_Callback(hObject, eventdata, handles)
% fnc_setup_mask
%
% function fnc_setup_mask
% handles = guidata(gcf);
% % --- define the sub-rectangles for each pot
% handles.maskBW = repmat(true,handles.newnrows,handles.newncols);
% set(handles.stt_status,'String','Setting up a mask for each pot. Please wait...');drawnow;
% hint = handles.boundaries(3)./handles.xnum;
% vint = handles.boundaries(4)./handles.ynum;
% x = round(handles.boundaries(1):hint:handles.boundaries(1)+handles.boundaries(3));
% y = round(handles.boundaries(2):vint:handles.boundaries(2)+handles.boundaries(4));
% handles.maskBW(:,x) = 0;
% handles.maskBW(y,:) = 0;
% handles.maskBW = imclearborder(handles.maskBW);
% handles.maskBW = bwmorph(handles.maskBW,'erode',16);
% handles.mask = bwlabel(handles.maskBW,4);
% handles.labelRGB = label2rgb(handles.mask);
% guidata(gcbo, handles);
% set(handles.stt_status,'String','Mask established');drawnow;
% fnc_single_display(handles.labelRGB,2)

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
% Scatter plots
% -------------------------------------------------------------------------

function pop_axes3_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes3_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes3')

function pop_axes4_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes4_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes4')

function pop_axes5_x_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function pop_axes5_y_Callback(hObject, eventdata, handles)
fnc_scatter_plot(handles,'axes5')

function fnc_scatter_plot(handles, naxes)
offset = handles.newnrows*handles.newncols;
axes(eval(['handles.' naxes]))
cla
options = {'handles.crop(handles.bwidx(1:50:end))';'handles.crop(handles.bwidx(1:50:end)+offset)'; 'handles.crop(handles.bwidx(1:50:end)+2*offset)'; ...
    'handles.HSI(handles.bwidx(1:50:end))' ; 'handles.HSI(handles.bwidx(1:50:end)+offset)';'handles.HSI(handles.bwidx(1:50:end)+2*offset)'; ...
    'handles.lesions(handles.bwidx(1:50:end))'; 'handles.local(handles.bwidx(1:50:end))'};
optionsidx = get(eval(['handles.pop_' naxes '_x']), 'value');
X = options{optionsidx};
optionsidx = get(eval(['handles.pop_' naxes '_y']), 'value');
Y = options{optionsidx};
scatter(eval(X), eval(Y), 'r.');




% -------------------------------------------------------------------------
% Manual Editing Routines
% -------------------------------------------------------------------------
function pop_line_thickness_Callback(hObject, eventdata, handles)
function pop_colourmap_Callback(hObject, eventdata, handles)

% --- Executes on button press in btn_draw_region.
function btn_draw_region_Callback(hObject, eventdata, handles)
fnc_draw_region(handles.BW, 1, 0, handles);

% --- Executes on button press in btn_erase_region.
function btn_erase_region_Callback(hObject, eventdata, handles)
fnc_draw_region(handles.BW, 0, 0, handles);

function fnc_draw_region(BWinput, BorW, pos, handles)
axes(handles.ax1)
handles.BWoutput = BWinput;
if pos == 0
    hl = impoly(handles.ax1);
    pos = round(wait(hl));
    pos(end+1,:) = pos(1,:);
    resume(hl);
    delete(hl);
end
BW = poly2mask(pos(:,1), pos(:,2), handles.newnrows, handles.newncols);
if BorW == 1
    handles.BW = or(BWinput, BW);
    line(round(pos(:,1)), round(pos(:,2)), 'color','g');
    n = length(handles.edits.addarea)+1;
    handles.edits.addarea{n} = pos;
else
    handles.BW =  and(BWinput, imcomplement(BW));
    line(round(pos(:,1)), round(pos(:,2)), 'color','r');
    n = length(handles.edits.delarea)+1;
    handles.edits.delarea{n} = pos;
end
set(handles.pop_Im2, 'value',4)
guidata(gcbo, handles);
fnc_single_display(handles.BW,2)


% --- Executes on button press in btn_erase_line.
function btn_erase_line_Callback(hObject, eventdata, handles)
fnc_draw_line(handles.BW, 0,0, handles);

% --- Executes on button press in btn_draw_line.
function btn_draw_line_Callback(hObject, eventdata, handles)
fnc_draw_line(handles.BW, 1,0, handles);

function fnc_draw_line(BWinput, BorW, pos, handles);
axes(handles.ax1)
BWoutput = BWinput;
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
    handles.BW = or(BWtemp2, BWinput);
    line(round(pos(:,1)), round(pos(:,2)), 'color','g');
    n = length(handles.edits.addline)+1;
    handles.edits.addline{n} = pos;
else
    handles.BW = and(imcomplement(BWtemp2), BWinput);
    line(round(pos(:,1)), round(pos(:,2)), 'color','r');
    n = length(handles.edits.delline)+1;
    handles.edits.delline{n} = pos;
end
BWtemp = [];
BWtemp2 = [];
set(handles.pop_Im2, 'value',4)
guidata(gcbo, handles);
fnc_single_display(handles.BW,2)


% --- Executes on button press in btn_select_regions.
function btn_select_regions_Callback(hObject, eventdata, handles)
fnc_single_display(handles.BW,1)
axes(handles.ax1)
handles.BWundo = handles.BW;
[BWoutput, handles.idx] = BWselect(handles.BW, 4);
handles.BW = BWoutput;
guidata(gcbo, handles);
fnc_single_display(handles.BW,2)
set(handles.pop_Im2, 'value',3)

function btn_undo_Callback(hObject, eventdata, handles);
temp = handles.BW;
handles.BW = handles.BWundo;
guidata(gcbo, handles);
fnc_dual_display(handles.BW, temp)
set(handles.pop_Im1, 'value',3)
set(handles.pop_Im2, 'value',4)

function btn_load_edit_Callback(hObject, eventdata, handles)
[filein, pathname] = uigetfile({'*.mat', 'edit mask files'}, 'Please enter name for edit mask', 'Multiselect', 'off');
temp = load(filein);
handles.edits = temp.edits;
guidata(gcf, handles);
fnc_plot_edits;

function btn_save_edit_Callback(hObject, eventdata, handles)
edits = handles.edits;
[fout,PathName] = uiputfile('*.mat','Save mask');
[pathstr, name, ext, versn] = fileparts(fout);
fileout = [name '.mat'];
save(fileout, 'edits');

function btn_apply_editmask_Callback(hObject, eventdata, handles)
set(handles.stt_status,'String','Calculating edit masks. Please wait...');drawnow;
temp = handles.BW;
for loop = 1:length(handles.edits.addline)
    handles = guidata(gcf);
    fnc_draw_line(handles.BW, 1,handles.edits.addline{loop}, handles);
end
for loop = 1:length(handles.edits.delline)
    handles = guidata(gcf);
    fnc_draw_line(handles.BW, 0,handles.edits.delline{loop}, handles);
end
for loop = 1:length(handles.edits.addarea)
    handles = guidata(gcf);
    fnc_draw_region(handles.BW, 1,handles.edits.addarea{loop}, handles);
end
for loop = 1:length(handles.edits.delarea)
    handles = guidata(gcf);
    fnc_draw_region(handles.BW, 0,handles.edits.delarea{loop}, handles);
end
handles = guidata(gcf);
handles.BWundo = temp;
fnc_single_display(handles.BW,2)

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



function btn_plot_lesions_Callback(hObject, eventdata, handles)
%fnc_plot_convex_hull
fnc_plot_lesions

function fnc_plot_lesions
handles = guidata(gcf);
set(handles.stt_status,'String','Plotting graphs. Please wait...');drawnow;

leafareas = [handles.bwstats.Area];
totleaf = sum(leafareas);
areas = [handles.bwlesionsstats.Area];
totlesionarea = sum(areas);
wtint = [handles.bwlesionsstats.MeanIntensity];
totlesionint = sum(wtint);

options = get(handles.pop_scale_min, 'String');
optionidx = get(handles.pop_scale_min, 'Value');
scale_min = str2double(options{optionidx});

options = get(handles.pop_scale_max, 'String');
optionidx = get(handles.pop_scale_max, 'Value');
scale_max = str2double(options{optionidx});

nbins = length(scale_min:2:scale_max);

sz = handles.lesion_properties(:,1);
mx = handles.lesion_properties(:,2);
lh = handles.lesion_properties(:,3);
ls = handles.lesion_properties(:,4);
li = handles.lesion_properties(:,5);

axes(handles.axes3)
cla
hold off
%hist(log(areas),25);
hist(sz,nbins)
xlabel('long ellipse radius')
%xlabel('log lesion area')
ylabel('frequency')

axes(handles.axes4)
cla
hold off
%hist(wtint,25);
hist(li,25);
xlabel('peak lesion intensity')
%xlabel('average lesion intensity')
ylabel('frequency')

axes(handles.axes5)
cla
hold off
plot(sz,li, '*')
%totint = log(wtint.*areas);
%hist(totint,25);
%xlabel('log total lesion intensity')
%ylabel('frequency')

set(handles.stt_status,'String',['% area = ' num2str(100*totlesionarea./totleaf) ' for ' num2str(length(handles.bwlesionsstats)) ' lesions with total intensity ' num2str(totlesionint)]);drawnow;
guidata(gcbo, handles);

function fnc_plot_convex_hull
handles = guidata(gcf);
set(handles.stt_status,'String','Plotting regions. Please wait...');drawnow;
axes(handles.ax2)
for n = 1:length(handles.bwstats)
    hold on
    text(handles.bwstats(n).Centroid(1),handles.bwstats(n).Centroid(2),num2str(n),'color','k');
    plot(handles.bwstats(n).ConvexHull(:,1), handles.bwstats(n).ConvexHull(:,2), '-g');
end
set(handles.stt_status,'String','Finished plotting');drawnow;
guidata(gcbo, handles);

function btn_plot_leaves_Callback(hObject, eventdata, handles)
fnc_plot_graphs

function fnc_plot_graphs
handles = guidata(gcf);
set(handles.stt_status,'String','Plotting graphs. Please wait...');drawnow;
axes(handles.axes3)
cla
areas = [handles.bwstats(1:end).Area];
bar(areas*handles.calib^2);
xlabel('plant number')
ylabel('area (mm^2)')
xlim([0 length(areas)+1]);
axes(handles.axes4)
cla
MeanHue = [handles.bwstats(1:end).MeanIntensity];
bar(MeanHue);
xlabel('plant number')
ylabel('average colour')
xlim([0 length(MeanHue)+1]);
axes(handles.axes5)
cla
YGRatio = [handles.bwstats(1:end).YGRatio];
bar(YGRatio);
xlabel('plant number')
ylabel('yellow to green ratio')
xlim([0 length(YGRatio)+1]);
% scatter([handles.bwstats(1:end).Area]*handles.calib^2, [handles.bwstats(1:end).Perimeter]*handles.calib, 'ro');
% for n = 1:length(handles.bwstats)
%     text(handles.bwstats(n).Area*handles.calib^2, handles.bwstats(n).Perimeter*handles.calib,['  ' num2str(n)], 'fontsize',8)
% end
% xlabel('area (mm^2)')
% ylabel('perimeter (mm)')
% axes(handles.axes5)
% cla
% scatter([handles.bwstats(1:end).MajorAxisLength]*handles.calib, [handles.bwstats(1:end).EquivDiameter]*handles.calib, 'go');
% for n = 1:length(handles.bwstats)
%     text(handles.bwstats(n).MajorAxisLength*handles.calib, handles.bwstats(n).EquivDiameter*handles.calib,['  ' num2str(n)], 'fontsize',8)
% end
% xlabel('major axis length (mm)')
% ylabel('equivalent diameter (mm)')
set(handles.stt_status,'String','Finished plotting');drawnow;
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

function btn_100_Callback(hObject, eventdata, handles)
% --- set the image magnifcation to 100%
api1 = iptgetapi(handles.hSp1);
api1.setMagnification(1);

function fnc_dual_display(Im1,Im2)
handles = guidata(gcf);
fnc_single_display(Im1,1)
fnc_single_display(Im2,2)

function fnc_single_display(Im,Imaxis)
handles = guidata(gcf);
set(handles.stt_status,'String','Setting up display. Please wait...');drawnow;
switch Imaxis
    case 1
        fnc_erase_overlay(handles.ax1)
        api = iptgetapi(handles.hSp1);
        api.replaceImage(Im, 'PreserveView',1)
    case 2
        fnc_erase_overlay(handles.ax2)
        api = iptgetapi(handles.hSp2);
        api.replaceImage(Im, 'PreserveView',1)
end
set(handles.stt_status,'String','finished');drawnow;
guidata(gcf, handles);

function pop_Im1_Callback(hObject, eventdata, handles)
fnc_Im_setup(1)

function pop_Im1_layer_Callback(hObject, eventdata, handles)
fnc_Im_setup(1)

function pop_Im2_Callback(hObject, eventdata, handles)
fnc_Im_setup(2)

function pop_Im2_layer_Callback(hObject, eventdata, handles)
fnc_Im_setup(2)

function fnc_Im_setup(Imaxis)
handles = guidata(gcbo);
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
    case 'crop'
        name = 'handles.crop';
    case 'HSI'
        name = 'handles.HSI';
    case 'Lab'
        name = 'handles.Lab';
    case 'local'
        name = 'handles.local';
        suffix = './max(handles.local(:))';
    case 'lesion max'
        name = 'handles.lesion_max';
        suffix = './max(handles.lesion_max(:))';
    case 'lesion size'
        name = 'handles.lesion_size';
        suffix = './max(handles.lesion_size(:))';
    case 'kmeans'
        name = 'handles.rgbkmeans';
    case 'filtered'
        name = 'handles.corr';
    case 'segmented'
        name = 'handles.BW';
    case 'edited'
        name = 'handles.BW';
    case 'final'
        name = 'handles.final';
    case 'mask'
        name = 'handles.mask';
    case 'edit mask'
        name = 'handles.editmask';
end
fnc_single_display(eval([prefix name layer suffix]), Imaxis)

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
sheetname = handles.sheetname;
[fout,PathName] = uiputfile('*.xlsx','Data output');
[pathstr, name, ext, versn] = fileparts(fout);
fileout = [name '.xlsx'];
if exist(fileout) == 2
    [typ, desc, fmt] = xlsfinfo(fileout);
    n = 0;
    while any(strcmp(sheetname, desc)) == 1;
        n = n+1;
        sheetname = [sheetname '-' num2str(n)];
    end
end
%xlswrite(fileout,{'Region','No. pixels','area mm2','mean Hue','mean Saturation','mean Brightness', 'total intensity'},sheetname,'A1')
%xlswrite(fileout,[handles.dataout],sheetname,'A2')
xlswrite(fileout,{'Leaf','Area','Mean Hue','Mode Hue', 'YG Ratio', 'Hue Skew','Hue Kurtosis', 'No. Lesions', 'Lesion Area' 'Lesion Intensity'},sheetname,'B1')
xlswrite(fileout,{'Mean'},sheetname,'A2')
xlswrite(fileout,{'Stdev'},sheetname,'A3')
summary = cat(2,length(handles.bwstats),mean([handles.bwstats.Area]),mean([handles.bwstats.MeanColour]), mean([handles.bwstats.ModeColour]), mean([handles.bwstats.YGRatio]), ...
    mean([handles.bwstats.Skew]), mean([handles.bwstats.Kurtosis]), mean([handles.bwstats.LesionNo]), mean([handles.bwstats.LesionArea]),mean([handles.bwstats.LesionIntensity]));
xlswrite(fileout,summary,sheetname,'B2')
stdev = cat(2,length(handles.bwstats),std([handles.bwstats.Area]),std([handles.bwstats.MeanColour]), std([handles.bwstats.ModeColour]), std([handles.bwstats.YGRatio]), ...
    std([handles.bwstats.Skew]), std([handles.bwstats.Kurtosis]), std([handles.bwstats.LesionNo]), std([handles.bwstats.LesionArea]),std([handles.bwstats.LesionIntensity]));
xlswrite(fileout,stdev,sheetname,'B3')
xlswrite(fileout,{'Leaf','Area','Mean Hue','Mode Hue', 'YG Ratio', 'Hue Skew','Hue Kurtosis', 'No. Lesions', 'Lesion Area' 'Lesion Intensity'},sheetname,'B5')
data = cat(2,[1:length(handles.bwstats)]',[handles.bwstats.Area]',[handles.bwstats.MeanColour]', [handles.bwstats.ModeColour]', [handles.bwstats.YGRatio]', ...
    [handles.bwstats.Skew]', [handles.bwstats.Kurtosis]', [handles.bwstats.LesionNo]', [handles.bwstats.LesionArea]',[handles.bwstats.LesionIntensity]');
xlswrite(fileout,data,sheetname,'B6')


function btn_save_image_Callback(hObject, eventdata, handles)
[fout,PathName] = uiputfile('*.tif','Data output');
[pathstr, name, ext, versn] = fileparts(fout);
fileout = [name '_kmeans.tif'];
%F = getframe(handles.MainScreen, [410 479 1051 512]);
%pic = F.cdata;
imwrite(handles.rgbkmeans,fileout,'tif','Compression','none','WriteMode', 'overwrite');
fileout = [name '_bf.tif'];
imwrite(imcomplement(handles.crop),fileout,'tif','Compression','none','WriteMode', 'overwrite');

function btn_figure_Callback(hObject, eventdata, handles)

LeafROSprintv1r1(handles.sheetname, handles.calib, handles.input, handles.rgbkmeans, handles.ClassIndex, handles.HSI, handles.bwidx, handles.dataout);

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
function chk_area_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)

function pop_orientation_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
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
function txt_LT_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_combine_CreateFcn(hObject, eventdata, handles)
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

function pop_Im1_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im1_layer_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im2_CreateFcn(hObject, eventdata, handles)
fnc_textbox_background(hObject)
function pop_Im2_layer_CreateFcn(hObject, eventdata, handles)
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


function btn_to_base_Callback(hObject, eventdata, handles)
assignin('base','BW',handles.BW)
assignin('base','crop',handles.crop)
assignin('base','local',handles.local)
assignin('base','lesions',handles.lesions)
assignin('base','HSI',handles.HSI)
assignin('base','stats',handles.bwstats)






