function D = dualEnergy(obj,P,kvL,kvH,filtH)
%DUALENERGY  Dual-kV acquisition, material decomposition and VMI source maps.
%   Low tube: kvL.  High tube: kvH with extra filtration filtH [mm Al-eq] (tin-like).
%   Returns water / bone density maps (Wi, Bi) from which virtual
%   monoenergetic images are synthesised with ctlab.vmi.
S = ctlab.physics();
P.bh = true;                       % dual-energy needs the polychromatic beam model
theta = (0:P.views-1)*180/P.views;
[PW,PB] = ctlab.project(obj,theta);
mAsEff  = ctlab.effectiveMas(obj,P);
% raw (uncorrected) projections for decomposition
[pL,~,wL] = ctlab.acquire(PW,PB,P,kvL,mAsEff,0,P.seed,false,false);
[pH,~,wH] = ctlab.acquire(PW,PB,P,kvH,mAsEff,filtH,P.seed+7,false,false);
[Aw,Ab]   = ctlab.decompose(pL,pH,wL,wH,12);
Wi = iradon(Aw/obj.dx,theta,'linear',P.filter,P.cutoff,obj.N);
Bi = iradon(Ab/obj.dx,theta,'linear',P.filter,P.cutoff,obj.N);
% water-corrected single-kV images (same noise realisations) for display
pLc = ctlab.acquire(PW,PB,P,kvL,mAsEff,0,P.seed,true,false);
pHc = ctlab.acquire(PW,PB,P,kvH,mAsEff,filtH,P.seed+7,true,false);
D.lowHU  = 1000*(iradon(pLc/obj.dx,theta,'linear',P.filter,P.cutoff,obj.N) - S.muW70)/S.muW70;
D.highHU = 1000*(iradon(pHc/obj.dx,theta,'linear',P.filter,P.cutoff,obj.N) - S.muW70)/S.muW70;
D.Wi = Wi;  D.Bi = Bi;  D.theta = theta;
D.dose = ctlab.dose(P,mAsEff,obj.deff);
D.dose.ctdi = 0.5*D.dose.ctdi*((kvL/P.kvp)^2.5 + (kvH/P.kvp)^2.5);   % two tubes, each half the mAs-equivalent
D.dose.ssde = D.dose.ctdi*D.dose.f;
D.kvL = kvL;  D.kvH = kvH;  D.filtH = filtH;
D.meanE = [sum(wL.*S.E) sum(wH.*S.E)];
end
