function [] = AVBNetCal_analysis_input_generator(exp_ID)

mkdir(sprintf('Experiment%i/in',exp_ID));
mkdir(sprintf('Experiment%i/out',exp_ID));

load(sprintf('Experiment%i/TT_Messages.mat',exp_ID),'message_TT');
load(sprintf('Experiment%i/AVB_Messages.mat',exp_ID),'message_AVB');
load(sprintf('Experiment%i/BE_Messages.mat',exp_ID),'message_BE');


load(sprintf('Experiment%i/Routes.mat',exp_ID),'route');
load(sprintf('Experiment%i/Architecture.mat',exp_ID),'architecture');

fid1 = fopen(sprintf('Experiment%i/in/vls.txt',exp_ID),'wt');
for i = 1:length(route)
    for j = 1:length(route)
        if i ~= j
            for k = 1:length(route{i,j})
                fprintf(fid1, sprintf('vl%i%i%i : ',i,j,k));
                for l = 1:(length(route{i,j}{k}))
                    if route{i,j}{k}(l) >= 0
                        node = sprintf('ES%i',abs(route{i,j}{k}(l)));
                    else
                        node = sprintf('SW%i',abs(route{i,j}{k}(l)));
                    end
                    if l > 1
                        fprintf(fid1, sprintf('%s,%s ; ',prev_node,node));
                    end
                    prev_node = node;
                end
                if i ~= length(route) || j ~= (length(route) - 1)
                    fprintf(fid1, '\n');
                end
            end
        end
    end
end
fclose(fid1);

fid2 = fopen(sprintf('Experiment%i/in/msg.txt',exp_ID),'wt');
if isstruct(message_TT) && isfile(sprintf('Experiment%i/Schedule.txt',exp_ID))
    [UTT,A,B] = struct_to_file(message_TT, route, architecture, 'TT', fid2);
end
if isstruct(message_AVB)
    [TT,UA,UB] = struct_to_file(message_AVB, route, architecture, 'ClassA', fid2);
end
fclose(fid2);

fid3 = fopen(sprintf('Experiment%i/in/rate.txt',exp_ID),'wt');
%if exist('UTT', 'var') == 0
%    UTT = 0;
%end
%BA = UA./(1-UTT);
%BB = UB./(1-UTT);
%fprintf(fid3, sprintf('100, PreemptionWithHOLDRELEASE, Frozen, %f, %f,',1.1*max(BA),1.1*max(BB)));
fprintf(fid3, '100, PreemptionWithHOLDRELEASE, Frozen, 0.5, 0.5,');
fclose(fid3);

if isfile(sprintf('Experiment%i/Schedule.txt',exp_ID))
    fid4 = fopen(sprintf('Experiment%i/in/historySCHED1.txt',exp_ID),'wt');
    schedule = readmatrix(sprintf('Experiment%i/Schedule.txt',exp_ID));
    node = ["",""];
    for i = 1:length(architecture)
        for j = 1:2
            if architecture(i,j) > 0
                node(j) = sprintf('ES%i',abs(architecture(i,j)));
            else
                node(j) = sprintf('SW%i',abs(architecture(i,j)));
            end
        end
        if i ~= 1
            fprintf(fid4, '\n');
        end
        fprintf(fid4, sprintf('%s,%s\n',node(1),node(2)));

        sched = sortrows(schedule(schedule(:,2) == i,:),4);
        inst = zeros(1,max(sched(:,1))+1);
        for j = 1:length(sched(:,1))
            fprintf(fid4, sprintf('%f\t%f\ttt%i.0\t%i\n',sched(j,4)/1000,sched(j,5)/1000,sched(j,1)+1,inst(sched(j,1)+1)));
            inst(sched(j,1)+1) = inst(sched(j,1)+1)+1;
        end

        %prev_id = 0;
        %inst = 0;
        %for j = 1:length(schedule(:,1))
        %    if schedule(j,2) == i
        %        if prev_id ~= schedule(j,1)
        %            inst = 0;
        %            prev_id = schedule(j,1);
        %        end
        %        fprintf(fid4, sprintf('%f\t%f\ttt%i.0\t%i\n',schedule(j,4)/1000,schedule(j,5)/1000,schedule(j,1)+1,inst));
        %        inst = inst + 1;
        %    end
        %end
    end
    fprintf(fid4, '#');
    fclose(fid4);
end
end

function [UT,UA,UB] = struct_to_file(message_struct, route, architecture, type, file)

UT = zeros(1,length(architecture));
UA = zeros(1,length(architecture));
UB = zeros(1,length(architecture));

for i = 1:length(message_struct)
    if type == "TT"
        fprintf(file, sprintf('tt%i.0, ',i));
        fprintf(file, sprintf('%i, ',message_struct(i).length));
        fprintf(file, sprintf('%i, ',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
        fprintf(file, sprintf('vl%i%i%i, ',message_struct(i).destination, message_struct(i).source, message_struct(i).path));
        fprintf(file, sprintf('TT, %i, 0.0\n',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
        path = route{message_struct(i).destination, message_struct(i).source}{message_struct(i).path}(:);
        num_links = length(path) - 1;
        for j = 1:num_links
            l = find(architecture(:,1) == path(j) & architecture(:,2) == path(j+1));
            UT(l)=UT(l)+((message_struct(i).length/message_struct(i).period)/12.5);
        end
    else
        if type == "ClassA" && mod(i,2) == 0
            fprintf(file, sprintf('rc%i.0, ',i));
            fprintf(file, sprintf('%i, ',message_struct(i).length));
            fprintf(file, sprintf('%i, ',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
            fprintf(file, sprintf('vl%i%i%i, ',message_struct(i).destination, message_struct(i).source, message_struct(i).path));
            fprintf(file, sprintf('CLASS_B, %i, 0.0',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
            if i ~= length(message_struct)
                fprintf(file,'\n');
            end
            path = route{message_struct(i).destination, message_struct(i).source}{message_struct(i).path}(:);
            num_links = length(path) - 1;
            for j = 1:num_links
                l = find(architecture(:,1) == path(j) & architecture(:,2) == path(j+1));
                UB(l)=UB(l)+((message_struct(i).length/(message_struct(i).period + message_struct(i).min_inter_arr_time))/12.5);
            end
        else
            fprintf(file, sprintf('rc%i.0, ',i));
            fprintf(file, sprintf('%i, ',message_struct(i).length));
            fprintf(file, sprintf('%i, ',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
            fprintf(file, sprintf('vl%i%i%i, ',message_struct(i).destination, message_struct(i).source, message_struct(i).path));
            fprintf(file, sprintf('CLASS_A, %i, 0.0',(message_struct(i).period + message_struct(i).min_inter_arr_time)));
            if i ~= length(message_struct)
                fprintf(file,'\n');
            end
            path = route{message_struct(i).destination, message_struct(i).source}{message_struct(i).path}(:);
            num_links = length(path) - 1;
            for j = 1:num_links
                l = find(architecture(:,1) == path(j) & architecture(:,2) == path(j+1));
                UA(l)=UA(l)+((message_struct(i).length/(message_struct(i).period + message_struct(i).min_inter_arr_time))/12.5);
            end
        end
    end
end
end