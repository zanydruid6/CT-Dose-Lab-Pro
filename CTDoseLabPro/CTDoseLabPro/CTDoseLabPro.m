function CTDoseLabPro()
%CTDOSELABPRO  CT Dose Lab Pro - virtual CT physics laboratory.
%
%   A research-grade simulator for CT dose / image-quality / detectability
%   studies on five REAL de-identified CT slices plus a QA phantom.
%
%     Scan          polychromatic physics, noise, FBP / SIRT+TV, noise map
%     Quality       MTF (edge), NPS (2-realisation subtraction), CTDIvol, SSDE
%     Detectability NPW observer d' and contrast-detail curve
%     Dose Lab      low-dose series (100% ... 6%) with post-denoisers
%     Dual-Energy   80/140 kV decomposition, virtual monoenergetic images
%     Sweeps        automated mAs / kVp / views optimisation
%
%   REQUIREMENTS   MATLAB R2021a+, Image Processing Toolbox
%   RUN            >> CTDoseLabPro
%
%   Educational simulator: absolute dose and attenuation values are
%   simplified models, not for clinical use.

root = fileparts(mfilename('fullpath'));
addpath(root);
sdir = fullfile(root,'samples');

%% ------------------------------------------------------------------ theme
C.bg   = [0.047 0.055 0.075];   C.card = [0.090 0.102 0.133];
C.card2 = [0.125 0.141 0.184];  C.fg   = [0.93 0.95 0.98];
C.dim  = [0.60 0.65 0.73];      C.acc  = [0.30 0.76 0.97];
C.acc2 = [0.98 0.64 0.27];      C.good = [0.40 0.87 0.60];
C.bad  = [0.98 0.42 0.42];

%% ------------------------------------------------------------ sample table
names  = {'QA phantom','Head: lesion','Abdomen','Skull base','Lumbar spine','Thoracic spine','Import slice'};
files  = {'','sample1_head_hypodense.mat','sample2_abdomen_pancreas.mat', ...
          'sample3_head_skullbase.mat','sample4_lumbar_spine.mat','sample5_thoracic_spine.mat',''};
S = struct('idx',1,'obj',[],'R',[],'M',[],'mtfRef',[],'mtfKey','', ...
           'userFile','','dual',[],'lab',[],'sw',[]);
H = struct();  rc = 0;  rh = cell(1,60);

%% --------------------------------------------------------------- main figure
fig = uifigure('Name','CT Dose Lab Pro','Position',[20 20 1560 900],'Color',C.bg);
rootG = uigridlayout(fig,[2 2],'ColumnWidth',{330,'1x'},'RowHeight',{'1x',24}, ...
    'BackgroundColor',C.bg,'Padding',[10 10 10 4],'ColumnSpacing',10,'RowSpacing',4);

left = uigridlayout(rootG,[60 1],'BackgroundColor',C.card,'Scrollable','on', ...
    'RowSpacing',3,'Padding',[14 12 14 12]);
left.Layout.Row = 1;  left.Layout.Column = 1;

H.status = uilabel(rootG,'Text','Ready.','FontColor',C.dim,'FontName','Courier New');
H.status.Layout.Row = 2;  H.status.Layout.Column = [1 2];

right = uigridlayout(rootG,[2 1],'RowHeight',{88,'1x'},'BackgroundColor',C.bg, ...
    'Padding',[0 0 0 0],'RowSpacing',8);
right.Layout.Row = 1;  right.Layout.Column = 2;

%% ------------------------------------------------------------- left rail
t = uilabel(left,'Text','CT DOSE LAB PRO','FontSize',20,'FontWeight','bold','FontColor',C.fg);
t.Layout.Row = nr(30);
t = uilabel(left,'Text','Virtual CT physics laboratory','FontSize',11,'FontColor',C.acc);
t.Layout.Row = nr(18);

secHeader('Sample library');
gal = uigridlayout(left,[8 2],'RowHeight',{84,20,84,20,84,20,84,20},'ColumnWidth',{'1x','1x'}, ...
    'BackgroundColor',C.card,'Padding',[0 0 0 0],'RowSpacing',2,'ColumnSpacing',8);
gal.Layout.Row = nr(430);
H.tile = gobjects(1,7);  H.cap = gobjects(1,7);
for k = 1:7
    rr = 2*ceil(k/2) - 1;  cc = 2 - mod(k,2);
    H.tile(k) = uiimage(gal,'ImageSource',makeThumb(k),'ScaleMethod','fit', ...
        'BackgroundColor',C.card2,'ImageClickedFcn',@(~,~) onSample(k));
    H.tile(k).Layout.Row = rr;  H.tile(k).Layout.Column = cc;
    H.cap(k) = uilabel(gal,'Text',names{k},'FontSize',10,'FontColor',C.dim, ...
        'HorizontalAlignment','center');
    H.cap(k).Layout.Row = rr+1;  H.cap(k).Layout.Column = cc;
end

secHeader('Acquisition');
H.ddKvp   = mkDrop('Tube voltage (kVp)',{'80','100','120','140'},'120');
H.sMas    = mkSlider('Reference mAs',[10 500],150,'%.0f',[]);
H.sViews  = mkSlider('Projection views',[60 720],360,'%.0f',[]);
H.ddN     = mkDrop('Matrix',{'192','256','384'},'256');
H.sDHU    = mkSlider('Lesion / disc contrast (HU)',[5 100],30,'%.0f',[]);
H.cbAEC   = mkCheck('AEC (size-adaptive mAs)',true);
H.cbBH    = mkCheck('Polychromatic beam (beam hardening)',true);
H.cbBHC   = mkCheck('Water beam-hardening correction',true);
H.cbSkull = mkCheck('QA phantom: skull-like ring',true);

