function [OutputFilt,OutputFiltHF,OutputFiltLF] = MovingAVGFilterSeparator(Input,Nf1,Nf2,t,ResetFlag)

    OutputFilt = [];
    OutputFiltDecomp = [];
    
    IndexVector = 1:1:length(Input);
    
    CutPoints=IndexVector(ResetFlag>0);    
    
    CutPoints=[(CutPoints) (length(Input)+1)];
    
    Ncuts=length(CutPoints);
    
    %%%% Filtered time series
    %Nf=50;
    asd=0;
    for j=1:1:Ncuts-1
        %Input extension
        InputExtd = [Input(CutPoints(j))*ones(1,Nf1) Input(CutPoints(j):CutPoints(j+1)-1) Input(CutPoints(j+1)-1)*ones(1,Nf1)];
        
        InputExtdDecomp = [Input(CutPoints(j))*ones(1,Nf2) Input(CutPoints(j):CutPoints(j+1)-1) Input(CutPoints(j+1)-1)*ones(1,Nf2)];;
        
        %OutputVector
        OutputFiltPartial = 0*Input(CutPoints(j):CutPoints(j+1)-1);
        OutputFiltPartialDecomp = 0*Input(CutPoints(j):CutPoints(j+1)-1);
        
        %Kernels
        Kernel = ones(1,2*Nf1+1)/(2*Nf1+1);
        KernelDecomp = ones(1,2*Nf2+1)/(2*Nf2+1);

        %%%% Filtering

        for i=1:1:(CutPoints(j+1)-CutPoints(j)-1)
            
            OutputFiltPartial(i) = sum(Kernel.*InputExtd(i:i+2*Nf1));
            OutputFiltPartialDecomp(i) = sum(KernelDecomp.*InputExtdDecomp(i:i+2*Nf2));
        end
        OutputFilt = [ OutputFilt OutputFiltPartial ];
        OutputFiltDecomp = [ OutputFiltDecomp OutputFiltPartialDecomp ];
    end
    
    if (Ncuts>2)
        OutputFilt = [ 0 OutputFilt ];
        OutputFiltDecomp = [ 0 OutputFiltDecomp ];
    end
    
    %figure(78)
    %plot(t,OutputFilt,'ro-',t,Input,'b')
    
    %figure(79)
    %plot(t,OutputFilt,'ro',t,OutputFiltDecomp,'b')
    
    OutputFiltHF=OutputFilt-OutputFiltDecomp;
    OutputFiltLF=OutputFiltDecomp;
    
    %figure(80)
    %plot(t,OutputFiltHF,'r',t,OutputFiltLF,'b')
    asd=0;
end

