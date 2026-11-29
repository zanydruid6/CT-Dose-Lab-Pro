function obj = importSlice(file,N)
%IMPORTSLICE  Import a user CT slice (DICOM, MAT with variable hu, or image).
%   The couch / outside-patient region is removed and the slice is cropped
%   to the patient before resampling.
[~,~,ext] = fileparts(file);
pixel_mm = 0.7;
switch lower(ext)
    case {'.dcm',''}
        info = dicominfo(file);  a = double(dicomread(info));
        slope = 1;  icpt = 0;
        if isfield(info,'RescaleSlope'),     slope = double(info.RescaleSlope);     end
        if isfield(info,'RescaleIntercept'), icpt  = double(info.RescaleIntercept); end
        hu = a*slope + icpt;
        if isfield(info,'PixelSpacing'), pixel_mm = double(info.PixelSpacing(1)); end
    case '.mat'
        d = load(file);  hu = double(d.hu);
        if isfield(d,'pixel_mm'), pixel_mm = double(d.pixel_mm); end
    otherwise
        a = double(imread(file));  if size(a,3) > 1, a = mean(a,3); end
        hu = a/max(a(:))*2000 - 1000;                     % assume normalised image
end
hu = min(max(hu(:,:,1),-1000),3000);
m = hu > -300;  m = bwareafilt(imopen(m,strel('disk',2)),1);  m = imfill(m,'holes');
hu(~m) = -1000;
[r,c] = find(m);
r0 = min(r); r1 = max(r); c0 = min(c); c1 = max(c);
side = ceil(max(r1-r0,c1-c0)*1.10) + 1;
cy = round((r0+r1)/2);  cx = round((c0+c1)/2);
out = -1000*ones(side);
ya = cy - floor(side/2);  xa = cx - floor(side/2);
for i = 1:side
    yy = ya + i - 1;
    if yy < 1 || yy > size(hu,1), continue; end
    xs = xa + (1:side) - 1;  ok = xs >= 1 & xs <= size(hu,2);
    out(i,ok) = hu(yy,xs(ok));
end
[~,nm] = fileparts(file);
obj = ctlab.fromHU(out,side*pixel_mm/10,N,['Imported: ' nm]);
end
