:: exp_ID
set i_architecture=[1 -1;2 -1;3 -1;4 -1;-1 -2;5 -2;6 -2;7 -2;8 -2;-2 -3;9 -3;10 -3;11 -3;12 -3;-3 -4;13 -4;14 -4;15 -4;16 -4;-4 -5;17 -5;18 -5;19 -5;20 -5]
set i_full_duplex=true
set i_num_messages=100
set i_bandwidth=12.5
::----------------------------------------->byte/us
set i_msg_length=[500 1500]
::----------------------------------------->bytes
set max_link_load=30
::----------------------------------------->%
set i_periodic=50
::----------------------------------------->%
set i_jitter_transmission=50
::----------------------------------------->%
set i_jitter_reception=50
::----------------------------------------->%
set i_deadline=100
::----------------------------------------->%
set i_hard_real_time=50
::----------------------------------------->%
set i_max_period=10000
::----------------------------------------->us
set i_max_offset=[0 0]
::----------------------------------------->us
set i_jitter_transmission_range=[1 100]
::----------------------------------------->us
set i_max_inter_arr_time=10000
::----------------------------------------->us
set i_jitter_reception_range=[1 100]
::----------------------------------------->us
set i_deadline_range=[500 1000]
::----------------------------------------->us
set num_queues=4
set num_experiments=10
FOR /L %%A IN (5,5,%max_link_load%) DO (
	FOR /L %%B IN (1,1,%num_experiments%) DO (
		matlab -wait -nosplash -nodesktop -r "Network_generator(%%A%%B,%i_architecture%,%i_full_duplex%,%i_num_messages%,%i_bandwidth%,%i_msg_length%,%%A,%i_periodic%,%i_jitter_transmission%,%i_jitter_reception%,%i_deadline%,%i_hard_real_time%,%i_max_period%,%i_max_offset%,%i_jitter_transmission_range%,%i_max_inter_arr_time%,%i_jitter_reception_range%,%i_deadline_range%); quit();"
		matlab -wait -nosplash -nodesktop -r "Mapping_tool(%%A%%B); quit();"
		START /W TSN_HeuristicScheduler.exe %%A%%B STHS_input.txt %num_queues%
		matlab -wait -nosplash -nodesktop -r "AVB_analysis_input_generator(%%A%%B); quit();"
		matlab -wait -nosplash -nodesktop -r "AVBNetCal_analysis_input_generator(%%A%%B); quit();"
		START /W AVB_analysis.exe %%A%%B
		START /W AVB_analysis_V2.exe %%A%%B
		START /W AVB_analysis_new.exe %%A%%B
		taskkill /IM TSNNetCal.exe /F
		start "NetCal" /B "TSNNetCal.exe" Experiment%%A%%B > Experiment%%A%%B/out.txt
	)
)
matlab -wait -nosplash -nodesktop -r "Graph_results(%max_link_load%,%num_experiments%); quit();"