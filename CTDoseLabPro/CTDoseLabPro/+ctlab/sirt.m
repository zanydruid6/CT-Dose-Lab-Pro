function x = sirt(pp,theta,N,iters,tv)
%SIRT  Simultaneous iterative reconstruction with non-negativity and a TV step.
A  = @(v) radon(v,theta);
AT = @(y) iradon(y,theta,'linear','none',1,N)*(2*numel(theta)/pi);   % adjoint (back-projection)
rs = A(ones(N));  rs(rs < 1e-3) = Inf;  Rinv = 1./rs;
cs = AT(ones(size(pp)));  cs = max(cs,0.05*max(cs(:)));
x  = zeros(N);
beta = 0.002*tv;
for k = 1:iters
    x = x + AT(Rinv.*(pp - A(x)))./cs;
    x = max(x,0);
    if beta > 0, x = x + beta*ctlab.tvDiv(x); end
end
end
