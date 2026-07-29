function tracking = gps_tracking(fileName,settings,detected)
%GPS_TRACKING FLL-assisted PLL + DLL tracking.
%
% Перші settings.fllAssistDurationMs використовується FLL для захоплення.
% Після цього працює PLL з обмеженням частоти та швидкості її зміни.

    numChannels = numel(detected);
    numMsRequested = floor(settings.trackDuration*1000);
    trackingCell = cell(numChannels,1);

    xAll = gps_read_bin( ...
        fileName,settings,settings.startOffsetSeconds, ...
        settings.trackDuration+0.005);

    if isempty(xAll)
        error('Немає даних для tracking.');
    end

    for ch = 1:numChannels
        prn = detected(ch).PRN;
        fprintf('\nTracking PRN %02d...\n',prn);

        out = initialize_output(prn,numMsRequested);
        out.initialDopplerHz = detected(ch).dopplerHz;
        out.initialCodePhaseSamples = detected(ch).codePhaseSamples;

        % FFT-correlation peak is the start offset of the received code epoch.
        localPtr = round(detected(ch).codePhaseSamples)+1;
        localPtr = max(1,localPtr);

        ca = gps_generate_ca_code(prn);

        carrierDoppler = detected(ch).dopplerHz;
        carrierPhase = 0;
        codeFreq = settings.codeFrequencyBasis * ...
            (1+carrierDoppler/settings.gpsL1Frequency);
        codePhase = 0;

        pllIntegrator = 0;
        dllIntegrator = 0;
        prevPrompt = complex(NaN,NaN);
        validMs = 0;

        absoluteBase = floor(settings.startOffsetSeconds*settings.Fs);

        for ms = 1:numMsRequested
            codeStep = codeFreq/settings.Fs;

            if ~isfinite(codeStep) || codeStep <= 0
                break;
            end

            samplesThisMs = ceil((settings.codeLength-codePhase)/codeStep);
            samplesThisMs = max(1,samplesThisMs);

            if localPtr+samplesThisMs-1 > numel(xAll)
                break;
            end

            block = xAll(localPtr:localPtr+samplesThisMs-1);
            chipAxis = codePhase+(0:samplesThisMs-1)*codeStep;

            eCode = lookup_code(ca,chipAxis-settings.earlyLateSpacingChips);
            pCode = lookup_code(ca,chipAxis);
            lCode = lookup_code(ca,chipAxis+settings.earlyLateSpacingChips);

            n = (0:samplesThisMs-1).';
            phase = carrierPhase+2*pi*(settings.IF+carrierDoppler)*n/settings.Fs;
            bb = block.*exp(-1j*phase);

            P = sum(bb.*pCode);
            E = sum(bb.*eCode);
            L = sum(bb.*lCode);

            % FLL discriminator from phase rotation of consecutive prompt values.
            fllErrorHz = 0;
            if isfinite(real(prevPrompt))
                fllErrorHz = angle(P*conj(prevPrompt))/(2*pi*1e-3);
            end
            prevPrompt = P;

            % Costas PLL discriminator is insensitive to 180-degree nav bit flips.
            pllErrorCycles = atan2(imag(P),real(P))/(2*pi);
            pllIntegrator = pllIntegrator+settings.pllKi*pllErrorCycles*1e-3;
            pllCorrection = settings.pllKp*pllErrorCycles+pllIntegrator;

            if ms <= settings.fllAssistDurationMs
                targetDoppler = carrierDoppler+settings.fllGain*fllErrorHz;
            else
                targetDoppler = detected(ch).dopplerHz+pllCorrection;
            end

            targetDoppler = min(max(targetDoppler, ...
                detected(ch).dopplerHz-settings.maxCarrierCorrectionHz), ...
                detected(ch).dopplerHz+settings.maxCarrierCorrectionHz);

            maxStepHz = settings.maxDopplerRateHzPerSecond*1e-3;
            deltaHz = targetDoppler-carrierDoppler;
            deltaHz = min(max(deltaHz,-maxStepHz),maxStepHz);
            carrierDoppler = carrierDoppler+deltaHz;

            % Normalized early-minus-late DLL.
            dllError = (abs(E)-abs(L))/max(abs(E)+abs(L),eps);
            dllIntegrator = dllIntegrator+settings.dllKi*dllError*1e-3;
            dllCorrection = settings.dllKp*dllError+dllIntegrator;
            dllCorrection = min(max(dllCorrection, ...
                -settings.maxCodeCorrectionHz),settings.maxCodeCorrectionHz);

            codeFreq = settings.codeFrequencyBasis * ...
                (1+carrierDoppler/settings.gpsL1Frequency) - dllCorrection;

            carrierPhase = mod( ...
                phase(end)+2*pi*(settings.IF+carrierDoppler)/settings.Fs, ...
                2*pi);

            codePhase = codePhase+samplesThisMs*codeStep-settings.codeLength;
            codePhase = mod(codePhase,settings.codeLength);

            validMs = validMs+1;

            out.absoluteSample(validMs) = absoluteBase+localPtr;
            out.codeEpochStartSample(validMs) = absoluteBase+localPtr;
            out.IE(validMs) = real(E);
            out.QE(validMs) = imag(E);
            out.IP(validMs) = real(P);
            out.QP(validMs) = imag(P);
            out.IL(validMs) = real(L);
            out.QL(validMs) = imag(L);
            out.promptMagnitude(validMs) = abs(P);
            out.codeFrequencyHz(validMs) = codeFreq;
            out.carrierDopplerHz(validMs) = carrierDoppler;
            out.carrierFrequencyHz(validMs) = settings.IF+carrierDoppler;
            out.carrierPhaseRad(validMs) = carrierPhase;
            out.codePhaseChips(validMs) = codePhase;
            out.codePhaseSamples(validMs) = codePhase*settings.Fs/settings.codeFrequencyBasis;
            out.fllErrorHz(validMs) = fllErrorHz;
            out.pllErrorCycles(validMs) = pllErrorCycles;
            out.dllError(validMs) = dllError;

            localPtr = localPtr+samplesThisMs;

            if mod(validMs,5000)==0
                fprintf('  %.1f / %.1f с\n',validMs/1000,numMsRequested/1000);
            end
        end

        out = trim_output(out,validMs);
        out.CN0DbHz = gps_estimate_cn0(out.IP,out.QP,settings.cn0WindowMs);
        out.lockIndicator = gps_tracking_lock(out,settings);

        trackingCell{ch} = out;
        fprintf('  Оброблено %.3f с, median C/N0 = %.1f dB-Hz, lock = %.2f\n', ...
            validMs/1000,median(out.CN0DbHz,'omitnan'), ...
            mean(out.lockIndicator,'omitnan'));
    end

    if numChannels == 0
        tracking = struct([]);
    else
        tracking = vertcat(trackingCell{:});
    end
end

function values = lookup_code(ca,phase)
    idx = mod(floor(phase),1023)+1;
    values = ca(idx).';
end

function out = initialize_output(prn,n)
    z = nan(n,1);
    out = struct( ...
        'PRN',prn, ...
        'initialDopplerHz',NaN, ...
        'initialCodePhaseSamples',NaN, ...
        'absoluteSample',z, ...
        'codeEpochStartSample',z, ...
        'IE',z,'QE',z,'IP',z,'QP',z,'IL',z,'QL',z, ...
        'promptMagnitude',z, ...
        'codeFrequencyHz',z, ...
        'carrierFrequencyHz',z, ...
        'carrierDopplerHz',z, ...
        'carrierPhaseRad',z, ...
        'codePhaseChips',z, ...
        'codePhaseSamples',z, ...
        'fllErrorHz',z, ...
        'pllErrorCycles',z, ...
        'dllError',z, ...
        'CN0DbHz',z, ...
        'lockIndicator',z);
end

function out = trim_output(out,n)
    names = fieldnames(out);
    for k = 1:numel(names)
        value = out.(names{k});
        if isnumeric(value) && ~isscalar(value)
            out.(names{k}) = value(1:n);
        end
    end
end
