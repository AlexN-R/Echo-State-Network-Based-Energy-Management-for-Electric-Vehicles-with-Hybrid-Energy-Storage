function [State] = CoordToState(Xcoord,Xmin,DeltaX)

    State = Xmin + (Xcoord-1).*DeltaX;

end

