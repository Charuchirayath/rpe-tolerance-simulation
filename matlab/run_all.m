%% Run both exercises and write all figures and result tables
here = fileparts(mfilename('fullpath'));
run(fullfile(here, 'exercise1_pulley.m'));
fprintf('\n');
run(fullfile(here, 'exercise2_freewheel.m'));