secHeader('Reconstruction');
H.ddMethod = mkDrop('Method',{'FBP','SIRT + TV'},'FBP');
H.ddFilter = mkDrop('FBP kernel',{'Ram-Lak','Shepp-Logan','Cosine','Hamming','Hann'},'Hamming');
H.sCut     = mkSlider('FBP cutoff (x Nyquist)',[0.2 1],1,'%.2f',[]);
H.sIter    = mkSlider('SIRT iterations',[5 60],30,'%.0f',[]);
H.sTV      = mkSlider('TV strength',[0 1],0.3,'%.2f',[]);
H.ddMethod.ValueChangedFcn = @(~,~) onMethod();

secHeader('Display');
H.ddWin = mkDrop('Window preset',{'Soft tissue','Brain','Bone','Lung','Custom'},'Soft tissue');
H.ddWin.ValueChangedFcn = @(~,~) onPreset();
H.sWC = mkSlider('Window centre (HU)',[-700 700],40,'%.0f',@refreshWindows);
H.sWW = mkSlider('Window width (HU)',[40 2500],400,'%.0f',@refreshWindows);

l = uilabel(left,'Text','Random seed','FontColor',C.fg,'FontSize',11);  l.Layout.Row = nr(17);
H.edSeed = uieditfield(left,'numeric','Value',1,'Limits',[0 1e6],'RoundFractionalValues','on', ...
    'BackgroundColor',C.card2,'FontColor',C.fg);
H.edSeed.Layout.Row = nr(26);

H.btnRun = uibutton(left,'push','Text','RUN SCAN','FontWeight','bold','FontSize',13, ...
    'BackgroundColor',C.acc,'FontColor',[0 0 0],'ButtonPushedFcn',@onRun);
H.btnRun.Layout.Row = nr(40);
H.btnCNR = uibutton(left,'push','Text','CNR tool (draw 2 ROIs on recon)', ...
    'BackgroundColor',C.card2,'FontColor',C.fg,'ButtonPushedFcn',@onCNR);
H.btnCNR.Layout.Row = nr(30);
H.btnExp = uibutton(left,'push','Text','Export report (PNG + CSV)', ...
    'BackgroundColor',C.card2,'FontColor',C.fg,'ButtonPushedFcn',@onExport);
H.btnExp.Layout.Row = nr(30);
left.RowHeight = [rh(1:rc), repmat({0},1,60-rc)];

%% ---------------------------------------------------------------- KPI cards
kp = uigridlayout(right,[1 6],'BackgroundColor',C.bg,'Padding',[0 0 0 0],'ColumnSpacing',8);
kp.Layout.Row = 1;
kpiTitles = {'CTDIvol (mGy)','SSDE (mGy)','Noise (HU)','SSIM  |  PSNR (dB)','MTF50 (lp/cm)','d'' (8 mm disc)'};
H.kpi = gobjects(1,6);
for k = 1:6
    pnl = uipanel(kp,'BackgroundColor',C.card,'BorderType','none');
    pnl.Layout.Column = k;
    gk = uigridlayout(pnl,[2 1],'RowHeight',{'1x',22},'BackgroundColor',C.card,'Padding',[10 6 10 6]);
    H.kpi(k) = uilabel(gk,'Text','-','FontSize',22,'FontWeight','bold','FontColor',C.acc, ...
        'HorizontalAlignment','left');
    uilabel(gk,'Text',kpiTitles{k},'FontSize',11,'FontColor',C.dim);
end

%% ------------------------------------------------------------------- tabs
tabs = uitabgroup(right);  tabs.Layout.Row = 2;

% ---- Scan -------------------------------------------------------------
tScan = uitab(tabs,'Title','  Scan  ','BackgroundColor',C.bg);
gS = uigridlayout(tScan,[3 2],'RowHeight',{'1x','1x',26},'BackgroundColor',C.bg);
H.axTruth = mkAx(gS,'Ground truth','','');   H.axRecon = mkAx(gS,'Reconstruction','','');
H.axSino  = mkAx(gS,'Sinogram','Projection angle (deg)','Detector bin');
H.axNoise = mkAx(gS,'Noise map (local SD, HU)','','');
H.roiLbl = uilabel(gS,'Text','Use the CNR tool to measure contrast-to-noise on any structure.', ...
    'FontColor',C.dim);
H.roiLbl.Layout.Row = 3;  H.roiLbl.Layout.Column = [1 2];

% ---- Quality ----------------------------------------------------------
tQ = uitab(tabs,'Title','  Quality  ','BackgroundColor',C.bg);
gQ = uigridlayout(tQ,[2 2],'BackgroundColor',C.bg);
H.axMTF  = mkAx(gQ,'System MTF','Spatial frequency (lp/cm)','MTF');
H.axNPS  = mkAx(gQ,'Radial noise power spectrum','Spatial frequency (lp/cm)','NPS (HU^2 cm^2)');
H.axNPS2 = mkAx(gQ,'2D NPS (noise image)','f_x (lp/cm)','f_y (lp/cm)');
H.tbl = uitable(gQ,'ColumnName',{'Metric','Value'},'RowName',{},'FontSize',12, ...
    'BackgroundColor',[C.card; C.card2],'ForegroundColor',C.fg);

% ---- Detectability ----------------------------------------------------
tD = uitab(tabs,'Title','  Detectability  ','BackgroundColor',C.bg);
gD = uigridlayout(tD,[2 2],'RowHeight',{'1x',30},'BackgroundColor',C.bg);
H.axDp = mkAx(gD,'NPW observer detectability index','Disc diameter (mm)','d''');
H.axCD = mkAx(gD,'Contrast-detail curve (d'' = 2)','Disc diameter (mm)','Threshold contrast (HU)');
H.dLbl = uilabel(gD,'Text','','FontColor',C.dim);
H.dLbl.Layout.Row = 2;  H.dLbl.Layout.Column = [1 2];

