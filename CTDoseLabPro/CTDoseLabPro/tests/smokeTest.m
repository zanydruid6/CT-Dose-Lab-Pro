%SMOKETEST  Headless check of the ctlab engine (no GUI). Run:  >> run('tests/smokeTest.m')
addpath(fileparts(fileparts(mfilename('fullpath'))));
root = fileparts(fileparts(mfilename('fullpath')));
P = struct('kvp',120,'mAs',150,'views',360,'N',192,'aec',true,'bh',true,'bhCorr',true, ...
    'skull',true,'dHU',30,'sigE',5,'method','FBP','filter','Hamming','cutoff',1, ...
    'iters',30,'tv',0.3,'seed',1);
fprintf('\n=== QA phantom ===\n');
obj = ctlab.makeQA(P.N,P.dHU,true);
R = ctlab.runScan(obj,P);   M = ctlab.analyze(obj,R,P);
fprintf('noise %.1f HU | MTF50 %.2f lp/cm | d''(8mm) %.2f | SSIM %.3f | CTDIvol %.1f mGy\n', ...
    M.noise,M.mtf50,M.dp(3),M.ssim,M.dose.ctdi);
ref = ctlab.referenceMTF(P,P.N);
files = dir(fullfile(root,'samples','sample*.mat'));
for k = 1:numel(files)
    o = ctlab.loadSample(fullfile(files(k).folder,files(k).name),P.N);
    R = ctlab.runScan(o,P);   M = ctlab.analyze(o,R,P,ref);
    fprintf('%-34s deff %4.1f cm | mAs %4.0f | noise %5.1f HU | SSIM %.3f | d''(8mm) %.2f\n', ...
        o.name,o.deff,R.dose.mAsEff,M.noise,M.ssim,M.dp(3));
end
fprintf('\n=== Dual-energy (abdomen) ===\n');
D = ctlab.dualEnergy(o,P,80,140,10);
v = ctlab.vmi(D.Wi,D.Bi,70);
msk = imerode(o.mask,strel('disk',6));
fprintf('VMI 70 keV bias in body: %.2f HU (expect ~0)\n',mean(v(msk) - o.hu(msk)));
fprintf('\nAll good.\n');
