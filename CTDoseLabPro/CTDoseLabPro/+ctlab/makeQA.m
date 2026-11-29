function obj = makeQA(N,dHU,skull)
%MAKEQA  Quality-assurance phantom (20 cm water cylinder) with
%   - skull-like cortical ring (beam hardening),
%   - high-contrast circular edge insert (MTF),
%   - six low-contrast discs 4-24 mm (contrast-detail / detectability),
%   - uniform region for noise and NPS.
if nargin < 1, N = 256; end
if nargin < 2, dHU = 30; end
if nargin < 3, skull = true; end
FOV = 25.6;  dx = FOV/N;
c = (N+1)/2;
[X,Y] = meshgrid(((1:N)-c)*dx);
R = hypot(X,Y);
W = double(R < 10);
B = zeros(N);
if skull
    ring = R >= 9.4 & R < 10;  B(ring) = 1;  W(ring) = 0;
end
edgeC = [0 -6.2];  edgeR = 1.5;
e = hypot(X-edgeC(1),Y-edgeC(2)) < edgeR;
B(e) = 0.6;  W(e) = 0;
diam = [4 6 8 12 16 24];                      % mm
ang  = linspace(-70,70,6);  rr = 5.5;         % cm
cen  = rr*[cosd(ang(:)) sind(ang(:))];
for q = 1:6
    m = hypot(X-cen(q,1),Y-cen(q,2)) <= diam(q)/20;
    W(m) = 1 + dHU/1000;
end
obj = ctlab.finishObject(W,B,dx,'QA phantom (20 cm water + inserts)');
obj.isQA = true;
obj.qa = struct('edgeC',edgeC,'edgeR',edgeR,'diam',diam,'cen',cen, ...
    'roiX',[-8.35 -2.05],'roiY',[-3.15 3.15],'dHU',dHU);
obj.deff = 20;
end
