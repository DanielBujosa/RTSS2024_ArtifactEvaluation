function [] = Graph_results(max_utilization, num_experiments)

num_utilizations = max_utilization/5;

numExp = zeros(1,num_utilizations);
NumOldk = zeros(1,num_utilizations);
NumOldV2k = zeros(1,num_utilizations);
NumNewk = zeros(1,num_utilizations);
NumCalk = zeros(1,num_utilizations);

DifOldA{num_utilizations} = [];
DifOldB{num_utilizations} = [];
DifOldV2A{num_utilizations} = [];
DifOldV2B{num_utilizations} = [];
DifCalA{num_utilizations} = [];
DifCalB{num_utilizations} = [];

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
xlabel('Utilization [%]')

figure(4)
grid on
set(gca, 'YScale', 'log')
yline(1,'k-')
ylabel('Pessimism Ratio [%]')
xlabel('Utilization')

for i = 5:5:max_utilization
    
    file = '';
    
    for j = 1:1:num_experiments
        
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

for i = 1:1:num_utilizations
    x = [x ; DifCalA{i}];
    g = [g ; repmat(i*5,length(DifCalA{i}),1)];
end
figure(1)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalA1

x = [];
g = [];

for i = 1:1:num_utilizations
    x = [x ; DifCalB{i}];
    g = [g ; repmat(i*5,length(DifCalB{i}),1)];
end
figure(2)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APCalB1

x = [];
g = [];

for i = 1:1:num_utilizations
    x = [x ; DifOldA{i}];
    g = [g ; repmat(i*5,length(DifOldA{i}),1)];
end

%x = [DifOldA{1} ; DifOldV2A{1} ; DifOldA{2} ; DifOldV2A{2}];
%g = [repmat(' 5% WCRTA 1 ',length(DifOldA{1}),1) ; repmat(" 5% WCRTA 1'",length(DifOldV2A{1}),1) ; repmat(' 10% WCRTA 1',length(DifOldA{2}),1) ; repmat("10% WCRTA 1'",length(DifOldV2A{2}),1)];

figure(3)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APOldA1

x = [];
g = [];

for i = 1:1:num_utilizations
    x = [x ; DifOldB{i}];
    g = [g ; repmat(i*5,length(DifOldB{i}),1)];
end

%DifOldB{1} = nonzeros(DifOldB{1});

%x = [DifOldB{1} ; DifOldV2B{1} ; DifOldB{2} ; DifOldV2B{2}];
%g = [repmat(' 5% WCRTA 1 ',length(DifOldB{1}),1) ; repmat(" 5% WCRTA 1'",length(DifOldV2B{1}),1) ; repmat(' 10% WCRTA 1',length(DifOldB{2}),1) ; repmat("10% WCRTA 1'",length(DifOldV2B{2}),1)];

figure(4)
hold on
boxplot(x,g)

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters APOldB1

figure(5)
plot(5:5:max_utilization,(NumOldk(1:num_utilizations)./numExp(1:num_utilizations)).*100,'--rs')
hold on
plot(5:5:max_utilization,(NumOldV2k(1:num_utilizations)./numExp(1:num_utilizations)).*100,'--gs')
hold on
plot(5:5:max_utilization,(NumCalk(1:num_utilizations)./numExp(1:num_utilizations)).*100,'--bs')
hold on
plot(5:5:max_utilization,(NumNewk(1:num_utilizations)./numExp(1:num_utilizations)).*100,'--ks')
ylabel('Schedulability [%]')
xlabel('Utilization [%]')
grid on

legend('WCRTA 1',"WCRTA 1'",'WCRTA 2','WCRTA 3')

set(gcf,'Units','inches');
screenposition = get(gcf,'Position');
set(gcf,...
    'PaperPosition',[0 0 screenposition(3:4)],...
    'PaperSize',[screenposition(3:4)]);
print -dpdf -painters Schedulability1

end