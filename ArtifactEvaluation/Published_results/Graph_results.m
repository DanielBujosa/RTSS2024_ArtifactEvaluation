function [] = Graph_results()

numExpN2 = zeros(1,12);
NumOldkN2 = zeros(1,12);
NumOldV2kN2 = zeros(1,12);
NumNewkN2 = zeros(1,12);
NumCalkN2 = zeros(1,12);

DifOldAN2{12} = [];
DifOldBN2{12} = [];
DifOldV2AN2{12} = [];
DifOldV2BN2{12} = [];
DifCalAN2{12} = [];
DifCalBN2{12} = [];

figure(1)
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization [%]')
grid on
set(gca, 'YScale', 'log')

figure(2)
grid on
set(gca, 'YScale', 'log')
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization [%]')


figure(3)
grid on
set(gca, 'YScale', 'log')
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization')
xtickangle(45)

figure(4)
grid on
set(gca, 'YScale', 'log')
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization')
xtickangle(45)

for i = 5:5:60
    
    if i == 5
        file = 'TestN1/5/';
    else
        file = 'TestN1/';
    end
    
    for j = 1:1:100
        
        OldkN2 = 1;
        OldV2kN2 = 1;
        NewkN2 = 1;
        CalkN2 = 1;
        
        textN2 = fileread(strcat(file , sprintf('Experiment%i%i/out.txt',i,j)));
        if textN2(1:4) == "OK!!"
            
            numExpN2((i)/5) = numExpN2((i)/5) + 1;
            
            NewRTN2 = readmatrix(strcat(file , sprintf('Experiment%i%i/final_new_results.txt',i,j)));
            for k = 1:1:length(NewRTN2)
                if NewRTN2(k,4) > NewRTN2(k,3)
                    NewkN2 = 0;
                end
            end
            NumNewkN2((i)/5) = NumNewkN2((i)/5) + NewkN2;
            
            OldRTN2 = readmatrix(strcat(file , sprintf('Experiment%i%i/final_results.txt',i,j)));
            for k = 1:1:length(OldRTN2)
                if OldRTN2(k,4) > OldRTN2(k,3)
                    OldkN2 = 0;
                end
            end
            NumOldkN2((i)/5) = NumOldkN2((i)/5) + OldkN2;
            
            if NewkN2 == 1 && OldkN2 == 1
                
                DifOldN2 = (OldRTN2(:,4))./NewRTN2(:,4);
                DifOldAN2{i/5} = [DifOldAN2{i/5} ; DifOldN2(1:2:end)];
                DifOldBN2{i/5} = [DifOldBN2{i/5} ; DifOldN2(2:2:end)];
                
            end
            
            OldV2RTN2 = readmatrix(strcat(file , sprintf('Experiment%i%i/final_results_V2.txt',i,j)));
            for k = 1:1:length(OldV2RTN2)
                if OldV2RTN2(k,4) > OldV2RTN2(k,3)
                    OldV2kN2 = 0;
                end
            end
            NumOldV2kN2((i)/5) = NumOldV2kN2((i)/5) + OldV2kN2;
            
            if NewkN2 == 1 && OldV2kN2 == 1
                
                DifOldV2N2 = (OldV2RTN2(:,4))./NewRTN2(:,4);
                DifOldV2AN2{i/5} = [DifOldV2AN2{i/5} ; DifOldV2N2(1:2:end)];
                DifOldV2BN2{i/5} = [DifOldV2BN2{i/5} ; DifOldV2N2(2:2:end)];
                
            end
            
            CalRTN2 = readmatrix(strcat(file , sprintf('Experiment%i%i/out/WCEndtoEndDelay.txt',i,j)),"Delimiter",":");
            if length(NewRTN2) == length(CalRTN2)
                for k = 1:1:length(CalRTN2)
                    if CalRTN2(k,2) > NewRTN2(k,3)/1000000
                        CalkN2 = 0;
                    end
                end
            else
                CalkN2 = 0;
            end
            NumCalkN2((i)/5) = NumCalkN2((i)/5) + CalkN2;
            
            if NewkN2 == 1 && CalkN2 == 1 && length(NewRTN2) == length(CalRTN2)
                
                DifCalN2 = (CalRTN2(:,2))./(NewRTN2(:,4)/1000000);
                DifCalA_N2 = DifCalN2(1:2:end);
                DifCalAN2{i/5} = [DifCalAN2{i/5} ; DifCalA_N2(~isnan(DifCalA_N2))];
                DifCalB_N2 = DifCalN2(2:2:end);
                DifCalBN2{i/5} = [DifCalBN2{i/5} ; DifCalB_N2(~isnan(DifCalB_N2))];
                
            end
            
        end
        
    end
    
end

xN2 = [];
gN2 = [];

