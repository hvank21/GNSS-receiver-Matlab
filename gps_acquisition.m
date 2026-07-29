function acquisition = gps_acquisition(x,settings)
%GPS_ACQUISITION FFT acquisition з некогерентним накопиченням.

    samplesPerCode = round(settings.Fs*1e-3);
    numMs = floor(numel(x)/samplesPerCode);

    if numMs < 2
        error('Для acquisition потрібно не менше 2 мс.');
    end

    x = x(1:numMs*samplesPerCode);
    x = reshape(x,samplesPerCode,numMs);

    bins = settings.dopplerMin:settings.dopplerStep:settings.dopplerMax;
    t = (0:samplesPerCode-1).'/settings.Fs;

    template = struct( ...
        'PRN',0,'detected',false,'metric',0, ...
        'dopplerHz',NaN,'codePhaseSamples',NaN, ...
        'peak1',0,'peak2',0);
    acquisition = repmat(template,numel(settings.acqPRNs),1);

    for p = 1:numel(settings.acqPRNs)
        prn = settings.acqPRNs(p);
        code = gps_sample_ca_code(prn,settings.Fs,samplesPerCode,0);
        codeFFT = conj(fft(code));

        bestPeak = -inf;
        bestBin = NaN;
        bestIdx = NaN;
        bestMap = [];

        for b = 1:numel(bins)
            carrier = exp(-1j*2*pi*(settings.IF+bins(b))*t);
            powerMap = zeros(samplesPerCode,1);

            for m = 1:numMs
                mixed = x(:,m).*carrier;
                c = ifft(fft(mixed).*codeFFT);
                powerMap = powerMap+abs(c).^2;
            end

            [peak,idx] = max(powerMap);
            if peak > bestPeak
                bestPeak = peak;
                bestBin = bins(b);
                bestIdx = idx;
                bestMap = powerMap;
            end
        end

        exclusion = max(2,round(settings.Fs/1.023e6));
        mask = true(samplesPerCode,1);
        r = mod((bestIdx-exclusion:bestIdx+exclusion)-1,samplesPerCode)+1;
        mask(r) = false;
        peak2 = max(bestMap(mask));
        metric = bestPeak/max(peak2,eps);

        acquisition(p).PRN = prn;
        acquisition(p).detected = metric >= settings.acqThreshold;
        acquisition(p).metric = metric;
        acquisition(p).dopplerHz = bestBin;
        acquisition(p).codePhaseSamples = bestIdx-1;
        acquisition(p).peak1 = bestPeak;
        acquisition(p).peak2 = peak2;

        if settings.verbose
            mark = '';
            if acquisition(p).detected
                mark = ' DETECTED';
            end
            fprintf('PRN %02d: metric=%5.2f Doppler=%7.0f Hz code=%5d%s\n', ...
                prn,metric,bestBin,bestIdx-1,mark);
        end
    end
end
