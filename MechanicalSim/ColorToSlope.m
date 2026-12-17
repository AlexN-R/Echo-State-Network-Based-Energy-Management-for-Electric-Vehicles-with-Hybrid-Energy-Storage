function [Slope,SlopeRounded] = ColorToSlope(SlopeColorVector,SlopeValueVector,CenterPointSlopeColor)
    %SlopeColorVector = [230 169.5 134];
    %SlopeValueVector = [0    8     20];
    
    %Verify if the slope color ir valid
    if ( CenterPointSlopeColor>SlopeColorVector(1) )||( CenterPointSlopeColor<SlopeColorVector(end) )
        Slope=-2;           %Invalid value
        SlopeRounded=-2;
    
    else                    % If valid, interpolate the slope
        
        if ( CenterPointSlopeColor > SlopeColorVector(2) )
            alpha = (SlopeValueVector(2)-SlopeValueVector(1))/( SlopeColorVector(2)-SlopeColorVector(1) );
            beta  = SlopeValueVector(1);
            DeltaColor = CenterPointSlopeColor - SlopeColorVector(1);
            
            Slope = alpha*DeltaColor + beta;
            
        else
            alpha = (SlopeValueVector(3)-SlopeValueVector(2))/( SlopeColorVector(3)-SlopeColorVector(2) );
            beta  = SlopeValueVector(2);
            DeltaColor = CenterPointSlopeColor - SlopeColorVector(2);
            
            Slope = alpha*DeltaColor + beta;
            
        end
        
    end
    SlopeRounded = round(Slope);
    
end

