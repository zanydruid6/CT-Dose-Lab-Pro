function obj = finishObject(W,B,dx,name)
%FINISHOBJECT  Wrap material maps into the object struct used everywhere.
S = ctlab.physics();
N = size(W,1);
mu = S.muW70*W + S.muB70*B;
obj.N = N;  obj.dx = dx;  obj.W = W;  obj.B = B;
obj.hu = 1000*(mu - S.muW70)/S.muW70;
obj.name = name;  obj.isQA = false;  obj.qa = [];  obj.meta = struct();
msk = obj.hu > -300;
if any(msk(:))
    L = bwareafilt(msk,1);  L = imfill(L,'holes');
else
    L = msk;
end
obj.mask = L;
obj.deff = 2*sqrt(nnz(L)*dx^2/pi);                       % equivalent-area diameter [cm]
[r,c] = find(L);
if isempty(r), obj.centroid = [N/2 N/2]; else, obj.centroid = [mean(r) mean(c)]; end
end
