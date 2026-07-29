%RUN_GPS_RECEIVER Запуск GPS L1 C/A приймача.
clear;
clc;
close all;

result = gps_bin_receiver_gui();

if ~isempty(result)
    assignin('base', 'gpsResult', result);
    fprintf('\nРезультат доступний у workspace як gpsResult.\n');
end
