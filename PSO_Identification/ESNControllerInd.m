function [R2comb,R2cap,R2bat,R2BatEffective,R2CapEffective,ErrorSqrt,ErrorSqrtBat,ErrorSqrtCap,Pb_neu,Pc_neu,NetStateComposed] = ESNControllerInd(Nt,dt,Weights,NetSizes,Nw,Pb_neuOtm,Pc_neuOtm,Pload,Vel,Theta,SoCb,SoCc,V_dcError,ResetFlag)
         
    %Time vectors
    R2comb = 0;
    R2cap  = 0;
    R2bat  = 0;
    Pb_neu = 0*Pb_neuOtm;
    Pc_neu = 0*Pb_neuOtm;
    
    RSSbat=0;
    RSScap=0;
    TSScap=0;
    TSSbat=0;
    
    ErrorSqrt    = 0;
    ErrorSqrtBat = 0;
    ErrorSqrtCap = 0;
    
    %R2 and Squared Error constants
    Pc_OtmAvg = mean(Pc_neuOtm);
    Pb_OtmAvg = mean(Pb_neuOtm);
    
    %Normalization constants
    %Pload_max = 7.0845e+04;             % [W]
    %Pload_max = 55000;                  % [W]
    Pload_max = 26000;                   % [W]
    
    Vel_med = 50/3.6;                    % [m/s]
    DeltaVel= 50/3.6;                    % [m/s]
    
    %NetVariables
    %NetSizes = [Nin,Nres,Nout];
    Nin  = NetSizes(1);
    Nres = NetSizes(2);
    Nout = NetSizes(3);
    
    Input = zeros(Nin,1);
    Output= zeros(Nout,1);
    
    i0 = 2.0/dt;                            % initial loop moment 
    DeltaI = i0/4;
    
    NetState = zeros(Nres,1);               % Net State
    NetStateComposed = zeros(Nres,Nt);    % Net state composed
    NetInputComposed = zeros(Nin ,Nt);    % Net state composed
    
    %Build Wres
    [Wres] = DecodeWeight2Matrix(NetSizes,Nw,Weights);
    
    %Build Wout
    Wout = zeros(Nout, Nres);
    %Wout(1,1) = 1;
    %Wout(2,2) = 1;
    
    %Wout(1,Nres-2)= 1;
    %Wout(2,Nres-1)= 1;
    %Wout(3,Nres)  = 1;
    
    Wout(1,Nres-7) = 1;
    Wout(2,Nres-6) = 1;
    Wout(3,Nres-5) = 1;
    Wout(4,Nres-4) = 1;
    Wout(5,Nres-3) = 1;
    Wout(6,Nres-2) = 1;
    Wout(7,Nres-1) = 1;
    Wout(8,Nres)   = 1;
    
    %Wout(1,Nres) = 1;
    
