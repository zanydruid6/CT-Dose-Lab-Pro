function [mw,mb] = muAt(Eq)
%MUAT  Water / bone attenuation [1/cm] at arbitrary energies (keV), 30-150 keV.
Et = [30 40 50 60 80 100 150];
mwt = [0.3756 0.2683 0.2269 0.2059 0.1837 0.1707 0.1505];
mbt = [1.331  0.6655 0.4242 0.3148 0.2229 0.1855 0.1480]*1.92;
Eq = min(max(Eq,30),150);
mw = exp(interp1(log(Et),log(mwt),log(Eq),'pchip'));
mb = exp(interp1(log(Et),log(mbt),log(Eq),'pchip'));
end
