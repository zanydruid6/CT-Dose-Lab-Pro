function mAs = effectiveMas(obj,P)
%EFFECTIVEMAS  Tube current-time product after (optional) automatic exposure control.
S = ctlab.physics();
mAs = P.mAs;
if P.aec
    mAs = P.mAs*exp(0.6*S.muW70*(obj.deff - 20));
    mAs = min(max(mAs,0.4*P.mAs),1000);
end
end