%Loop de tempo
    PloadVector    = zeros(1,30);
    VelVector      = zeros(1,200);
    FeedBackVector = zeros(1,30);
    AccelVector    = zeros(1,30);
    
    %AvgVelVector   = zeros(1,200);
    
    i=6;
    ErrorAreaBat=0;
    RefAreaBat=0;
    
    ErrorAreaCap=0;
    RefAreaCap=0;
    Acc=zeros(1,5);
    % metrics
    %Bat
    R2BatVector     = 0;
    R2BatEffective  = 0;
    RSSBatVector    = [0];      % Each treatment RSS for the battery times series
    TSSBatVector    = [0];      % Each treatment TSS for the battery times series
    AvgBatOutVector = [0];      % 
    SumOutputBat    =  0;       % Average net battery output for all treatments
    
    R2CapVector     = 0;
    R2CapEffective  = 0;
    RSSCapVector    = [0];      % Each treatment RSS for the capacitor times series
    TSSCapVector    = [0];      % Each treatment TSS for the capacitor times series
    AvgCapOutVector = [0];      % 
    SumOutputCap    =  0;       % Average net capacitor output for all treatments
    
    Index1=1;                   % Indexations constants
    Index2=2;                   %
    
    for i=3:1:Nt
        %Sample memory reset
        if ( ResetFlag(i) > 0 )||(i==Nt)
            PloadVector    = 0*PloadVector;
            VelVector      = 0*VelVector;
            FeedBackVector = 0*FeedBackVector;
            AccelVector    = 0*AccelVector;            
            Acc = 0*Acc;
            Pb_neu(i-1)    = 0;
            Pc_neu(i-1)    = 0;
            NetState       = 0*NetState; 
            
            %Metrics calculations withim treatments
            %Bat
            AvgBatOutVector(end) = SumOutputBat/(Index2-Index1);
            
            RSSBatVector(end) = sum( (Pb_neuOtm(Index1:Index2) - Pb_neu(Index1:Index2) ).^2 );
            TSSBatVector(end) = sum( (    AvgBatOutVector(end) - Pb_neu(Index1:Index2) ).^2 );
            
            RSSBatVector = [RSSBatVector 0];        
            TSSBatVector = [TSSBatVector 0];        
            AvgBatOutVector = [AvgBatOutVector 0];
            
            %Cap
            AvgCapOutVector(end) = SumOutputCap/(Index2-Index1);
            
            RSSCapVector(end) = sum( (Pc_neuOtm(Index1:Index2) - Pc_neu(Index1:Index2) ).^2 );
            TSSCapVector(end) = sum( (    AvgCapOutVector(end) - Pc_neu(Index1:Index2) ).^2 );
            
            RSSCapVector = [RSSCapVector 0];        
            TSSCapVector = [TSSCapVector 0];        
            AvgCapOutVector = [AvgCapOutVector 0];
            
            
            SumOutputCap = 0;
            SumOutputBat = 0;
            Index1 = Index2+1; %+1 or 2
        end
       
        %Input Sampling
        
        %PloadVector = [Pload(i-5) Pload(i-4) Pload(i-3) Pload(i-2) Pload(i-1)];
        %VelVector   = [Vel(i-5)   Vel(i-4)   Vel(i-3)   Vel(i-2)   Vel(i-1)];
        
        PloadVector(1:end-1)    = PloadVector(2:end);
        VelVector(1:end-1)      = VelVector(2:end);
        FeedBackVector(1:end-1) = FeedBackVector(2:end);
        AccelVector(1:end-1)    = AccelVector(2:end);
        Acc(1:end-1)            = Acc(2:end);
        %AvgVelVector(1:end-1)   = AvgVelVector(2:end);
        
        PloadVector(end)   = Pload(i-1);                     %Antigamente i-1
        VelVector(end)     = Vel(i-1);
        
        
        %FeedBackVector(end)  = Pc_neu(i-1)/10000 ; % Cap
        %FeedBackVector(end)  = Pb_neu(i-1)/4250;   % Bat LF USADO
        FeedBackVector(end)  = Pb_neu(i-1)/3000;  % Bat HF USADO
        
        AccelVector(end) = (Vel(i-1)-Vel(i-2))/dt;
        
        
        %Normalization
        PloadVectorNorm = (PloadVector/Pload_max);
        %PloadVectorNorm = PloadVector/Pload_max;
        %VelVectorNorm   = (VelVector-Vel_med)/DeltaVel;
        VelVectorNorm   = (VelVector)/(2*DeltaVel);
        AccelVectorNorm = AccelVector/2.0;
        
        
        SoCcHigh  = 1*(1/( 1 + exp( -40*( SoCc(i-1) - 0.8375 ) ) ))-0;
        SoCcLow   = 1*(1/( 1 + exp(  40*( SoCc(i-1) + 0.5125 ) ) ))-0;
        %SOCcInput = SoCcHigh - SoCcLow;
        SOCcInput = (SoCc(i-1)-0.75)/0.25;
        
        SoCbHigh  = 1*(1/( 1 + exp( -25*( SoCb(i-1) - 0.715 ) ) ))-0;
        SoCbLow   = 1*(1/( 1 + exp(  25*( SoCb(i-1) - 0.325 ) ) ))-0;
        %SOCbInput = SoCbHigh - SoCbLow;
        SOCbInput = (SoCb(i-1) - 0.55)/0.45;
        
        Error_dcHigh  = 1*(1/( 1 + exp( -0.66*( V_dcError(i-1) - 7.5 ) ) ) )-0;
        Error_dcLow   = 1*(1/( 1 + exp(  0.66*( V_dcError(i-1) + 7.5 ) ) ) )-0;
        %Error_dcInput = Error_dcHigh - Error_dcLow;
        Error_dcInput = V_dcError(i-1)/7.5;
        
        ThetaHigh  = 1*(1/( 1 + exp( -200*( Theta(i-1) - 0.020 ) ) ) )-0;
        ThetaLow   = 1*(1/( 1 + exp(  200*( Theta(i-1) + 0.020 ) ) ) )-0;
        %ThetaInput = ThetaHigh - ThetaLow;
        ThetaInput = Theta(i-1)/0.020;
        
        %Input assembling
        %Input(1:5)  = PloadVectorNorm(end-4:end);
        %Input(6:10) = VelVectorNorm(end-4:end);
        %Input(1)     = FeedBackVector(end);
        Input(1:3)   = [PloadVectorNorm(end-21) PloadVectorNorm(end-11) PloadVectorNorm(end)];
        Input(4:6)   = [VelVectorNorm(end-21) VelVectorNorm(end-11) VelVectorNorm(end)];
        %Input(7:8)   = [SoCcHigh SoCcLow];
        %Input(9:10)  = [SoCbHigh SoCbLow];
        %Input(11:12) = [Error_dcHigh Error_dcLow];
        %Input(13:14) = [ThetaHigh ThetaLow];
        Input(7)  = [SOCcInput];
        Input(8)  = [SOCbInput];
        Input(9)  = [Error_dcInput];
        Input(10) = [ThetaInput];
        %Input(11:13) = [AccelVectorNorm(end) AccelVectorNorm(end-4) AccelVectorNorm(end-8)];%Control BAT USASO
        %Input(11:13) = [AccelVectorNorm(end) AccelVectorNorm(end-4) (Pb_neu(i-1)-1250)/1250];%Control BAT TESTE 6out
        %Input(11:13) = [AccelVectorNorm(end) AccelVectorNorm(end-4) (Pb_neu(i-1)-2500)/2500];%
        Input(11:13) = [AccelVectorNorm(end-11) AccelVectorNorm(end) mean(VelVector)/(26)];%
        %Input(11:13) = [AccelVectorNorm(end) AccelVectorNorm(end-4)
        %(Pb_neu(i-1)-500)/500];%Aux
        %Input(11:13) = [AccelVectorNorm(end) AccelVectorNorm(end-4) (Pc_neu(i-1)-5000)/6000];%Control cap
        
        %Input(14:16) = [FeedBackVector(end)  FeedBackVector(end-4) sum(VelVector)/(26*200)];%Control bat LF USADO 
        %Input(14:16) = [(Pb_neu(i-1)-2500)/1250  (Pb_neu(i-1)-3750)/1250 sum(VelVector)/(26*200)];%Control bat LF TESTE
        %Input(14:16) = [(Pb_neu(i-1)-2500)/1250  (Pb_neu(i-1)-3750)/1250 mean(VelVector)/(26)];%Control bat LF TESTE melhor
        %Input(14:16) = [(Pb_neu(i-1)-5000)/2500  (Pb_neu(i-1)-7500)/2500 mean(VelVector)/(26)];% -06/03
        %Input(14:16) = [(Pb_neu(i-1)-1500)/1500  (Pb_neu(i-1)+1250)/1250 sum(VelVector)/(26*200)];%Control Bat HF
        %Input(14:16) = [(Pb_neu(i-1)-1000)/500  (Pb_neu(i-1)-1500)/500 mean(VelVector)/(26)];%ControlBatHF
        %Input(14:16) = [(Pc_neu(i-1)+1000)/6000  (Pc_neu(i-1)+7000)/6000 sum(VelVector)/(26*200)];%Control Cap
        Input(14:17) = [(Pb_neu(i-1)-3000)/1000  (Pb_neu(i-1)-4000)/1000 (Pb_neu(i-1)-5000)/1000 (Pb_neu(i-1)-6000)/1000];%
        Input(18:21) = [(Pb_neu(i-1)-7000)/1000  (Pb_neu(i-1)-8000)/1000 (Pb_neu(i-1)-9000)/1000 (Pb_neu(i-1)-10000)/1000];%
        
        %Input(11) = [SOCcInput];
        %Input(12) = [SOCbInput];
        %Input(13) = [Error_dcInput];
        %Input(14) = [ThetaInput];
        %Input(15) = [FeedBackVector(end)];
        
        %if i==474
        %    Vel(i)
        %    Pload(i)
        %    asd=0;
        %end
        
        %Echo State Network calculation
        [ Output, NetState] = EchoStateNetwork(Input,NetState,NetSizes,Wres,Wout);
        
        NetStateComposed(:,i) = [NetState];
        %NetInputComposed(:,i) = [Input];
        %Denormalziation
        
        %Pc_neu(i) = 18500*( 1.1*Output(2) - 0.7*Output(1) - 0.1 ); %2o 
        %Pc_neu(i) = -2000 + 16800*(Output(2)^3) - 11500*(Output(1)^3);USADO
        
        %Capacitor
        %Pc_neu(i) = Pc_neu(i-1) + 1000*(( Output(1) - Output(2) )^3); %2o 1000
        Pc_neu(i) = 10000*Output(1) - 10000*Output(2) + 2000*Output(3) - 2000*Output(4) ; %2o 1000
        
        if(Pc_neu(i)>14500)
          Pc_neu(i)=14500;
        end
        
        if(Pc_neu(i)<-12250)
          Pc_neu(i)=-12250;
        end
        
        %Pc_neu(i) =  mean(Acc(end-2:end));
        
        %Battery
        %Pb_neu(i) = 13500*( 0.75*Output(2) + 0.25 - 0.25*Output(1) );
        %Pb_neu(i) = 13500*( 0.7*Output(2) - 0.3*Output(1) + 0.3); usado
        
        %Acc = Acc + 10*(( 2*Output(1)-1 )^3) + 30*(( 2*Output(2)-1 )^7);
        %Acc(end) = Acc(end-1) + 250*(( 2*Output(1)-1 )^3) + 0*(( 2*Output(2)-1 )^7);
        
        %Acc(end) = Acc(end-1) + 150*(( Output(1) - Output(2) )^3);%Melhor 
        %if(Acc(end)>5300)
        %  Acc(end)=5300;
        %end        
        %if(Acc(end)<0)
        %  Acc(end)=0;
        %end
        %Pb_neu(i) =  mean(Acc);
        
        %BatLF %100 para part dia 26
        %Pb_neu(i) = Pb_neu(i-1) + 100*((Output(1)^3) - (Output(2)^3) + (Output(3)^2) - (Output(4)^2) + (Output(5)^1) - (Output(6)^1));%Usado 40
        %Pb_neu(i) = Pb_neu(i-1) + 500*((Output(1)^3) - (Output(2)^3) + (Output(3)^2) - (Output(4)^2) + (Output(5)^1) - (Output(6)^1));%Usado 40 150
        Pb_neu(i) = Pb_neu(i-1) + 1000*(Output(1)-Output(2)+Output(3)-Output(4)+Output(5)-Output(6)+Output(7)-Output(8));%Usado 40 150
        if Pb_neu(i)>11000 %4250 %4000 dia 26 antes 5000
            Pb_neu(i)=11000;
        end
        if Pb_neu(i)<2000 %0
            Pb_neu(i)=2000;
        end
        
        %Bat HF
        %Pb_neu(i) = Pb_neu(i-1) + 110*(( Output(1) - Output(2) )^3);
        %Pb_neu(i) = Pb_neu(i-1) + 1000*((Output(1)^3) - (Output(2)^3) + (Output(3)^2) - (Output(4)^2) + (Output(5)^1) - (Output(6)^1));%Usado 60
        
        %Pb_neu(i) = Pb_neu(i-1) + 500*((Output(1)^3) - (Output(2)^3) + (Output(3)^2) - (Output(4)^2) + (Output(5)^1) - (Output(6)^1));%Usado 60
        %if Pb_neu(i)>6000
        %    Pb_neu(i)=6000;
        %end
        %if Pb_neu(i)<0
        %    Pb_neu(i)=0;
        %end
        
        %Pb_neu(i) = 3000*(Output(1)^1) - 2500*(Output(2)^1);
        
        %Acc(end) = Acc(end-1) + 250*(( Output(1) - Output(2) )^3);
        
        %Pb_neu(i) = 6000*Output(1);
        %Pb_neu(i) = 5600*(Output(1)^0.4);
        %Pb_neu(i) = 5600*(2*Output(1)-1)^3;
        
        %v1
        %Acc(end) = Acc(end-1) + 250*( ( 2*Output(1) - 1 )^3 );
        %if(Acc(end)>5600)
        %  Acc(end)=5600;
        %end
        %if(Acc(end)<0)
        %  Acc(end)=0;
        %end
        %Pb_neu(i) = mean(Acc);
        
        
        
        %Error calculation
        Index2 = i;
        SumOutputBat = SumOutputBat + Pb_neu(i);
        SumOutputCap = SumOutputCap + Pc_neu(i);
        
        Pb_OtmNorm = Pb_neuOtm(i)/11000;
        
        Denominator = Pb_neuOtm(i);
        if Denominator==0
           Denominator=1;
        end
        
        ErrorSqrt = ErrorSqrt + ( (Pb_neu(i) - Pb_neuOtm(i))/Denominator )^2;
        ErrorSqrtBat = ErrorSqrtBat +  (Pb_neu(i) - Pb_neuOtm(i))^2;
        %ErrorSqrtBat = ErrorSqrtBat + ( Output(1) - Pb_OtmNorm)^2;
        
        ErrorAreaBat = ErrorAreaBat + abs(Pb_neu(i) - Pb_neuOtm(i));
        RefAreaBat = RefAreaBat + abs( Pb_neuOtm(i) );
        
        Pc_OtmNorm = 0.5 + (Pc_neuOtm(i)/16000)/2;
        
        Denominator = Pc_neuOtm(i);
        if Denominator==0
           Denominator=1;
        end
        
        %ErrorSqrtCap = ErrorSqrtCap + ( (Pc_neu(i) - Pc_neuOtm(i))/Denominator )^2;
        ErrorSqrtCap = ErrorSqrtCap + ( Pc_neu(i) - Pc_neuOtm(i) )^2;
                
    end
    %ErrorSqrt =  ErrorSqrtCap + ErrorSqrtBat;
    %ErrorSqrt = ErrorAreaBat/RefAreaBat;
    
    %R2 calculation
    RSSbat = sum( (Pb_neuOtm - Pb_neu).^2 );
    TSSbat = sum( ( Pb_neu - mean(Pb_neu) ).^2 );
        
    RSScap = sum( (Pc_neuOtm - Pc_neu).^2 );
    TSScap = sum( ( Pc_neu - mean(Pc_neu) ).^2 );
    
    R2bat  = 1-(RSSbat/TSSbat);
    R2cap  = 1-(RSScap/TSScap);
    
    if(R2bat<0)||(R2cap<0)
        R2comb = min(R2bat,R2cap);
    else
        R2comb = 2/((1/R2bat)+(1/R2cap));
    end
    
    %Effective R2
    R2BatVector = 1 - (RSSBatVector(1:end-1)./TSSBatVector(1:end-1));
    if(min(R2BatVector)>0)
        R2BatEffective  = length(R2BatVector)/sum(1./R2BatVector);
    else
        R2BatEffective = min(R2BatVector);
    end
    
    R2CapVector = 1 - (RSSCapVector(1:end-1)./TSSCapVector(1:end-1));
    if(min(R2CapVector)>0)
        R2CapEffective  = length(R2CapVector)/sum(1./R2CapVector);
    else
        R2CapEffective = min(R2CapVector);
    end
    asd=0;
end

