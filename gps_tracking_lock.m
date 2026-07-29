function lock = gps_tracking_lock(track,settings)
%GPS_TRACKING_LOCK Логічний індикатор стійкого tracking.

    n = numel(track.IP);
    lock = false(n,1);
    w = 200;

    for k = 1:n
        a = max(1,k-w+1);
        d = track.carrierDopplerHz(a:k);
        c = track.CN0DbHz(a:k);

        freqStable = std(d,'omitnan') < settings.maxTrackingDopplerStdHz;
        cn0Good = median(c,'omitnan') >= settings.minTrackingCN0DbHz;
        lock(k) = freqStable && cn0Good;
    end
end
