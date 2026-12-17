function [Pbat,Pcap,V02] = FilterControllerEMS(Tau,dt,V0,Vi)
    %Constants
    Kb = 10000;
    Kc = 10000;
    
    
    %Filtering
    dV0 = (Vi-V0)/Tau;
    V02 = V0 + dt*dV0;

    
    %Components
    Vc = Vi - V0;
    
    
    %Multiplication
    Pbat = Kb*V02;
    Pcap = Kc*Vc; 
    
end

