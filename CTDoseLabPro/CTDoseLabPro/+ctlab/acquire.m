function [p,N0,w] = acquire(PW,PB,P,kvp,mAs,extraAl,seed,corrBH,noNoise)
%ACQUIRE  Polychromatic CT acquisition -> post-log projections [cm of water at 70 keV].
%   Transmission = sum_k w_k exp(-(muW_k*PW + muB_k*PB)), Poisson + electronic noise,
%   log transform and optional water beam-hardening linearisation.
S = ctlab.physics();
w = ctlab.spectrum(kvp,extraAl);
keep = find(w > 1e-5*max(w));
if P.bh
    T = zeros(size(PW));
    for k = keep
        T = T + w(k)*exp(-(S.muW(k)*PW + S.muB(k)*PB));
    end
else
    T = exp(-(S.muW70*PW + S.muB70*PB));       % monoenergetic 70 keV
end
N0 = S.k0*mAs*(kvp/120)^2;
Nd = N0*T;
if noNoise
    Nn = Nd;
else
    rng(seed,'twister');
    Nn = Nd + sqrt(Nd).*randn(size(Nd)) + P.sigE*randn(size(Nd));
end
Nn = max(Nn,1);
p  = -log(Nn/N0);
if corrBH && P.bh
    L = linspace(0,45,400);  q = zeros(size(L));
    for k = keep, q = q + w(k)*exp(-S.muW(k)*L); end
    cf = polyfit(-log(q),S.muW70*L,3);
    p  = polyval(cf,p);
end
end
