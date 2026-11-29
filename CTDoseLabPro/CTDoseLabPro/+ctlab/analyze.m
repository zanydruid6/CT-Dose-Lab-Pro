function M = analyze(obj,R,P,mtfRef)
%ANALYZE  Quantitative image-quality metrics of a simulated scan.
%   noise / NPS  : from the noise-only image (two-realisation subtraction),
%                  valid on any anatomy.
%   MTF          : circular-edge method on the QA phantom; for patient
%                  samples the QA MTF at identical recon settings is used.
%   d' / CD      : non-prewhitening observer for virtual discs.
%   fidelity     : RMSE (body), PSNR and SSIM in a soft-tissue window.
if nargin < 4, mtfRef = []; end
dx = obj.dx;  N = obj.N;
M.dose = R.dose;
M.diam = [4 6 8 12 16 24];

% ---- noise ROI ---------------------------------------------------------
nPix = round(6.4/dx);
if obj.isQA
    c  = (N+1)/2;
    c0 = round(c - 5.2/dx - nPix/2 + 0.5);   r0 = round(c - nPix/2 + 0.5);
else
    r0 = round(obj.centroid(1) - nPix/2);    c0 = round(obj.centroid(2) - nPix/2);
end
r0 = min(max(r0,1),N-nPix+1);  c0 = min(max(c0,1),N-nPix+1);
M.roi = [r0 c0 nPix];
nz  = R.noiseImg(r0:r0+nPix-1,c0:c0+nPix-1);
M.noise  = std(nz(:));
M.meanHU = mean(reshape(R.hu(r0:r0+nPix-1,c0:c0+nPix-1),[],1));
M.noiseMap = stdfilt(R.noiseImg,true(11));

% ---- NPS ---------------------------------------------------------------
Ls = 32;  st = 16;  accum = zeros(Ls);  cnt = 0;
for a = 1:st:(nPix-Ls+1)
    for b = 1:st:(nPix-Ls+1)
        s = nz(a:a+Ls-1,b:b+Ls-1);  s = s - mean(s(:));
        accum = accum + abs(fft2(s)).^2;  cnt = cnt + 1;
    end
end
nps2 = fftshift(accum/cnt)*dx^2/(Ls*Ls);
f  = (-Ls/2:Ls/2-1)/(Ls*dx);  df = 1/(Ls*dx);
[FX,FY] = meshgrid(f);  bn = round(hypot(FX,FY)/df);
npsR = zeros(1,Ls/2+1);
for k = 0:Ls/2, npsR(k+1) = mean(nps2(bn == k)); end
M.nps2 = nps2;  M.f2 = f;  M.npsR = npsR;  M.fR = (0:Ls/2)*df;

% ---- MTF ---------------------------------------------------------------
if obj.isQA
    [M.fM,M.mtf] = edgeMTF((R.hu + R.hu2)/2,obj);
elseif ~isempty(mtfRef)
    M.fM = mtfRef.fM;  M.mtf = mtfRef.mtf;
else
    M.fM = [];  M.mtf = NaN;
end
M.mtf50 = crossing(M.fM,M.mtf,0.5);
M.mtf10 = crossing(M.fM,M.mtf,0.1);

% ---- detectability -----------------------------------------------------
if obj.isQA, dH = obj.qa.dHU; else, dH = P.dHU; end
M.dHU = dH;
M.dp  = ctlab.detect(M.fR,M.npsR,M.fM,M.mtf,M.diam,dH,dx);
M.thr = dH*2./M.dp;                                  % contrast for d' = 2

% ---- QA disc CNR -------------------------------------------------------
M.cnr = NaN(1,6);
if obj.isQA
    c = (N+1)/2;  [X,Y] = meshgrid(((1:N)-c)*dx);
    for q = 1:6
        rr = hypot(X-obj.qa.cen(q,1),Y-obj.qa.cen(q,2));  aq = obj.qa.diam(q)/20;
        inner = rr <= max(0.7*aq,dx);
        ring  = rr > aq+0.3 & rr < aq+0.8 & obj.W == 1 & obj.B == 0;
        M.cnr(q) = abs(mean(R.hu(inner)) - mean(R.hu(ring)))/M.noise;
    end
end

% ---- fidelity ----------------------------------------------------------
msk = imerode(obj.mask,strel('disk',3));
M.rmse = sqrt(mean((R.hu(msk) - obj.hu(msk)).^2));
w1 = [-160 240];
A  = (min(max(R.hu,w1(1)),w1(2)) - w1(1))/diff(w1);
Bt = (min(max(obj.hu,w1(1)),w1(2)) - w1(1))/diff(w1);
M.psnr = psnr(A,Bt);
M.ssim = ssim(A,Bt);
end

function [fM,mt] = edgeMTF(img,obj)
N = obj.N;  dx = obj.dx;  c = (N+1)/2;
[X,Y] = meshgrid(((1:N)-c)*dx);
q  = obj.qa;
r  = hypot(X-q.edgeC(1),Y-q.edgeC(2));
lo = q.edgeR - 0.9;  hi = q.edgeR + 0.9;  bw = dx/4;
sel = r >= lo & r < hi;
nb  = round((hi-lo)/bw);
idx = min(floor((r(sel)-lo)/bw)+1,nb);
esf = accumarray(idx,img(sel),[nb 1],@mean,NaN);
ctr = lo + bw*((1:nb)'-0.5);
ok  = ~isnan(esf);
esf = interp1(ctr(ok),esf(ok),ctr,'linear','extrap');
lsf = -gradient(esf,bw);
hw  = 0.5 - 0.5*cos(2*pi*((0:nb-1)')/(nb-1));
lsf = lsf.*hw;
m   = abs(fft(lsf,2048));  m = m/m(1);
fa  = (0:2047)'/2048/bw;
keep = fa <= 6.5;
fM = fa(keep);  mt = m(keep);
end

function f0 = crossing(f,m,lvl)
f0 = NaN;
if isempty(f) || any(isnan(m)), return; end
i = find(m < lvl,1);
if isempty(i) || i == 1, return; end
t  = (m(i-1)-lvl)/(m(i-1)-m(i));
f0 = f(i-1) + t*(f(i)-f(i-1));
end
