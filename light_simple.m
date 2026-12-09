m = 'light_simple';
if bdIsLoaded(m), close_system(m, 0); end
if exist([m '.slx'], 'file'), delete([m '.slx']); end
new_system(m);
set_param(m, 'Location', [150 150 950 650]);
open_system(m);

% 1) Blocks
add_block('simulink/Sources/Pulse Generator', [m '/Motion'], ...
    'Period', '15', 'PulseWidth', '15', 'Position', [40 50 90 90]);
add_block('simulink/Continuous/Transfer Fcn', [m '/RC_Timer'], ...
    'Numerator', '[1]', 'Denominator', '[2 1]', 'Position', [150 50 220 90]);
add_block('simulink/Discontinuities/Relay', [m '/Switch'], ...
    'OnSwitchValue', '0.4', 'OffSwitchValue', '0.15', ...
    'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', [280 50 330 90]);
add_block('simulink/Signal Routing/Mux', [m '/Mux'], ...
    'Inputs', '2', 'Position', [390 50 400 140]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [450 75 500 115]);

% 2) Wiring
add_line(m, 'Motion/1',   'RC_Timer/1');
add_line(m, 'RC_Timer/1', 'Switch/1');
add_line(m, 'Switch/1',   'Mux/1');
add_line(m, 'Motion/1',   'Mux/2', 'autorouting', 'on');
add_line(m, 'Mux/1',      'Scope/1');

% 3) Run & Save
set_param(m, 'StopTime', '30');
save_system(m);
sim(m);
open_system([m '/Scope']);
open_system(m);
