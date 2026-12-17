clear all

rng('shuffle')
%%%%  Original distribution  %%%%

    %Freq =[1000 750 100 1 1 1];
    %Freq =[31 23 17  7 1 1]; %Base
    %Freq =[31 18 15 10 5 1]; %BSB
    %Freq =[61  6  3  1 0 0]; %Brando
     Freq =[20 50 30 10 0 0]; %Pesado
    
    %S =[0 0.02 0.04 0.06 0.08 0.1];
    S =[0 0.012 0.024 0.036 0.048 0.06];
    Prob = Freq/sum(Freq);

    figure(1)
    plot(S,Prob)


%%%%  Distrbution interpolation %%%

    Nint = 21;
    Sint = S(1):(S(end)-S(1))/Nint:S(end);
    FreqInt = 0*Sint;


    Freq1 = Freq(2);%%% Loop variables
    Freq0 = Freq(1);
    S1 = S(2);
    S0 = S(1);
    
    Svar = 0;
    
    j=2;
    for i=1:1:Nint
        Svar=Sint(i);
        asd=0;
        
        if Svar > S1
            j=j+1;
            S0 = S1;
            S1 = S(j);
            
            Freq0 = Freq1;
            Freq1 = Freq(j);
            asd=0;
        end
        
        FreqInt(i) = Freq0 + (Freq1-Freq0)*(Svar-S0)/(S1-S0);
        asd=0;
    end
    
    ProbInt = FreqInt/sum(FreqInt);
    
    figure(2)
    plot(S,Prob,'r',Sint,ProbInt,'b')
    
    
%%%% Double tail distribution
    Sdt = [-flip(Sint(2:end)) Sint];
    Freqdt = [flip(FreqInt(2:end)) FreqInt];
    ProbDT = Freqdt/sum(Freqdt);

    figure(3)
    plot(Sdt,ProbDT,'r',Sint,ProbInt,'b')
    
    CumulativeProb = 0*ProbDT;
    
    CumulativeProb(1)=ProbDT(1);
    
    for i=2:1:2*Nint+1
        CumulativeProb(i) = CumulativeProb(i-1) + ProbDT(i);
    end
    
    figure(4)
    plot(Sdt,CumulativeProb)
    
%%%% Track Construction
    Xend=40;                  % Track length [km]
    DeltaX=0.5;               % Track base length [km]
    X=0:DeltaX:Xend;          % Track coordinate 
    
    Nx=length(X);
    
    Strack = 0*X;           % Track slope
    Num=[];
    for i=1:1:Nx
        J=rand(1);
        %Num = [ J Num];
        CumulativeSorted = CumulativeProb(CumulativeProb>=J);
        ProbIndex = CumulativeSorted(1);
        SlopeNew = Sdt(CumulativeProb==ProbIndex);
        SlopeNew = SlopeNew(end);
        Strack(i) = SlopeNew;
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
    
    
    
    
    
    
    
    
    