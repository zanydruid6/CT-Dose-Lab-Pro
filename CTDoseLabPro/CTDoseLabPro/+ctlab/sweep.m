function T = sweep(obj,P,name,vals,mtfRef,progressFcn)
%SWEEP  Automated parameter sweep (mAs, kVp or views).
if nargin < 6, progressFcn = []; end
n = numel(vals);
T.vals = vals;  T.dose = zeros(1,n);  T.ssde = zeros(1,n);  T.noise = zeros(1,n);
T.ssim = zeros(1,n);  T.psnr = zeros(1,n);  T.dp = zeros(n,6);  T.mtf50 = zeros(1,n);
for k = 1:n
    Q = P;
    switch name
        case 'mAs',   Q.mAs = vals(k);
        case 'kVp',   Q.kvp = vals(k);
        otherwise,    Q.views = round(vals(k));
    end
    R = ctlab.runScan(obj,Q);
    M = ctlab.analyze(obj,R,Q,mtfRef);
    T.dose(k) = M.dose.ctdi;  T.ssde(k) = M.dose.ssde;  T.noise(k) = M.noise;
    T.ssim(k) = M.ssim;  T.psnr(k) = M.psnr;  T.dp(k,:) = M.dp;  T.mtf50(k) = M.mtf50;
    if ~isempty(progressFcn), progressFcn(k/n); end
end
end
