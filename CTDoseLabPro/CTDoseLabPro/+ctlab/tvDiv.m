function d = tvDiv(x)
%TVDIV  Divergence of the normalised gradient (total-variation descent direction).
gx = [diff(x,1,2), zeros(size(x,1),1)];
gy = [diff(x,1,1); zeros(1,size(x,2))];
m  = sqrt(gx.^2 + gy.^2 + 2.5e-7);
px = gx./m;  py = gy./m;
d  = (px - [zeros(size(px,1),1) px(:,1:end-1)]) + ...
     (py - [zeros(1,size(py,2)); py(1:end-1,:)]);
end
