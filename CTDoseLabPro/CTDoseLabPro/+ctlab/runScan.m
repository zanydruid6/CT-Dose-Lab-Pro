function R = runScan(obj,P,noiseFree)
%RUNSCAN  Full simulated scan of an object: two independent noise realisations,
%   reconstruction, and the noise-only image (r1 - r2)/sqrt(2).
if nargin < 3, noiseFree = false; end
theta = (0:P.views-1)*180/P.views;
[PW,PB] = ctlab.project(obj,theta);
mAsEff  = ctlab.effectiveMas(obj,P);
p1 = ctlab.acquire(PW,PB,P,P.kvp,mAsEff,0,P.seed,P.bhCorr,noiseFree);
S  = ctlab.physics();
r1 = 1000*(ctlab.recon(p1/obj.dx,theta,obj.N,P) - S.muW70)/S.muW70;
if noiseFree
    r2 = r1;
else
    p2 = ctlab.acquire(PW,PB,P,P.kvp,mAsEff,0,P.seed+1000,P.bhCorr,false);
    r2 = 1000*(ctlab.recon(p2/obj.dx,theta,obj.N,P) - S.muW70)/S.muW70;
end
R.theta = theta;  R.PW = PW;  R.PB = PB;  R.sino = p1;
R.hu = r1;  R.hu2 = r2;  R.noiseImg = (r1 - r2)/sqrt(2);
R.dose = ctlab.dose(P,mAsEff,obj.deff);
end
