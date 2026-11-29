function hu = vmi(Wi,Bi,keV)
%VMI  Virtual monoenergetic image [HU] from material-density maps.
[mw,mb] = ctlab.muAt(keV);
hu = 1000*((mw*Wi + mb*Bi) - mw)/mw;
end