% ---- Dose Lab ---------------------------------------------------------
tL = uitab(tabs,'Title','  Dose Lab  ','BackgroundColor',C.bg);
gL = uigridlayout(tL,[4 5],'RowHeight',{42,'1x','1x','1.15x'},'BackgroundColor',C.bg);
cl1 = uigridlayout(gL,[1 6],'ColumnWidth',{70,120,70,190,170,'1x'},'BackgroundColor',C.bg,'Padding',[0 4 0 4]);
cl1.Layout.Row = 1;  cl1.Layout.Column = [1 5];
uilabel(cl1,'Text','Denoiser','FontColor',C.fg);
H.ddDn = uidropdown(cl1,'Items',{'None','Gaussian','Median','NLM','TV'},'Value','NLM', ...
    'BackgroundColor',C.card2,'FontColor',C.fg);
uilabel(cl1,'Text','Strength','FontColor',C.fg);
H.sDn = struct('sl',uislider(cl1,'Limits',[0 1],'Value',0.5,'MajorTicks',[],'MinorTicks',[]));
uibutton(cl1,'push','Text','RUN DOSE SERIES','FontWeight','bold','BackgroundColor',C.acc2, ...
    'FontColor',[0 0 0],'ButtonPushedFcn',@onDoseLab);
H.axLabRaw = cell(1,5);  H.axLabDn = cell(1,5);
for k = 1:5
    H.axLabRaw{k} = mkAx(gL,'','','');  H.axLabRaw{k}.Layout.Row = 2;  H.axLabRaw{k}.Layout.Column = k;
    H.axLabDn{k}  = mkAx(gL,'','','');  H.axLabDn{k}.Layout.Row = 3;   H.axLabDn{k}.Layout.Column = k;
end
H.axSSIM = mkAx(gL,'Fidelity vs dose (SSIM)','CTDIvol (mGy)','SSIM');
H.axSSIM.Layout.Row = 4;  H.axSSIM.Layout.Column = [1 2];
H.axErr  = mkAx(gL,'Residual noise SD vs dose','CTDIvol (mGy)','SD (HU)');
H.axErr.Layout.Row = 4;   H.axErr.Layout.Column = [3 4];
H.tblLab = uitable(gL,'ColumnName',{'Dose','SSIM raw','SSIM den.'},'RowName',{},'FontSize',11, ...
    'BackgroundColor',[C.card; C.card2],'ForegroundColor',C.fg);
H.tblLab.Layout.Row = 4;  H.tblLab.Layout.Column = 5;

% ---- Dual-energy ------------------------------------------------------
tE = uitab(tabs,'Title','  Dual-Energy  ','BackgroundColor',C.bg);
gE = uigridlayout(tE,[3 3],'RowHeight',{44,'1x','1x'},'BackgroundColor',C.bg);
ce = uigridlayout(gE,[1 11],'ColumnWidth',{55,60,55,60,60,60,150,60,150,110,'1x'}, ...
    'BackgroundColor',C.bg,'Padding',[0 4 0 4]);
ce.Layout.Row = 1;  ce.Layout.Column = [1 3];
uilabel(ce,'Text','kV low','FontColor',C.fg);
H.ddKvL = uidropdown(ce,'Items',{'70','80','90','100'},'Value','80','BackgroundColor',C.card2,'FontColor',C.fg);
uilabel(ce,'Text','kV high','FontColor',C.fg);
H.ddKvH = uidropdown(ce,'Items',{'120','140','150'},'Value','140','BackgroundColor',C.card2,'FontColor',C.fg);
uilabel(ce,'Text','Filter mm','FontColor',C.fg);
H.ddFilt = uidropdown(ce,'Items',{'0','5','10'},'Value','10','BackgroundColor',C.card2,'FontColor',C.fg);
uibutton(ce,'push','Text','RUN DUAL-ENERGY','FontWeight','bold','BackgroundColor',C.acc2, ...
    'FontColor',[0 0 0],'ButtonPushedFcn',@onDual);
uilabel(ce,'Text','VMI keV','FontColor',C.fg);
H.sKeV = struct('sl',uislider(ce,'Limits',[40 140],'Value',70,'MajorTicks',[40 70 100 140],'MinorTicks',[]));
H.sKeV.sl.ValueChangingFcn = @(~,e) updateVMI(e.Value);
H.sKeV.sl.ValueChangedFcn  = @(s,~) updateVMI(s.Value);
uibutton(ce,'push','Text','Spectral ROI','BackgroundColor',C.card2,'FontColor',C.fg,'ButtonPushedFcn',@onSpectral);
H.axDeLow = mkAx(gE,'Low kV','','');   H.axDeHigh = mkAx(gE,'High kV','','');
H.axVMI   = mkAx(gE,'Virtual monoenergetic','','');
H.axWater = mkAx(gE,'Water density map','','');  H.axBone = mkAx(gE,'Bone density map','','');
H.axSpec  = mkAx(gE,'ROI spectral curve','Energy (keV)','HU');
for a = [H.axDeLow H.axDeHigh H.axVMI], a.Layout.Row = 2; end
H.axDeLow.Layout.Column = 1;  H.axDeHigh.Layout.Column = 2;  H.axVMI.Layout.Column = 3;
H.axWater.Layout.Row = 3;  H.axWater.Layout.Column = 1;
H.axBone.Layout.Row = 3;   H.axBone.Layout.Column = 2;
H.axSpec.Layout.Row = 3;   H.axSpec.Layout.Column = 3;

% ---- Sweeps -----------------------------------------------------------
tW = uitab(tabs,'Title','  Sweeps  ','BackgroundColor',C.bg);
gW = uigridlayout(tW,[2 3],'RowHeight',{42,'1x'},'BackgroundColor',C.bg);
cw = uigridlayout(gW,[1 4],'ColumnWidth',{110,100,200,'1x'},'BackgroundColor',C.bg,'Padding',[0 4 0 4]);
cw.Layout.Row = 1;  cw.Layout.Column = [1 3];
uilabel(cw,'Text','Sweep variable','FontColor',C.fg);
H.ddSweep = uidropdown(cw,'Items',{'mAs','kVp','Views'},'Value','mAs','BackgroundColor',C.card2,'FontColor',C.fg);
uibutton(cw,'push','Text','RUN SWEEP','FontWeight','bold','BackgroundColor',C.acc2, ...
    'FontColor',[0 0 0],'ButtonPushedFcn',@onSweep);
