function measurements = gps_compute_measurements(tracking,ephemeris,settings)
%GPS_COMPUTE_MEASUREMENTS Формування перевірених tracking-вимірювань.
%
% Без декодованого TOW абсолютна псевдовідстань не формується.
% Це навмисно: фіктивна спільна затримка більше не додається.

    if isempty(tracking)
        measurements = table();
        return;
    end

    interval = max(1,round(settings.measurementIntervalMs));
    nCommon = min(arrayfun(@(x) numel(x.IP),tracking));
    epochs = 1:interval:nCommon;
    rows = {};

    for e = epochs
        for k = 1:numel(tracking)
            ephIndex = find([ephemeris.PRN]==tracking(k).PRN,1);
            ephValid = ~isempty(ephIndex) && ephemeris(ephIndex).valid;

            tow = NaN;
            if ephValid
                tow = ephemeris(ephIndex).data.TOW;
            end

            locked = logical(tracking(k).lockIndicator(e));
            pseudo = NaN;

            rows(end+1,:) = { ... %#ok<AGROW>
                (e-1)/1000, ...
                tracking(k).PRN, ...
                pseudo, ...
                tracking(k).carrierDopplerHz(e), ...
                tracking(k).carrierPhaseRad(e)/(2*pi), ...
                tracking(k).CN0DbHz(e), ...
                tracking(k).codeEpochStartSample(e), ...
                tracking(k).codePhaseSamples(e), ...
                locked, ...
                tow, ...
                ephValid};
        end
    end

    measurements = cell2table(rows,'VariableNames',{ ...
        'TimeFromStart_s','PRN','Pseudorange_m','Doppler_Hz', ...
        'CarrierPhase_cycles','CN0_dBHz','CodeEpochStartSample', ...
        'ResidualCodePhase_samples','TrackingLock','TOW_s', ...
        'EphemerisValid'});
end
