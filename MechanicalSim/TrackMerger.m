clear all
%%%% Load information
    DataA = load('TrackSeg18Info');
    ThetaA = DataA.Theta;
    XeffA  = DataA.Xeff;
    XhorA  = DataA.Xhor;
    %XhorA  = XhorA(1:end-1);
    YA     = DataA.Y;

    DataB = load('TrackSeg19Info');
    ThetaB = DataB.Theta;
    XeffB  = DataB.Xeff;
    XhorB  = DataB.Xhor;
    %XhorB  = XhorB(1:end-1);
    YB     = DataB.Y;
    
    
%%%% Merging
    Nx = length(ThetaA)+length(ThetaB);
    
    TransitionVector = 1./( 1 + exp( -30*( (XhorA/XhorA(end))-0.5 ) ) );
    
    figure(1)
    plot(XhorA,TransitionVector)
    
    Y     =  flip(YA).*TransitionVector           + YB.*(1-TransitionVector);
    Xhor  = (XhorA).*TransitionVector             + XhorB.*(1-TransitionVector);
    Xeff  = (XeffA).*TransitionVector(2:end)      + XeffB.*(1-TransitionVector(2:end));
    
    figure(2)
    plot(XhorA,flip(YA),'r',XhorB,YB,'b',Xhor,Y,'g')
    legend('inverted A','B','Comb')
    
    
    DeltaY = Y(1:end-1)-Y(2:end);
    DeltaX = Xhor(1:end-1)-Xhor(2:end);
    
    DYDX = DeltaY./DeltaX;
    Theta = atan(DYDX);
    
    figure(3)
    plot(Xhor(1:end-1),DYDX,'r',XeffB,ThetaB,'b',XeffA,-flip(ThetaA),'g',[0 Xhor(end)],[0 0],'k')
    legend('dydx','b','a')
    
    figure(4)
    plot(Xhor(1:end-1),Theta)
    legend('theta')
    
%%%% Save info
    
   %save("Track3.mat","Theta","Xeff","Xhor","Y")   
    