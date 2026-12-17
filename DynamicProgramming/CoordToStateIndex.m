function [StateIndex] = CoordToStateIndex(Xcoord,Nres)
    
    A = [1 Nres(1)];
    %StateIndex = A*[Xcoord(2);Xcoord(1)-1;];
    StateIndex = A*[Xcoord(1);Xcoord(2)-1;];
end

