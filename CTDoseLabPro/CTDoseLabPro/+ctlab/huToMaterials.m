function [W,B] = huToMaterials(hu)
%HUTOMATERIALS  Two-material (water / cortical-bone) volume-fraction model.
%   HU < 0 : water-equivalent density 1 + HU/1000 (lung, fat, air).
%   HU > 0 : mixture of water and bone so that mu(70 keV) is reproduced.
S = ctlab.physics();
hu = min(max(hu,-1000),3000);
b  = zeros(size(hu));
pos = hu > 0;
b(pos) = (S.muW70*hu(pos)/1000) ./ (S.muB70 - S.muW70);
b = min(b,1);
W = (1 - b).*(hu > 0) + (1 + hu/1000).*(hu <= 0);
W = max(W,0);
B = b;
end
