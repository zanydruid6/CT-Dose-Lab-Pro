function img = recon(pp,theta,N,P)
%RECON  Reconstruct an image from line integrals given in pixel units.
if strcmp(P.method,'FBP')
    img = iradon(pp,theta,'linear',P.filter,P.cutoff,N);
else
    img = ctlab.sirt(pp,theta,N,P.iters,P.tv);
end
end
