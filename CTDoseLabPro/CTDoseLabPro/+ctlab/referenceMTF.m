function ref = referenceMTF(P,N)
%REFERENCEMTF  System MTF for the current reconstruction settings, measured
%   on a noise-free scan of the QA phantom (used for patient-sample d').
Pq = P;  Pq.aec = false;
qa = ctlab.makeQA(N,30,true);
R  = ctlab.runScan(qa,Pq,true);
M  = ctlab.analyze(qa,R,Pq);
ref = struct('fM',M.fM,'mtf',M.mtf,'mtf50',M.mtf50,'mtf10',M.mtf10);
end
