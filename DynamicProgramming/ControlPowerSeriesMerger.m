% %Load inf0


%Composition
Initial=false;
Initial=true;
if(Initial)
    ComposedTime     = 0;
    ComposedVel      = 0;
    ComposedTheta    = 0;
    ComposedPload    = 0;
    ComposedSoCb     = 0;
    ComposedSoCc     = 0;
    ComposedVdcError = 0;
    ComposedPb_neu   = 0;
    ComposedPc_neu   = 0;
    ComposedResetFlag= 0;
end

Compose=false;
Compose=true;
if(Compose)
    for i=1:1:18
        TreatStrg = num2str(i);
        TreatStrg = append('0',TreatStrg);
        TreatStrg = TreatStrg(end-1:end);
        
        LoadStrg  = append('TrainingTreatment', TreatStrg, '_DT0p5s.mat');
        
        Load  = load(LoadStrg);

        t     = Load.t;
        Vel   = Load.Vel;
        Theta = Load.Theta;
        Pload = Load.Pload;
        SoCb  = Load.SoCb;
        SoCc  = Load.SoCc;
        Vdc_error  = Load.Vdc_error;
        Pb_neu     = Load.Pb_neu;
        Pc_neu     = Load.Pc_neu;
        ResetFlag  = Load.ResetFlag;


        ComposedTime     = [ ComposedTime ( t+ComposedTime(end) ) ];
        ComposedVel      = [ ComposedVel  Vel];
        ComposedTheta    = [ ComposedTheta  Theta];
        ComposedPload    = [ ComposedPload  Pload];
        ComposedSoCb     = [ ComposedSoCb  SoCb];
        ComposedSoCc     = [ ComposedSoCc  SoCc];
        ComposedVdcError = [ ComposedVdcError  Vdc_error];
        ComposedPb_neu   = [ ComposedPb_neu  Pb_neu];
        ComposedPc_neu   = [ ComposedPc_neu  Pc_neu];
        ComposedResetFlag = [ ComposedResetFlag ResetFlag ];
    end
end

% ChangeComposition Vectors names
Change = false;
Change = true;
if(Change)
    
    t          = ComposedTime;             % time [s]
    Vel        = ComposedVel;              % Velocity [m/s]
    Theta      = ComposedTheta;            % Track angle [rad]
    Pload      = ComposedPload;            % Load Power [W]
    SoCb       = ComposedSoCb;             % State of charge [%]
    SoCc       = ComposedSoCc;             % State of charge [%]
    Vdc_error  = ComposedVdcError;         % Voltage [V]
    Pb_neu     = ComposedPb_neu;           % Battery power neural component [W]
    Pc_neu     = ComposedPc_neu;           % Capacitor power neural component [W]
    ResetFlag  = ComposedResetFlag;        % Reset flag []

end


% Save Composition

Save=false;
Save=true;
if (Save)
    save("TrainingSetComposed_DT0p5s.mat","t","Vel","Theta","Pload","SoCb","SoCc" ,"Vdc_error","Pb_neu","Pc_neu","ResetFlag")
end


%Composition Graph

Graph = false;
Graph = true;
if (Graph)
%     Dados = load('TrainingSetComposed_DT0p5s.mat');
%     
%     ComposedTime      = Dados.ComposedTime;
%     ComposedVel       = Dados.ComposedVel;
%     ComposedTheta     = Dados.ComposedTheta;
%     ComposedPload     = Dados.ComposedPload;
%     ComposedSoCb      = Dados.ComposedSoCb;
%     ComposedSoCc      = Dados.ComposedSoCc;
%     ComposedVdcError  = Dados.ComposedVdcError;
%     ComposedPb_neu    = Dados.ComposedPb_neu;
%     ComposedPc_neu    = Dados.ComposedPc_neu;
%     ComposedResetFlag = Dados.ComposedResetFlag;


    figure(1)
    plot(ComposedTime,(ComposedVel/max(ComposedVel)))
    hold on
    plot(ComposedTime,-1+(ComposedTheta/max(abs(ComposedTheta))))%ComposedTheta max(abs())
    hold on
    plot(ComposedTime,-2+ComposedPload/max(abs(ComposedPload)))
    hold on
    plot(ComposedTime,-3+ComposedSoCb/max(abs(ComposedSoCb)))
    hold on
    plot(ComposedTime,-4+ComposedSoCc/max(abs(ComposedSoCc)))
    hold on
    plot(ComposedTime,-5+ComposedVdcError/max(abs(ComposedVdcError)))
    hold on
    plot(ComposedTime,-6+ComposedPb_neu/max(abs(ComposedPb_neu)))
    hold on
    plot(ComposedTime,-7+ComposedPc_neu/max(abs(ComposedPc_neu)))
    hold on
    plot(ComposedTime,-8+ComposedResetFlag)
    xlim([0 ComposedTime(end) ])
    
    
    figure(2)
    plot(ComposedTime,ComposedPb_neu)
    
    figure(3)
    plot(ComposedTime,ComposedPc_neu)
    
end









