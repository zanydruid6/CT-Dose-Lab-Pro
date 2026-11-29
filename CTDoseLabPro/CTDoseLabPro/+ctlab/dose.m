function D = dose(P,mAsEff,deff)
%DOSE  CTDIvol model and size-specific dose estimate (AAPM TG-204, 32 cm phantom).
D.ctdi = 0.075*mAsEff*(P.kvp/120)^2.5;           % mGy (educational scaling)
D.f    = 3.704369*exp(-0.03671*deff);            % size conversion factor
D.ssde = D.ctdi*D.f;
D.deff = deff;
D.mAsEff = mAsEff;
end