for i = 1:1:4
    xN2 = [xN2 ; DifCalAN2{i}];
    gN2 = [gN2 ; repmat(i*5,length(DifCalAN2{i}),1)];
end
figure(1)
hold on
boxplot(xN2,gN2)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalA2

xN2 = [];
gN2 = [];

for i = 1:1:4
    xN2 = [xN2 ; DifCalBN2{i}];
    gN2 = [gN2 ; repmat(i*5,length(DifCalBN2{i}),1)];
end
figure(2)
hold on
boxplot(xN2,gN2)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalB2

x1 = [];
g1 = [];

x1 = [DifOldAN2{1} ; DifOldV2AN2{1} ; DifOldAN2{2} ; DifOldV2AN2{2}];
g1 = [repmat(' 5% WCRTA BP (N1)',length(DifOldAN2{1}),1) ; repmat(" 5% WCRTA IBP (N1)",length(DifOldV2AN2{1}),1) ; repmat(' 10% WCRTA BP (N1)',length(DifOldAN2{2}),1) ; repmat("10% WCRTA IBP (N1)",length(DifOldV2AN2{2}),1)];

%figure(3)
%hold on
%boxplot(x,g)

%set(gcf,'Units','inches');
%screenposition = get(gcf,'Position');
%set(gcf,...
%    'PaperPosition',[0 0 screenposition(3:4)],...
%    'PaperSize',[screenposition(3:4)]);
%print -dpdf -painters APOldA2

DifOldBN2{1} = nonzeros(DifOldBN2{1});

x2 = [DifOldBN2{1} ; DifOldV2BN2{1} ; DifOldBN2{2} ; DifOldV2BN2{2}];
g2 = [repmat(' 5% WCRTA BP (N1)',length(DifOldBN2{1}),1) ; repmat(" 5% WCRTA IBP (N1)",length(DifOldV2BN2{1}),1) ; repmat(' 10% WCRTA BP (N1)',length(DifOldBN2{2}),1) ; repmat("10% WCRTA IBP (N1)",length(DifOldV2BN2{2}),1)];

%figure(4)
%hold on
%boxplot(x,g)

%set(gcf,'Units','inches');
%screenposition = get(gcf,'Position');
%set(gcf,...
%    'PaperPosition',[0 0 screenposition(3:4)],...
%    'PaperSize',[screenposition(3:4)]);
%print -dpdf -painters APOldB2

figure(5)
plot(5:5:25,(NumOldkN2(1:5)./numExpN2(1:5)).*100,'--rs')
hold on
plot(5:5:25,(NumOldV2kN2(1:5)./numExpN2(1:5)).*100,'--gs')
hold on
plot(5:5:25,(NumCalkN2(1:5)./numExpN2(1:5)).*100,'--bs')
hold on
plot(5:5:25,(NumNewkN2(1:5)./numExpN2(1:5)).*100,'--ks')
ylabel('Schedulability [%]')
xlabel('Utilization [%]')
grid on

legend('WCRTA BP',"WCRTA IBP",'WCRTA NC','WCRTA EI')

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters Schedulability2

numExp = zeros(1,18);
NumOldk = zeros(1,18);
NumOldV2k = zeros(1,18);
NumNewk = zeros(1,18);
NumCalk = zeros(1,18);

DifOldA{18} = [];
DifOldB{18} = [];
DifOldV2A{18} = [];
DifOldV2B{18} = [];
DifCalA{18} = [];
DifCalB{18} = [];

figure(6)
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization [%]')
grid on
set(gca, 'YScale', 'log')

figure(7)
grid on
set(gca, 'YScale', 'log')
yline(1,'k-')
ylabel('Pessimism Ratio')
xlabel('Utilization [%]')


%figure(3)
%grid on
%set(gca, 'YScale', 'log')
%yline(1,'k-')
%ylabel('Pessimism Ratio')
%xlabel('Utilization')

%figure(4)
%grid on
%set(gca, 'YScale', 'log')
%yline(1,'k-')
%ylabel('Pessimism Ratio')
%xlabel('Utilization')

