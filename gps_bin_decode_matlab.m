function result = gps_bin_decode_matlab(fileName,settings)
%GPS_BIN_DECODE_MATLAB Повний цикл GPS L1 C/A.

    if ~isfile(fileName)
        error('Файл не знайдено: %s',fileName);
    end

    fprintf('\nФайл: %s\nFs: %.3f МГц\nIF: %.3f кГц\n', ...
        fileName,settings.Fs/1e6,settings.IF/1e3);

    xAcq = gps_read_bin( ...
        fileName,settings,settings.startOffsetSeconds,settings.acqDuration);

    acquisition = gps_acquisition(xAcq,settings);
    detected = acquisition([acquisition.detected]);

    if isempty(detected)
        warning('Супутники не знайдені.');
        result = struct('settings',settings,'acquisition',acquisition, ...
            'tracking',struct([]),'ephemeris',struct([]), ...
            'measurements',table(),'validPRN',[]);
        gps_save_results(fileName,result);
        return;
    end

    fprintf('\nКандидати acquisition: ');
    fprintf('%d ',[detected.PRN]);
    fprintf('\n');

    tracking = gps_tracking(fileName,settings,detected);

    ephemerisCell = cell(numel(tracking),1);

    for k = 1:numel(tracking)
        nav = gps_decode_lnav(tracking(k));

        item = struct( ...
            'PRN',tracking(k).PRN, ...
            'navBits',nav.navBits, ...
            'bitPolarity',nav.bitPolarity, ...
            'bitSyncOffsetMs',nav.bitSyncOffsetMs, ...
            'subframes',nav.subframes, ...
            'data',nav.ephemeris, ...
            'valid',nav.ephemeris.valid);

        ephemerisCell{k} = item;
    end

    ephemeris = vertcat(ephemerisCell{:});
    measurements = gps_compute_measurements(tracking,ephemeris,settings);

    validPRN = [ephemeris([ephemeris.valid]).PRN];
    lockedPRN = [tracking(arrayfun(@(x) mean(x.lockIndicator,'omitnan')>=0.4,tracking)).PRN];

    result = struct( ...
        'settings',settings, ...
        'acquisition',acquisition, ...
        'tracking',tracking, ...
        'ephemeris',ephemeris, ...
        'measurements',measurements, ...
        'lockedPRN',lockedPRN, ...
        'validPRN',validPRN);

    gps_save_results(fileName,result);

    if settings.plotTracking
        gps_plot_tracking(tracking);
    end

    fprintf('\n=== Результат v4 ===\n');
    fprintf('Acquisition candidates: %d PRN\n',numel(detected));
    fprintf('Tracking lock:          %d PRN\n',numel(lockedPRN));
    fprintf('Valid ephemerides:      %d PRN\n',numel(validPRN));

    if ~isempty(measurements)
        disp(measurements(1:min(20,height(measurements)),:));
    end
end