H.axSw1 = mkAx(gW,'Noise vs dose','CTDIvol (mGy)','Noise (HU)');
H.axSw2 = mkAx(gW,'Detectability vs dose','CTDIvol (mGy)','d''');
H.axSw3 = mkAx(gW,'Figure of merit  d''^2 / dose  (8 mm)','','d''^2 / mGy');
for a = [H.axSw1 H.axSw2 H.axSw3], a.Layout.Row = 2; end
H.axSw1.Layout.Column = 1;  H.axSw2.Layout.Column = 2;  H.axSw3.Layout.Column = 3;

% ---- About ------------------------------------------------------------
tA = uitab(tabs,'Title','  Physics / About  ','BackgroundColor',C.bg);
gA = uigridlayout(tA,[1 1],'BackgroundColor',C.bg);
H.about = uitextarea(gA,'Editable','off','BackgroundColor',C.card,'FontColor',C.fg,'FontSize',13);

onMethod();
onSample(1);

%% =====================================================================
%  LEFT-RAIL HELPERS
%  =====================================================================
    function r = nr(h)
        rc = rc + 1;  rh{rc} = h;  r = rc;
    end

    function secHeader(txt)
        q = uilabel(left,'Text',upper(txt),'FontWeight','bold','FontColor',C.acc,'FontSize',12);
        q.Layout.Row = nr(30);
    end

    function d = mkDrop(txt,items,val)
        q = uilabel(left,'Text',txt,'FontColor',C.fg,'FontSize',11);  q.Layout.Row = nr(17);
        d = uidropdown(left,'Items',items,'Value',val,'BackgroundColor',C.card2,'FontColor',C.fg);
        d.Layout.Row = nr(26);
    end

    function c = mkCheck(txt,val)
        c = uicheckbox(left,'Text',txt,'Value',val,'FontColor',C.fg,'FontSize',11);
        c.Layout.Row = nr(22);
    end

    function s = mkSlider(txt,lim,val,fmt,cb)
        lb = uilabel(left,'Text',sprintf(['%s: ' fmt],txt,val),'FontColor',C.fg,'FontSize',11);
        lb.Layout.Row = nr(17);
        sl = uislider(left,'Limits',lim,'Value',val,'MajorTicks',[],'MinorTicks',[]);
        sl.Layout.Row = nr(30);
        sl.ValueChangingFcn = @(~,e) set(lb,'Text',sprintf(['%s: ' fmt],txt,e.Value));
        sl.ValueChangedFcn  = @(h,~) sliderDone(h,lb,txt,fmt,cb);
        s = struct('sl',sl,'lb',lb,'txt',txt,'fmt',fmt);
    end

    function sliderDone(h,lb,txt,fmt,cb)
        lb.Text = sprintf(['%s: ' fmt],txt,h.Value);
        if ~isempty(cb), cb(); end
    end

    function setSlider(s,v)
        s.sl.Value = v;
        s.lb.Text = sprintf(['%s: ' s.fmt],s.txt,v);
    end

    function rgb = makeThumb(k)
        try
            if k == 1
                hu = ctlab.makeQA(128,30,true).hu;
            elseif k <= 6
                d = load(fullfile(sdir,files{k}));  hu = double(d.hu);
            else
                hu = -1000*ones(64);  hu(30:34,12:52) = 300;  hu(12:52,30:34) = 300;   % "+" icon
            end
        catch
            hu = -1000*ones(64);
        end
        im = (min(max(hu,-160),240) + 160)/400;
        im = imresize(im,[110 110]);
        rgb = uint8(255*repmat(min(max(im,0),1),[1 1 3]));
    end

    function ax = mkAx(parent,ttl,xl,yl)
        ax = uiaxes(parent);
        ax.Color = [0.07 0.08 0.11];  ax.XColor = C.dim;  ax.YColor = C.dim;
        ax.GridColor = [1 1 1];  ax.GridAlpha = 0.12;  ax.Box = 'on';
        ax.Title.String = ttl;  ax.Title.Color = C.fg;  ax.Title.FontSize = 12;
        ax.XLabel.String = xl;  ax.XLabel.Color = C.dim;
        ax.YLabel.String = yl;  ax.YLabel.Color = C.dim;
        ax.BackgroundColor = C.bg;
    end

    function onMethod()
        isF = strcmp(H.ddMethod.Value,'FBP');
        H.ddFilter.Enable = onoff(isF);  H.sCut.sl.Enable = onoff(isF);
        H.sIter.sl.Enable = onoff(~isF); H.sTV.sl.Enable  = onoff(~isF);
    end

    function onPreset()
        switch H.ddWin.Value
            case 'Soft tissue', setSlider(H.sWC,40);   setSlider(H.sWW,400);
            case 'Brain',       setSlider(H.sWC,35);   setSlider(H.sWW,80);
            case 'Bone',        setSlider(H.sWC,500);  setSlider(H.sWW,2000);
            case 'Lung',        setSlider(H.sWC,-600); setSlider(H.sWW,1500);
        end
        refreshWindows();
    end

    function cl = windowLim()
        cl = [H.sWC.sl.Value - H.sWW.sl.Value/2, H.sWC.sl.Value + H.sWW.sl.Value/2];
    end

    function P = getParams()
        P.kvp = str2double(H.ddKvp.Value);   P.mAs = H.sMas.sl.Value;
        P.views = round(H.sViews.sl.Value);  P.N = str2double(H.ddN.Value);
        P.aec = H.cbAEC.Value;  P.bh = H.cbBH.Value;  P.bhCorr = H.cbBHC.Value;
        P.skull = H.cbSkull.Value;  P.dHU = H.sDHU.sl.Value;  P.sigE = 5;
        P.method = H.ddMethod.Value;  P.filter = H.ddFilter.Value;
        P.cutoff = H.sCut.sl.Value;   P.iters = round(H.sIter.sl.Value);
        P.tv = H.sTV.sl.Value;        P.seed = H.edSeed.Value;
    end

    function obj = buildObject(P)
        if S.idx == 1
            obj = ctlab.makeQA(P.N,P.dHU,P.skull);
        elseif S.idx <= 6
            obj = ctlab.loadSample(fullfile(sdir,files{S.idx}),P.N);
        else
            obj = ctlab.importSlice(S.userFile,P.N);
        end
    end

