function S = physics()
%PHYSICS  Energy grid, attenuation tables and global constants.
%   Water and cortical-bone-like attenuation (NIST-style tabulated values,
%   log-log interpolated) on a 30-140 keV grid in 5 keV steps.
persistent C
if ~isempty(C), S = C; return; end
Et = [30 40 50 60 80 100 150];
mw = [0.3756 0.2683 0.2269 0.2059 0.1837 0.1707 0.1505];            % water  [cm2/g]
mb = [1.331  0.6655 0.4242 0.3148 0.2229 0.1855 0.1480]*1.92;       % bone   [1/cm] (rho = 1.92)
E  = 30:5:140;
S.E     = E;
S.muW   = exp(interp1(log(Et),log(mw),log(E),'pchip'));
S.muB   = exp(interp1(log(Et),log(mb),log(E),'pchip'));
S.i70   = find(E == 70);
S.muW70 = S.muW(S.i70);
S.muB70 = S.muB(S.i70);
S.k0    = 1200;           % photons per detector element per mAs at 120 kVp (arbitrary calibration)
S.Eal   = Et;
S.mAl   = [1.128 0.5685 0.3681 0.2778 0.2018 0.1704 0.1378]*2.70; % aluminium [1/cm]
C = S;
end
