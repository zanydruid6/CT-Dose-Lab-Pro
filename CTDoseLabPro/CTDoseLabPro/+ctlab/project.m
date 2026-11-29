function [PW,PB] = project(obj,theta)
%PROJECT  Parallel-beam line integrals of the water / bone material maps [cm].
PW = radon(obj.W,theta)*obj.dx;
PB = radon(obj.B,theta)*obj.dx;
end
