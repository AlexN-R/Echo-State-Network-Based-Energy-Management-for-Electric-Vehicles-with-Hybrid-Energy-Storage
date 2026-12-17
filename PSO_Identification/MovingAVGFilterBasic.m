function [OutputFilt] = MovingAVGFilterBasic(Input,Nf,ResetFlag)

     %%%% Filtered time series
    Nt=length(Input);

    Samples = Input(1)*ones(1,Nf);
    
    OutputFilt = 0*Input;
    
    %%%% Filtering

    for i=1:1:Nt
        
        if (ResetFlag(i)>0)
            Samples = 0*Samples;
        end
        
        Samples(1:end-1) = Samples(2:end);
        
        Samples(end)=Input(i);
        
        OutputFilt(i) = sum(Samples)/Nf;
    end
    
end

