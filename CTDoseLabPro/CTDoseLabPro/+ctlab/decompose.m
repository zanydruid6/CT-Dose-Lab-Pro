function [Aw,Ab] = decompose(pL,pH,wL,wH,iters)
%DECOMPOSE  Projection-domain dual-energy material decomposition (water / bone).
%   Per-ray Newton solution of the 2x2 polychromatic forward model.
if nargin < 5, iters = 12; end
S  = ctlab.physics();
kL = find(wL > 1e-5*max(wL));   kH = find(wH > 1e-5*max(wH));
M  = [wL*S.muW', wL*S.muB'; wH*S.muW', wH*S.muB'];
A0 = M\[pL(:)'; pH(:)'];
Aw = max(reshape(A0(1,:),size(pL)),0);
Ab = max(reshape(A0(2,:),size(pL)),0);
for it = 1:iters
    [fL,aL,bL] = fwd(wL,kL,Aw,Ab,S);
    [fH,aH,bH] = fwd(wH,kH,Aw,Ab,S);
    rL = pL - fL;   rH = pH - fH;
    dt = aL.*bH - bL.*aH;   dt(abs(dt) < 1e-9) = 1e-9;
    Aw = max(Aw + (rL.*bH - bL.*rH)./dt,0);
    Ab = max(Ab + (aL.*rH - aH.*rL)./dt,0);
end
end

function [f,a,b] = fwd(w,k,Aw,Ab,S)
T = zeros(size(Aw));  a = T;  b = T;
for i = k
    t = w(i)*exp(-(S.muW(i)*Aw + S.muB(i)*Ab));
    T = T + t;  a = a + t*S.muW(i);  b = b + t*S.muB(i);
end
T = max(T,1e-12);
f = -log(T);  a = a./T;  b = b./T;
end
