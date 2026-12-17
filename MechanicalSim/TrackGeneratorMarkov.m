clear all
rng('shuffle')
%%%% Load track Accumulated probality matrix
    TrackProb = load('TrackSlopeProbAccumulated.mat');
    TrackSlopeProbAccumulated = TrackProb.TrackSlopeProbAccumulated;
    
    Ns = width(TrackSlopeProbAccumulated);
    
%%%% Track Construction
    
    Xend=16;                  % Track length [km]
    DeltaX=0.5;               % Track base length [km]
    X=0:DeltaX:Xend;          % Track coordinate 
    
    Nx=length(X);
    
    Strack = 0*X;             % Track slope
    Num=[];
    
    CurrentSlopeIndex = 21;      % Markov chain states
    NewSlopeIndex = 21;
    SlopeVector = (-(Ns-1)/2:1:(Ns-1)/2);
    for i=1:1:Nx
        J=rand(1);
        CumulativeProbVector = TrackSlopeProbAccumulated(:,CurrentSlopeIndex);     %Markov Chain
        
        SlopeSorted = SlopeVector(CumulativeProbVector>=J);
        SlopeNew    = SlopeSorted(1);
        
        NewSlopeIndex = SlopeNew + ((Ns-1)/2) + 1;
        
        Strack(i) = SlopeNew/100;
        CurrentSlopeIndex=NewSlopeIndex;
    end
    %Num
    ThetaTrack = asin(Strack);
    
    figure(5)
    plot(X,Strack)
    title('Slope')
    
    
    TrackX = [ 0*Strack];
    TrackY = [ 0*Strack];
    
    for i=2:1:Nx+1 
        TrackX(i) = TrackX(i-1) + DeltaX*cos(ThetaTrack(i-1));
        TrackY(i) = TrackY(i-1) + DeltaX*sin(ThetaTrack(i-1));
    end
    
    figure(6)
    plot(TrackX,TrackY)
    title('Track')
    %ylim([-10 10])
    
%%%% Track filtering 
    %Resampling
    NewDeltaX = (DeltaX/10);
    X_rs = 0:NewDeltaX:Xend;           
    N_rs = length(X_rs);
    StrackReSample = zeros(1,N_rs); 
    
    
    S1 = Strack(2);%%% Loop variables
    S0 = Strack(1);
    x1 = X_rs(2);
    x0 = X_rs(1);
    
    Xvar = 0;
    
    j=2;
    for i=1:1:N_rs
        Xvar=X_rs(i);
        
        
        if Xvar > x1
            j=j+1;
            x0 = x1;
            x1 = X(j);
            
            S0 = S1;
            S1 = Strack(j);
            
        end
        
        StrackReSample(i) = S0 + (S1-S0)*(Xvar-x0)/(x1-x0);
        asd=0;
    end
    
    figure(7)
    plot(X,Strack,X_rs,StrackReSample,'X-')
    title('slope')
    legend('Original','Resample')
    
    % Filtering
    Nk=3;
    kernel = ones(1,2*Nk+1)/(2*Nk+1);
    
    StrackReSampleExtended = [zeros(1,Nk) StrackReSample zeros(1,Nk)];
    
    StrackReSampleFiltered = 0*StrackReSample;
    
    for i=1:1:N_rs
        StrackReSampleFiltered(i) = sum( kernel.*StrackReSampleExtended( i:i+(2*Nk) ) );
        
    end
    
    figure(8)
    plot(X,Strack,'b',X_rs,StrackReSampleFiltered,'r-.x')
    title('slope')
    legend('Original','Filtered')
    
    %New Track
    
    NewThetaTrack = asin(StrackReSampleFiltered);
    
    NewTrackX = 0*NewThetaTrack;
    NewTrackY = 0*NewThetaTrack;
    
    for i=2:1:N_rs+1 
        NewTrackX(i) = NewTrackX(i-1) + NewDeltaX*cos(NewThetaTrack(i-1));
        NewTrackY(i) = NewTrackY(i-1) + NewDeltaX*sin(NewThetaTrack(i-1));
    end
    
    figure(9)
    plot(TrackX,TrackY,'b',NewTrackX,NewTrackY,'r')
    %ylim([-10 10])
    title('smoth Track')
  
   %%%% Save info
   Theta = NewThetaTrack;   % Track slope
   Xeff  = X_rs;            % Track length
   Xhor  = NewTrackX;       % Track horizontal distance
      Y  = NewTrackY;       % Track height
    
   %save("TrackEInfo.mat","Theta","Xeff","Xhor","Y")
    
    
    
    
    
    
    
    