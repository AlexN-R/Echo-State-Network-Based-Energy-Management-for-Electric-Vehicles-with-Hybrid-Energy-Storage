function [Y,X2] = FuncElecSimSimpV3(X1,Pb_ext,Pload,dt,Xmin,DeltaX)
                 %FuncElecSimSimpV3(X1,U     ,PlDis,dt,Xmin,DeltaX);
    %Constants
         Kp = 4;
        %Cdc = 0.005;
        
         Cc = 5;
         
         Rb = 0.3;
         Rc = 0.1;
         
         Qb_max = 2.1*60*60*100;
         Qc_max = Cc*486;
         
         Pb_max=(257^2)/(4*Rb);
         Pc_max=(170^2)/(4*Rc);
         
         ErrorFlag=0;
    %State decoding
        SoCb1 = X1(1);
        SoCc1 = X1(2);
        
    %Power calculation
        Pb = Pb_ext;
        Pc = Pload - Pb;           % Capacitor power
        
        if Pb > Pb_max
            ErrorFlag = 1;
        end
        
        if Pc > Pc_max
            ErrorFlag = 2;
        end
        
        if (SoCc1 < 0.37)&&(Pc>0)   %0.35
            ErrorFlag = 3;
            Pb = Pload;
            Pc = 0;
        end
        if (SoCc1 > 0.97)&&(Pc<0)  %0.999
            ErrorFlag = 3;
            Pb = 0;
            Pc = Pload;
        end
        
        if (SoCb1 < 0.1)&&(Pb>0)
            ErrorFlag = 4;
        end
        if (SoCb1 > 0.999)&&(Pb<0)
            ErrorFlag = 4;
        end
        %Power limitation
        
    %DC link current and voltage calculation
    
    % Storage state actualization
        Vb_int = 72*( ( 3.8/(1+exp(-10.6*(SoCb1+0.16))) ) + ((-0.4+0.8*SoCb1)/(1+exp(-10.6*(SoCb1-0.5)))) ) ; %Battery internal voltage
        Ib =  (Vb_int - ( (Vb_int^2) - 4*Rb*Pb )^(1/2))/(2*Rb);
        Qb = Qb_max*SoCb1 - Ib*dt;
        SoCb2 = Qb/Qb_max;
        
        Vc_int = Qc_max*SoCc1/Cc;
        Ic =  (Vc_int - ( (Vc_int^2) - 4*Rc*Pc )^(1/2))/(2*Rc);
        Qc = Qc_max*SoCc1 - Ic*dt;
        SoCc2 = Qc/Qc_max;
        %Vc_int2 = Vc_int - (dt/Cc)*Ic;
        
    %Output
        X2 = [SoCb2;SoCc2];
        
        X2 = round((X2-Xmin)./DeltaX).*DeltaX + Xmin;
    
        %if (ErrorFlag~=0)
        %    Ib=10^99;
        %end
        
        Y = [ Vb_int; Vc_int; Ib; Ic; Pb; Pc; ErrorFlag];
        
        
end