%% =====================================================================
%  CALLBACKS
%  =====================================================================
    function onSample(k)
        if k == 7
            [f,p] = uigetfile({'*.dcm;*.mat;*.png;*.jpg;*.tif','CT slice (DICOM / MAT / image)'});
            if isequal(f,0), return; end
            S.userFile = fullfile(p,f);
            try
                o = ctlab.importSlice(S.userFile,128);
                im = (min(max(o.hu,-160),240) + 160)/400;
                H.tile(7).ImageSource = uint8(255*repmat(imresize(im,[110 110]),[1 1 3]));
                H.cap(7).Text = 'Imported';
            catch ME
                uialert(fig,ME.message,'Import failed');  return;
            end
        end
        S.idx = k;  S.dual = [];  S.lab = [];
        for q = 1:7
            if q == k, tc = C.acc; cc2 = C.acc; else, tc = C.card2; cc2 = C.dim; end
            try, H.tile(q).BackgroundColor = tc; catch, end %#ok<NOCOM>
            H.cap(q).FontColor = cc2;
        end
        onRun();
    end

    function onRun(~,~)
        dlg = uiprogressdlg(fig,'Title','CT Dose Lab Pro','Message','Simulating scan...','Indeterminate','on');
        try
            t0 = tic;
            P = getParams();
            obj = buildObject(P);
            ref = [];
            if ~obj.isQA
                dlg.Message = 'Measuring system MTF on QA phantom...';
                ref = getMTFRef(P);
                dlg.Message = 'Simulating scan...';
            end
            R = ctlab.runScan(obj,P);
            M = ctlab.analyze(obj,R,P,ref);
            S.obj = obj;  S.R = R;  S.M = M;
            refreshAll();
            H.status.Text = sprintf('%s | %d kVp | %.0f mAs eff. | %d views | %s | noise %.1f HU | %.1f s', ...
                obj.name,P.kvp,R.dose.mAsEff,P.views,P.method,M.noise,toc(t0));
        catch ME
            uialert(fig,ME.message,'Simulation error');
        end
        close(dlg);
    end

    function ref = getMTFRef(P)
        key = sprintf('%s|%s|%.2f|%d|%.2f|%d|%d',P.method,P.filter,P.cutoff,P.iters,P.tv,P.views,P.N);
        if ~strcmp(key,S.mtfKey) || isempty(S.mtfRef)
            S.mtfRef = ctlab.referenceMTF(P,P.N);  S.mtfKey = key;
        end
        ref = S.mtfRef;
    end

    function onCNR(~,~)
        if isempty(S.R), return; end
        tabs.SelectedTab = tScan;
        ax = H.axRecon;
        try, ax.Interactions = []; catch, end %#ok<NOCOM>
        try
            H.status.Text = 'Draw TARGET circle on the reconstruction (double-click to finish)...';
            r1 = drawcircle(ax,'Color',C.acc2,'LineWidth',1.5,'Label','target');  wait(r1);
            m1 = createMask(r1,H.imRecon);
            H.status.Text = 'Draw BACKGROUND circle (double-click to finish)...';
            r2 = drawcircle(ax,'Color',C.good,'LineWidth',1.5,'Label','background');  wait(r2);
            m2 = createMask(r2,H.imRecon);
        catch
            return;
        end
        h = S.R.hu;  n = S.R.noiseImg;
        a = mean(h(m1));  b = mean(h(m2));  sdn = std(n(m2));
        H.roiLbl.Text = sprintf(['Target %.1f HU (n=%d, %.2f cm^2)   Background %.1f HU   ' ...
            'Contrast %.1f HU   Noise SD %.1f HU   CNR = %.2f'], a,nnz(m1),nnz(m1)*S.obj.dx^2,b,abs(a-b),sdn,abs(a-b)/sdn);
        H.status.Text = 'CNR measurement complete.';
    end

    function onDoseLab(~,~)
        if isempty(S.obj), return; end
        dlg = uiprogressdlg(fig,'Title','Dose Lab','Message','Simulating dose series...','Value',0);
        try
            P = getParams();
            S.lab = ctlab.doseLab(S.obj,P,[1 0.5 0.25 0.125 0.0625],H.ddDn.Value, ...
                H.sDn.sl.Value,@(v) set(dlg,'Value',v));
            refreshLab();
        catch ME
            uialert(fig,ME.message,'Dose lab error');
        end
        close(dlg);
    end

    function onDual(~,~)
        if isempty(S.obj), return; end
        dlg = uiprogressdlg(fig,'Title','Dual-energy','Message','Acquiring two tubes and decomposing...','Indeterminate','on');
        try
            P = getParams();
            S.dual = ctlab.dualEnergy(S.obj,P,str2double(H.ddKvL.Value),str2double(H.ddKvH.Value), ...
                str2double(H.ddFilt.Value));
            refreshDual();
            H.status.Text = sprintf('Dual-energy %d/%d kVp: mean energies %.1f / %.1f keV | CTDIvol %.1f mGy', ...
                S.dual.kvL,S.dual.kvH,S.dual.meanE(1),S.dual.meanE(2),S.dual.dose.ctdi);
        catch ME
            uialert(fig,ME.message,'Dual-energy error');
        end
        close(dlg);
    end

    function updateVMI(keV)
        if isempty(S.dual) || ~isfield(H,'imVMI') || ~isvalid(H.imVMI), return; end
        H.imVMI.CData = ctlab.vmi(S.dual.Wi,S.dual.Bi,keV);
        H.axVMI.Title.String = sprintf('Virtual monoenergetic  %d keV',round(keV));
    end

    function onSpectral(~,~)
        if isempty(S.dual), uialert(fig,'Run the dual-energy scan first.','No data'); return; end
        ax = H.axVMI;
        try, ax.Interactions = []; catch, end %#ok<NOCOM>
        try
            H.status.Text = 'Draw ROI on the VMI image (double-click to finish)...';
            r = drawcircle(ax,'Color',C.acc2,'LineWidth',1.5);  wait(r);
            m = createMask(r,H.imVMI);
        catch
            return;
        end
        E = 40:2:140;  [mw,mb] = ctlab.muAt(E);
        Wm = mean(S.dual.Wi(m));  Bm = mean(S.dual.Bi(m));
        Wt = mean(S.obj.W(m));    Bt = mean(S.obj.B(m));
        meas  = 1000*((mw*Wm + mb*Bm) - mw)./mw;
        truth = 1000*((mw*Wt + mb*Bt) - mw)./mw;
        a = H.axSpec;  cla(a);  hold(a,'on');
        plot(a,E,truth,'--','Color',C.dim,'LineWidth',1.5);
        plot(a,E,meas,'-','Color',C.acc,'LineWidth',2.2);
        hold(a,'off');  grid(a,'on');
        legend(a,{'truth','dual-energy'},'TextColor',C.fg,'Color',C.card,'Location','northeast');
        H.status.Text = sprintf('ROI: %.1f HU @ 70 keV, %.1f HU @ 40 keV, %.1f HU @ 120 keV (dual-energy)', ...
            interp1(E,meas,70),meas(1),interp1(E,meas,120));
    end

    function onSweep(~,~)
        if isempty(S.obj), return; end
        sv = H.ddSweep.Value;
        switch sv
            case 'mAs',  vals = [10 20 40 80 160 320];
            case 'kVp',  vals = [80 100 120 140];
            otherwise,   vals = [60 120 240 480 720];
        end
        dlg = uiprogressdlg(fig,'Title','Sweep','Message',['Sweeping ' sv '...'],'Value',0);
        try
            P = getParams();
            ref = [];
            if ~S.obj.isQA, ref = getMTFRef(P); end
            T = ctlab.sweep(S.obj,P,sv,vals,ref,@(v) set(dlg,'Value',v));
            S.sw = T;  refreshSweep(sv);
            tabs.SelectedTab = tW;
        catch ME
            uialert(fig,ME.message,'Sweep error');
        end
        close(dlg);
    end

    function onExport(~,~)
        if isempty(S.M), return; end
        [f,p] = uiputfile('*.png','Save report','CTDoseLabPro_report.png');
        if isequal(f,0), return; end
        exportapp(fig,fullfile(p,f));
        [~,nm] = fileparts(f);
        writecell([{'Metric','Value'}; H.tbl.Data],fullfile(p,[nm '_metrics.csv']));
        H.status.Text = ['Report saved: ' fullfile(p,f)];
    end

