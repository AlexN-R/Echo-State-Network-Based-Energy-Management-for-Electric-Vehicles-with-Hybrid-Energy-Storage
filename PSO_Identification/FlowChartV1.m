function [Pbat_Ext,Pcap_Ext] = FlowChartV1(Pload,SOCc)
    %Based on: Adaptive energy management of a battery-supercapacitor energy storage
    %system for electric vehicles based on flexible perception and neural
    %network fitting
    
    PloadThres = 6782;             %26930;
    SOCc_Min = 0.35;
    SOCc_Max = 1;
    
    if (Pload >= 0)
        
        Pbat_Ext = Pload;
        Pcap_Ext = 0;

        if ( Pload >= PloadThres )&&( SOCc > SOCc_Min )
            Pbat_Ext = PloadThres;
            Pcap_Ext = Pload - PloadThres;
        end        
        
    else
        
        Pbat_Ext = Pload;
        Pcap_Ext = 0;
        
        if ( SOCc < SOCc_Max )
            Pbat_Ext = 0;
            Pcap_Ext = Pload;
        end
        
    end
    
end

