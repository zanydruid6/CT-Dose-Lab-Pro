function obj = loadSample(file,N)
%LOADSAMPLE  Load a bundled real CT sample (.mat) and resample to N x N.
%   The simulation FOV equals the cropped slice FOV, so each patient is
%   imaged at its true physical size (head 19-22 cm, abdomen 34 cm, ...).
d   = load(file);
hu0 = double(d.hu);
FOV = size(hu0,1)*d.pixel_mm/10;                       % cm
obj = ctlab.fromHU(hu0,FOV,N,char(d.name));
obj.meta = d;
end