for i = 5:5:45
    
    %if i == 5
    %    file = '5/';
    %else
        file = 'TestN2/';
    %end
    
    for j = 1:1:100
        
        Oldk = 1;
        OldV2k = 1;
        Newk = 1;
        Calk = 1;
        
        text = fileread(strcat(file , sprintf('Experiment%i%i/out.txt',i,j)));
        if text(1:4) == "OK!!"
            
            numExp((i)/5) = numExp((i)/5) + 1;
            
            NewRT = readmatrix(strcat(file , sprintf('Experiment%i%i/final_new_results.txt',i,j)));
            for k = 1:1:length(NewRT)
                if NewRT(k,4) > NewRT(k,3)
                    Newk = 0;
                end
            end
            NumNewk((i)/5) = NumNewk((i)/5) + Newk;
            
            OldRT = readmatrix(strcat(file , sprintf('Experiment%i%i/final_results.txt',i,j)));
            for k = 1:1:length(OldRT)
                if OldRT(k,4) > OldRT(k,3)
                    Oldk = 0;
                end
            end
            NumOldk((i)/5) = NumOldk((i)/5) + Oldk;
            
            if Newk == 1 && Oldk == 1
                
                DifOld = (OldRT(:,4))./NewRT(:,4);
                DifOldA{i/5} = [DifOldA{i/5} ; DifOld(1:2:end)];
                DifOldB{i/5} = [DifOldB{i/5} ; DifOld(2:2:end)];
                
            end
            
            OldV2RT = readmatrix(strcat(file , sprintf('Experiment%i%i/final_results_V2.txt',i,j)));
            for k = 1:1:length(OldV2RT)
                if OldV2RT(k,4) > OldV2RT(k,3)
                    OldV2k = 0;
                end
            end
            NumOldV2k((i)/5) = NumOldV2k((i)/5) + OldV2k;
            
            if Newk == 1 && OldV2k == 1
                
                DifOldV2 = (OldV2RT(:,4))./NewRT(:,4);
                DifOldV2A{i/5} = [DifOldV2A{i/5} ; DifOldV2(1:2:end)];
                DifOldV2B{i/5} = [DifOldV2B{i/5} ; DifOldV2(2:2:end)];
                
            end
            
            CalRT = readmatrix(strcat(file , sprintf('Experiment%i%i/out/WCEndtoEndDelay.txt',i,j)),"Delimiter",":");
            if length(NewRT) == length(CalRT)
                for k = 1:1:length(CalRT)
                    if CalRT(k,2) > NewRT(k,3)/1000000
                        Calk = 0;
                    end
                end
            else
                Calk = 0;
            end
            NumCalk((i)/5) = NumCalk((i)/5) + Calk;
            
            if Newk == 1 && Calk == 1 && length(NewRT) == length(CalRT)
                
                DifCal = (CalRT(:,2))./(NewRT(:,4)/1000000);
                DifCalA_ = DifCal(1:2:end);
                DifCalA{i/5} = [DifCalA{i/5} ; DifCalA_(~isnan(DifCalA_))];
                DifCalB_ = DifCal(2:2:end);
                DifCalB{i/5} = [DifCalB{i/5} ; DifCalB_(~isnan(DifCalB_))];
                
            end
            
        end
        
    end
    
end

x = [];
g = [];

for i = 1:1:4
    x = [x ; DifCalA{i}];
    g = [g ; repmat(i*5,length(DifCalA{i}),1)];
end
figure(6)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalA5

x = [];
g = [];

for i = 1:1:4
    x = [x ; DifCalB{i}];
    g = [g ; repmat(i*5,length(DifCalB{i}),1)];
end
figure(7)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalB5

x = [DifOldA{1} ; DifOldV2A{1} ; DifOldA{2} ; DifOldV2A{2}];
g = [repmat(' 5% WCRTA BP (N2)',length(DifOldA{1}),1) ; repmat(" 5% WCRTA IBP (N2)",length(DifOldV2A{1}),1) ; repmat(' 10% WCRTA BP (N2)',length(DifOldA{2}),1) ; repmat("10% WCRTA IBP (N2)",length(DifOldV2A{2}),1)];

figure(3)
hold on
boxplot([x1 ; x],[g1 ; g])

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APOldA5

DifOldB{1} = nonzeros(DifOldB{1});

x = [DifOldB{1} ; DifOldV2B{1} ; DifOldB{2} ; DifOldV2B{2}];
g = [repmat(' 5% WCRTA BP (N2)',length(DifOldB{1}),1) ; repmat(" 5% WCRTA IBP (N2)",length(DifOldV2B{1}),1) ; repmat(' 10% WCRTA BP (N2)',length(DifOldB{2}),1) ; repmat("10% WCRTA IBP (N2)",length(DifOldV2B{2}),1)];

figure(4)
hold on
boxplot([x2 ; x],[g2 ; g])

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APOldB5

figure(8)
plot(5:5:25,(NumOldk(1:5)./numExp(1:5)).*100,'--rs')
hold on
plot(5:5:25,(NumOldV2k(1:5)./numExp(1:5)).*100,'--gs')
hold on
plot(5:5:25,(NumCalk(1:5)./numExp(1:5)).*100,'--bs')
hold on
plot(5:5:25,(NumNewk(1:5)./numExp(1:5)).*100,'--ks')
ylabel('Schedulability[%]')
xlabel('Utilization [%]')
grid on

legend('WCRTA BP',"WCRTA IBP",'WCRTA NC','WCRTA EI')

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters Schedulability5

end