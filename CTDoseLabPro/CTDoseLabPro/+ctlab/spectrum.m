function w = spectrum(kvp,extraAl)
%SPECTRUM  Normalised detected-energy weights for a tube voltage.
%   Kramers photon spectrum x aluminium filtration x energy-integrating detector.
%   extraAl [mm] adds filtration (a stand-in for the tin filter used on the
%   high-kV tube of dual-source scanners).
if nargin < 2, extraAl = 0; end
S = ctlab.physics();
tAl = interp1([80 100 120 140],[2.5 3 4 5],kvp,'linear','extrap')/10 + extraAl/10;   % cm
mAl = exp(interp1(log(S.Eal),log(S.mAl),log(S.E),'pchip'));
phi = max(kvp - S.E,0)./S.E .* exp(-mAl*tAl);
w   = phi.*S.E;
w   = w/sum(w);
end
