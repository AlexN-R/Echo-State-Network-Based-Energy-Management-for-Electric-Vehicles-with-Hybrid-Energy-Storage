close all
clear all

%Maps loading
RoadMap  = imread("BrasiliaRoadMap.png");   %scale 11px per 500m, Black color  threshold value = 50
SlopeMap = imread("BrasiliaSlopeMap.png");  %

figure(1)
image(RoadMap);

figure(2)
image(SlopeMap);

%Color and slope matrices  
%SlopeColorVector = [230 169.5 175]; %[230 169.5 134];
%SlopeValueVector = [0    8     11]; %[0    8     20];
SlopeColorVector = [230 169.5 134]; %[230 169.5 134];
SlopeValueVector = [0    8     20]; %[0    8     20];

%Probability matrix
Ns = SlopeValueVector(end)+1;  % Number of slope values
DeltaSlope = 1;                % Slope step size

Freq  = zeros(Ns);             % Matrix of number of observed neighbor slopes given the actual slope   
FreqDoubleTail = zeros(Ns);    % Freq matrix with negative slopes frequency                

%Prob  = 0*FreqDoubleTail;      % Matrix of probability of neighbor slopes given the actual slope


%Map reading constants
ImgHeight = height(SlopeMap);
ImgWidth  =  width(SlopeMap);

DeltaX = 11;                                            % Reading displacement 

PaddingHor = ones(DeltaX-1,ImgWidth,3);                % Upper and down padding matrix
PaddingVer = ones(ImgHeight+2*(DeltaX-1),DeltaX-1,3);  % Left and right padding matrix


%Padding addition
RoadMap = cat(1,PaddingHor, RoadMap, PaddingHor);
RoadMap = cat(2,PaddingVer, RoadMap, PaddingVer);

SlopeMap = cat(1,PaddingHor, SlopeMap, PaddingHor);
SlopeMap = cat(2,PaddingVer, SlopeMap, PaddingVer);


%Map reading
for i = 1:1:floor(ImgHeight/DeltaX)                % Vertical   (row)
    for j = 1:1:floor(ImgWidth/DeltaX)             % Horizontal (columns)
        
        CenterPointColor = mean( RoadMap(i*DeltaX,j*DeltaX,:) );
        
        if CenterPointColor < 50                                   % Is the center point in a road? (Black color in the map)
            CenterPointSlopeColor = mean(SlopeMap(i*DeltaX,j*DeltaX,:));
            [CenterPointSlope,CenterPointSlopeRounded] = ColorToSlope(SlopeColorVector,SlopeValueVector,CenterPointSlopeColor);
            
            CenterPointSlopeIndex = CenterPointSlopeRounded + 1 ;
            
            if (CenterPointSlopeIndex>=1)
                for k=1:1:6
                    NextPointX = j*DeltaX + (DeltaX-1)*sin(k*pi/4);
                    NextPointY = i*DeltaX + (DeltaX-1)*cos(k*pi/4);
                    
                    NextPointX = round(NextPointX);
                    NextPointY = round(NextPointY);
                    
                    NextPointSlopeColor = mean( SlopeMap(NextPointY,NextPointX,:) );
                    [NextPointSlope,NextPointSlopeRounded] = ColorToSlope(SlopeColorVector,SlopeValueVector,NextPointSlopeColor);
                    
                    NextPointSlopeIndex = NextPointSlopeRounded + 1 ;
                    
                    if (NextPointSlopeIndex>=1)
                        Freq(NextPointSlopeIndex,CenterPointSlopeIndex) = Freq(NextPointSlopeIndex,CenterPointSlopeIndex) + 1;
                    end
                    
                end
            end
            
        end
        
    end
end
%point = A(728,566,:);


figure(3)
contourf([0:Ns-1],[0:Ns-1],Freq,50, 'LineStyle','none')
%imagesc([0:20],[0:20],Freq,20)

Freq(1:5,1:5) = max(max(Freq));

FreqDoubleTail = [flip(Freq(2:end,1:end));Freq];
FreqDoubleTail(1:Ns-1,2:end) = 0;

FreqDoubleTail = [flip(flip(FreqDoubleTail(1:end,2:end),2)) FreqDoubleTail];

figure(4)
contourf([0:2*(Ns-1)],[0:2*(Ns-1)],FreqDoubleTail,50, 'LineStyle','none')


%Frequence filtering
Nk=3;                                           % Half kernel size;
Kernel = ones(2*Nk+1,2*Nk+1)/((2*Nk+1)^2);               % Filtering kernel


FreqFiltered = 0*FreqDoubleTail;

FreqDoubleTail(Ns-1:Ns+1,Ns-1:Ns+1) = max(max(FreqDoubleTail));

FreqDoubleTail=[zeros(Nk,2*Ns-1);FreqDoubleTail;zeros(Nk,2*Ns-1)];              %Vertical
FreqDoubleTail=[zeros(2*Ns-1+2*Nk,Nk) FreqDoubleTail zeros(2*Ns-1+2*Nk,Nk)];   %Horizontal


for i=1:1:2*Ns-1
    for j=1:1:2*Ns-1
        FreqFiltered(i,j) = sum( sum(Kernel.*FreqDoubleTail(i:i+2*Nk,j:j+2*Nk)) );
    end
end

figure(5)
contourf([1:2*Ns-1],[1:2*Ns-1],FreqFiltered,50, 'LineStyle','none')


%Probability
Prob = FreqFiltered./sum(FreqFiltered);

figure(6)
contourf([1:2*Ns-1],[1:2*Ns-1],Prob,50, 'LineStyle','none')

ProbAccumulated = 0*Prob;

ProbAccumulated(1,:) = Prob(1,:) ;

for i=2:1:2*Ns-1
    ProbAccumulated(i,:) = sum( Prob(1:i,:) );
end

figure(7)
contourf([1:2*Ns-1],[1:2*Ns-1],ProbAccumulated,50, 'LineStyle','none')

TrackSlopeProbAccumulated = ProbAccumulated;

save("TrackSlopeProbAccumulated.mat","TrackSlopeProbAccumulated");

%
RoadMap2 = mean(RoadMap,3);
SlopeMap2= mean(SlopeMap,3);

SlopeTrack = SlopeMap2(RoadMap2<50);


figure(8)
histogram(SlopeTrack,256)