function L = doseLab(obj,P,fracs,method,strength,progressFcn)
%DOSELAB  Low-dose simulation: the same patient scanned at fractions of the
%   reference dose, with and without a post-reconstruction denoiser.
%   Fidelity is measured against the noise-free reconstruction.
if nargin < 6, progressFcn = []; end
S = ctlab.physics();
win = [-160 240];
theta = (0:P.views-1)*180/P.views;
[PW,PB] = ctlab.project(obj,theta);
mAsEff  = ctlab.effectiveMas(obj,P);
toHU = @(m) 1000*(m - S.muW70)/S.muW70;
pr  = ctlab.acquire(PW,PB,P,P.kvp,mAsEff,0,P.seed,P.bhCorr,true);
ref = toHU(ctlab.recon(pr/obj.dx,theta,obj.N,P));
nw  = @(x) (min(max(x,win(1)),win(2)) - win(1))/diff(win);
n   = numel(fracs);
L.fracs = fracs;  L.ref = ref;  L.raw = cell(1,n);  L.dn = cell(1,n);
L.ctdi = zeros(1,n);  L.ssde = zeros(1,n);
L.psnrRaw = zeros(1,n);  L.ssimRaw = zeros(1,n);  L.psnrDn = zeros(1,n);  L.ssimDn = zeros(1,n);
L.errSD = zeros(1,n);  L.errSDdn = zeros(1,n);
nPix = round(6.4/obj.dx);
r0 = min(max(round(obj.centroid(1)-nPix/2),1),obj.N-nPix+1);
c0 = min(max(round(obj.centroid(2)-nPix/2),1),obj.N-nPix+1);
if obj.isQA
    c = (obj.N+1)/2;  c0 = round(c - 5.2/obj.dx - nPix/2 + 0.5);  r0 = round(c - nPix/2 + 0.5);
end
rs = r0:r0+nPix-1;  cs = c0:c0+nPix-1;
for k = 1:n
    m = mAsEff*fracs(k);
    p = ctlab.acquire(PW,PB,P,P.kvp,m,0,P.seed,P.bhCorr,false);
    h = toHU(ctlab.recon(p/obj.dx,theta,obj.N,P));
    d = ctlab.denoise(h,method,strength,win);
    L.raw{k} = h;  L.dn{k} = d;
    D = ctlab.dose(P,m,obj.deff);  L.ctdi(k) = D.ctdi;  L.ssde(k) = D.ssde;
    L.psnrRaw(k) = psnr(nw(h),nw(ref));  L.ssimRaw(k) = ssim(nw(h),nw(ref));
    L.psnrDn(k)  = psnr(nw(d),nw(ref));  L.ssimDn(k)  = ssim(nw(d),nw(ref));
    e1 = h(rs,cs) - ref(rs,cs);  e2 = d(rs,cs) - nw2hu(nw(ref(rs,cs)),win);
    L.errSD(k)   = std(e1(:));
    L.errSDdn(k) = std(e2(:));
    if ~isempty(progressFcn), progressFcn(k/n); end
end
end

function h = nw2hu(a,win)
h = a*diff(win) + win(1);
end
