function dp = detect(fR,npsR,fM,mtf,diamMM,dHU,dx)
%DETECT  Non-prewhitening observer detectability index d' for circular
%   low-contrast discs, from measured MTF and NPS:
%       d'^2 = [ int |W|^2 MTF^2 df ]^2 / int |W|^2 MTF^2 NPS df
if isempty(fM) || any(isnan(mtf)) || isempty(npsR)
    dp = NaN(size(diamMM));  return;
end
fmax = 1/(2*dx);  fg = linspace(-fmax,fmax,128);
[U,V] = meshgrid(fg);  RHO = hypot(U,V);  dF = fg(2) - fg(1);
npsE = npsR;  npsE(1) = npsE(2);
mtfI = interp1(fM(:),mtf(:),RHO,'linear',0);
npsI = interp1(fR(:),npsE(:),RHO,'linear',npsE(end));
dp = zeros(size(diamMM));
for q = 1:numel(diamMM)
    D   = diamMM(q)/10;  a = D/2;
    arg = max(pi*D*RHO,1e-9);
    Wt  = dHU*(pi*a^2)*2*besselj(1,arg)./arg;
    num = sum(sum(abs(Wt).^2.*mtfI.^2))*dF^2;
    den = sum(sum(abs(Wt).^2.*mtfI.^2.*npsI))*dF^2;
    dp(q) = num/sqrt(den);
end
end
