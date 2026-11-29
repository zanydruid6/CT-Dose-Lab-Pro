function out = denoise(img,method,strength,win)
%DENOISE  Post-reconstruction denoising in a display window (HU).
%   methods: None | Gaussian | Median | NLM | TV
lo = win(1);  hi = win(2);
I  = (min(max(img,lo),hi) - lo)/(hi - lo);
switch method
    case 'Gaussian', J = imgaussfilt(I,0.5 + 2.5*strength);
    case 'Median',   J = medfilt2(I,[3 3]);
    case 'NLM',      J = imnlmfilt(I,'DegreeOfSmoothing',0.01 + 0.15*strength);
    case 'TV',       J = tvChambolle(I,0.02 + 0.25*strength,40);
    otherwise,       J = I;
end
out = J*(hi - lo) + lo;
end

function u = tvChambolle(f,lambda,iters)
% Chambolle (2004) projection algorithm for the ROF model
tau = 0.125;
p1 = zeros(size(f));  p2 = p1;
for n = 1:iters
    d  = dv(p1,p2) - f/lambda;
    gx = [diff(d,1,2), zeros(size(d,1),1)];
    gy = [diff(d,1,1); zeros(1,size(d,2))];
    den = 1 + tau*sqrt(gx.^2 + gy.^2);
    p1 = (p1 + tau*gx)./den;
    p2 = (p2 + tau*gy)./den;
end
u = f - lambda*dv(p1,p2);
end

function d = dv(px,py)
d = (px - [zeros(size(px,1),1) px(:,1:end-1)]) + ...
    (py - [zeros(1,size(py,2)); py(1:end-1,:)]);
end
