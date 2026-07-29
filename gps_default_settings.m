function settings = gps_default_settings()
%GPS_DEFAULT_SETTINGS Типові параметри приймача GPS L1 C/A.

    settings = struct;

    settings.Fs = 4e6;
    settings.IF = 0;
    settings.gpsL1Frequency = 1575.42e6;

    settings.fileFormat = "IQ_INT16";
    settings.channel = 1;
    settings.byteOrder = "ieee-le";

    settings.acqPRNs = 1:32;
    settings.acqDuration = 0.020;
    settings.acqThreshold = 2.8;
    settings.dopplerMin = -10000;
    settings.dopplerMax = 10000;
    settings.dopplerStep = 250;

    settings.trackDuration = 60;
    settings.startOffsetSeconds = 0;

    settings.codeFrequencyBasis = 1.023e6;
    settings.codeLength = 1023;
    settings.codePeriod = 1e-3;
    settings.earlyLateSpacingChips = 0.5;

    % FLL-assisted PLL.
    settings.fllAssistDurationMs = 200;
    settings.fllGain = 0.35;
    settings.pllKp = 18;
    settings.pllKi = 180;
    settings.maxCarrierCorrectionHz = 6000;
    settings.maxDopplerRateHzPerSecond = 1500;

    % DLL.
    settings.dllKp = 120;
    settings.dllKi = 20;
    settings.maxCodeCorrectionHz = 1500;

    settings.cn0WindowMs = 200;
    settings.measurementIntervalMs = 1000;
    settings.minTrackingCN0DbHz = 24;
    settings.maxTrackingDopplerStdHz = 500;

    settings.removeDC = true;
    settings.normalizeInput = false;
    settings.plotTracking = true;
    settings.verbose = true;
end