%% =====================================================================
%  DISPLAY
%  =====================================================================
    function refreshAll()
        refreshKPI();  refreshScan();  refreshQuality();  refreshDetect();  refreshAbout();
    end

    function refreshKPI()
        M = S.M;
        H.kpi(1).Text = fmt(M.dose.ctdi,'%.1f');
        H.kpi(2).Text = fmt(M.dose.ssde,'%.1f');
        H.kpi(3).Text = fmt(M.noise,'%.1f');
        H.kpi(4).Text = sprintf('%.3f | %.1f',M.ssim,M.psnr);
        H.kpi(5).Text = fmt(M.mtf50,'%.2f');
        H.kpi(6).Text = fmt(M.dp(3),'%.2f');
    end

    function refreshWindows()
        if isempty(S.R), return; end
        cl = windowLim();
        H.axTruth.CLim = cl;  H.axRecon.CLim = cl;
        if ~isempty(S.dual)
            H.axDeLow.CLim = cl;  H.axDeHigh.CLim = cl;  H.axVMI.CLim = cl;
        end
    end

    function im = showImage(ax,I,cl,ttl,cmap)
        cla(ax);
        im = imagesc(ax,I);
        axis(ax,'image');  ax.CLim = cl;  colormap(ax,cmap);
        ax.XTick = [];  ax.YTick = [];  ax.Title.String = ttl;
    end

    function refreshScan()
        o = S.obj;  R = S.R;  cl = windowLim();
        showImage(H.axTruth,o.hu,cl,'Ground truth (70 keV equivalent, HU)','gray');
        H.imRecon = showImage(H.axRecon,R.hu,cl,'Reconstruction (HU)','gray');
        overlays(H.axRecon);  overlays(H.axTruth);
        a = H.axSino;  cla(a);
        imagesc(a,R.theta,1:size(R.sino,1),R.sino);
        a.YDir = 'normal';  colormap(a,'gray');  axis(a,'tight');
        Mp = S.M.noiseMap;  Mp(~o.mask) = NaN;
        a = H.axNoise;  cla(a);
        imagesc(a,Mp,'AlphaData',~isnan(Mp));
        axis(a,'image');  colormap(a,'turbo');  a.XTick = [];  a.YTick = [];
        mx = max(Mp(:),[],'omitnan');  if isempty(mx) || ~isfinite(mx) || mx <= 0, mx = 1; end
        a.CLim = [0 mx];
        a.Title.String = sprintf('Noise map (local SD, HU)  |  max %.0f HU',mx);
        colorbar(a,'Color',C.dim);
    end

    function overlays(ax)
        o = S.obj;  M = S.M;  N = o.N;
        rectangle(ax,'Position',[M.roi(2)-0.5 M.roi(1)-0.5 M.roi(3) M.roi(3)], ...
            'EdgeColor',C.acc2,'LineWidth',1.3);
        text(ax,M.roi(2),M.roi(1)-3,'noise / NPS ROI','Color',C.acc2,'FontSize',9);
        if ~o.isQA, return; end
        c = (N+1)/2;  q = o.qa;
        er = (q.edgeR+0.9)/o.dx;
        rectangle(ax,'Position',[c+q.edgeC(1)/o.dx-er, c+q.edgeC(2)/o.dx-er, 2*er, 2*er], ...
            'Curvature',[1 1],'EdgeColor',C.acc,'LineWidth',1.3);
        text(ax,c+q.edgeC(1)/o.dx,c+q.edgeC(2)/o.dx-er-4,'MTF edge','Color',C.acc, ...
            'FontSize',9,'HorizontalAlignment','center');
        for k = 1:6
            text(ax,c+q.cen(k,1)/o.dx+q.diam(k)/20/o.dx+3,c+q.cen(k,2)/o.dx, ...
                sprintf('%d',q.diam(k)),'Color',[1 0.7 0.5],'FontSize',9,'VerticalAlignment','middle');
        end
    end

    function refreshQuality()
        M = S.M;
        a = H.axMTF;  cla(a);  hold(a,'on');
        if ~isempty(M.fM) && ~any(isnan(M.mtf))
            plot(a,M.fM,M.mtf,'Color',C.acc,'LineWidth',2.4);
            plot(a,[0 5],[0.5 0.5],':','Color',C.dim);  plot(a,[0 5],[0.1 0.1],':','Color',C.dim);
            if ~isnan(M.mtf50), plot(a,M.mtf50,0.5,'o','Color',C.acc2,'MarkerFaceColor',C.acc2); end
            if ~isnan(M.mtf10), plot(a,M.mtf10,0.1,'o','Color',C.acc2,'MarkerFaceColor',C.acc2); end
        end
        hold(a,'off');  xlim(a,[0 5]);  ylim(a,[0 1.1]);  grid(a,'on');
        if S.obj.isQA, a.Title.String = 'System MTF (circular edge, this scan)';
        else, a.Title.String = 'System MTF (QA phantom, same recon settings)'; end
        a = H.axNPS;  cla(a);
        plot(a,M.fR(2:end),M.npsR(2:end),'-o','Color',C.acc2,'LineWidth',2,'MarkerFaceColor',C.acc2);
        grid(a,'on');  xlim(a,[0 5]);
        a = H.axNPS2;  cla(a);
        imagesc(a,M.f2,M.f2,M.nps2);  axis(a,'image');  colormap(a,'turbo');
        D = {'CTDIvol (mGy, model)',fmt(M.dose.ctdi,'%.1f'); ...
             'Effective mAs (after AEC)',fmt(M.dose.mAsEff,'%.0f'); ...
             'Effective diameter (cm)',fmt(M.dose.deff,'%.1f'); ...
             'SSDE (mGy, TG-204 factor)',fmt(M.dose.ssde,'%.1f'); ...
             'Noise SD (HU)',fmt(M.noise,'%.1f'); ...
             'Mean HU in noise ROI',fmt(M.meanHU,'%.1f'); ...
             'RMSE vs truth in body (HU)',fmt(M.rmse,'%.1f'); ...
             'SSIM (soft-tissue window)',fmt(M.ssim,'%.3f'); ...
             'PSNR (dB)',fmt(M.psnr,'%.1f'); ...
             'MTF50 (lp/cm)',fmt(M.mtf50,'%.2f'); ...
             'MTF10 (lp/cm)',fmt(M.mtf10,'%.2f')};
        for k = 1:6
            D(end+1,:) = {sprintf('d'' %d mm @ %.0f HU',M.diam(k),M.dHU),fmt(M.dp(k),'%.2f')}; %#ok<AGROW>
        end
        if S.obj.isQA
            for k = 1:6
                D(end+1,:) = {sprintf('CNR %d mm disc (measured)',M.diam(k)),fmt(M.cnr(k),'%.2f')}; %#ok<AGROW>
            end
        end
        H.tbl.Data = D;
    end

    function refreshDetect()
        M = S.M;
        a = H.axDp;  cla(a);  hold(a,'on');
        plot(a,M.diam,M.dp,'-o','Color',C.acc,'LineWidth',2.4,'MarkerFaceColor',C.acc);
        plot(a,[min(M.diam) max(M.diam)],[2 2],'--','Color',C.acc2);
        hold(a,'off');  grid(a,'on');
        a = H.axCD;  cla(a);
        loglog(a,M.diam,M.thr,'-o','Color',C.acc2,'LineWidth',2.4,'MarkerFaceColor',C.acc2);
        a.XScale = 'log';  a.YScale = 'log';  grid(a,'on');
        if S.obj.isQA
            H.dLbl.Text = sprintf('QA phantom discs at %.0f HU contrast. Detectability uses the measured MTF and NPS.',M.dHU);
        else
            H.dLbl.Text = sprintf(['Virtual lesions (%.0f HU) in %s. NPS from this patient''s noise image, ' ...
                'MTF from the QA phantom at identical recon settings.'],M.dHU,S.obj.name);
        end
    end

    function refreshAbout()
        o = S.obj;  L = {};
        L{end+1} = ['SAMPLE: ' o.name];
        if isfield(o.meta,'description')
            L{end+1} = char(o.meta.description);
            L{end+1} = ['Source: ' char(o.meta.source)];
            L{end+1} = sprintf('Original: %.3f mm pixels, %.1f mm slice, %.0f kVp.',o.meta.pixel_mm,o.meta.slice_mm,o.meta.kvp_orig);
        end
        L{end+1} = sprintf('Simulation grid %d x %d | pixel %.3f mm | FOV %.1f cm | equivalent patient diameter %.1f cm', ...
            o.N,o.N,o.dx*10,o.N*o.dx,o.deff);
        L{end+1} = '';
        L{end+1} = 'PHYSICS MODEL';
        L{end+1} = '- HU image -> water / cortical-bone volume fractions (two-material model reproducing mu at 70 keV).';
        L{end+1} = '- Polychromatic transmission on a 30-140 keV grid: Kramers spectrum, aluminium filtration, energy-integrating detector.';
        L{end+1} = '- Poisson + electronic noise; log transform; optional water beam-hardening linearisation.';
        L{end+1} = '- Reconstruction: FBP (5 kernels) or SIRT with non-negativity and total-variation regularisation.';
        L{end+1} = '- Noise / NPS: two independent noise realisations are subtracted, (r1-r2)/sqrt(2), removing anatomy.';
        L{end+1} = '- MTF: circular-edge method on the QA phantom. Patient samples reuse the QA MTF at identical recon settings.';
        L{end+1} = '- Detectability: non-prewhitening observer d'' for circular discs; contrast-detail threshold at d'' = 2.';
        L{end+1} = '- Dose: CTDIvol model scaled with mAs and kVp^2.5; SSDE with the AAPM TG-204 size factor.';
        L{end+1} = '- Dual-energy: per-ray Newton decomposition into water / bone, then virtual monoenergetic images.';
        L{end+1} = '- AEC: mAs follows exp(0.6 mu (D - 20 cm)), imitating size-adaptive tube-current modulation.';
        L{end+1} = '';
        L{end+1} = 'LIMITATIONS: 2D parallel-beam geometry, simplified attenuation tables, no scatter or detector blur model,';
        L{end+1} = 'contrast media approximated by the bone-like basis material. Not for clinical use.';
        H.about.Value = L;
    end

    function refreshLab()
        L = S.lab;  n = numel(L.fracs);  win = [-160 240];
        for k = 1:n
            showImage(H.axLabRaw{k},L.raw{k},win,sprintf('%.0f%% dose | %.1f mGy',100*L.fracs(k),L.ctdi(k)),'gray');
            showImage(H.axLabDn{k},L.dn{k},win,sprintf('%s',H.ddDn.Value),'gray');
            H.axLabRaw{k}.Title.FontSize = 10;  H.axLabDn{k}.Title.FontSize = 10;
        end
        a = H.axSSIM;  cla(a);  hold(a,'on');
        plot(a,L.ctdi,L.ssimRaw,'-o','Color',C.bad,'LineWidth',2,'MarkerFaceColor',C.bad);
        plot(a,L.ctdi,L.ssimDn,'-o','Color',C.good,'LineWidth',2,'MarkerFaceColor',C.good);
        hold(a,'off');  a.XScale = 'log';  grid(a,'on');
        legend(a,{'raw','denoised'},'TextColor',C.fg,'Color',C.card,'Location','southeast');
        a = H.axErr;  cla(a);  hold(a,'on');
        plot(a,L.ctdi,L.errSD,'-o','Color',C.bad,'LineWidth',2,'MarkerFaceColor',C.bad);
        plot(a,L.ctdi,L.errSDdn,'-o','Color',C.good,'LineWidth',2,'MarkerFaceColor',C.good);
        hold(a,'off');  a.XScale = 'log';  a.YScale = 'log';  grid(a,'on');
        D = cell(n,3);
        for k = 1:n
            D(k,:) = {sprintf('%.0f%%',100*L.fracs(k)),sprintf('%.3f',L.ssimRaw(k)),sprintf('%.3f',L.ssimDn(k))};
        end
        H.tblLab.Data = D;
    end

    function refreshDual()
        D = S.dual;  cl = windowLim();
        showImage(H.axDeLow,D.lowHU,cl,sprintf('%d kVp (water-corrected)',D.kvL),'gray');
        showImage(H.axDeHigh,D.highHU,cl,sprintf('%d kVp + %d mm filter',D.kvH,D.filtH),'gray');
        keV = H.sKeV.sl.Value;
        H.imVMI = showImage(H.axVMI,ctlab.vmi(D.Wi,D.Bi,keV),cl,sprintf('Virtual monoenergetic  %d keV',round(keV)),'gray');
        showImage(H.axWater,D.Wi,[0 1.2],'Water-equivalent density','gray');
        showImage(H.axBone,D.Bi,[0 1],'Bone-like density','hot');
        cla(H.axSpec);
    end

    function refreshSweep(sv)
        T = S.sw;  n = numel(T.vals);
        a = H.axSw1;  cla(a);  hold(a,'on');
        loglog(a,T.dose,T.noise,'-o','Color',C.acc,'LineWidth',2.4,'MarkerFaceColor',C.acc);
        a.XScale = 'log';  a.YScale = 'log';  grid(a,'on');
        if numel(unique(round(T.dose*1e6))) > 2
            cf = polyfit(log(T.dose),log(T.noise),1);
            plot(a,T.dose,exp(polyval(cf,log(T.dose))),'--','Color',C.acc2);
            text(a,T.dose(1),max(T.noise),sprintf('log-log slope = %.2f (ideal -0.5)',cf(1)), ...
                'Color',C.fg,'VerticalAlignment','top');
        end
        hold(a,'off');
        a = H.axSw2;  cla(a);  hold(a,'on');
        cols = [C.acc; C.acc2; C.good];  sel = [1 3 5];
        for q = 1:3
            plot(a,T.dose,T.dp(:,sel(q)),'-o','Color',cols(q,:),'LineWidth',2.2,'MarkerFaceColor',cols(q,:));
        end
        a.XScale = 'log';  grid(a,'on');
        plot(a,[min(T.dose) max(T.dose)],[2 2],'--','Color',C.dim);
        legend(a,{'4 mm','8 mm','16 mm'},'TextColor',C.fg,'Color',C.card,'Location','northwest');
        hold(a,'off');
        a = H.axSw3;  cla(a);
        bar(a,1:n,T.dp(:,3).^2./T.dose(:),'FaceColor',C.acc2);
        a.XTick = 1:n;  a.XTickLabel = string(T.vals);  grid(a,'on');
        a.XLabel.String = sv;
        H.status.Text = sprintf('Sweep of %s complete (%d scans).',sv,n);
    end

    function s = fmt(v,f)
        if isempty(v) || isnan(v), s = '-'; else, s = sprintf(f,v); end
    end

    function s = onoff(tf)
        if tf, s = 'on'; else, s = 'off'; end
    end

end
