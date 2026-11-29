function obj = fromHU(hu0,FOV,N,name)
%FROMHU  Build a simulation object from a square HU image covering FOV [cm].
hu = imresize(hu0,[N N],'bilinear');
[W,B] = ctlab.huToMaterials(hu);
obj = ctlab.finishObject(W,B,FOV/N,name);
obj.meta = struct();
end
