function cn0 = gps_estimate_cn0(IP,QP,windowMs)
%GPS_ESTIMATE_CN0 Moment-method C/N0 estimate for 1-ms prompt correlators.

    p = complex(IP(:),QP(:));
    n = numel(p);
    cn0 = nan(n,1);

    w = max(40,round(windowMs));
    half = floor(w/2);
    T = 1e-3;

    for k = 1:n
        a = max(1,k-half);
        b = min(n,k+half);
        q = p(a:b);

        M2 = mean(abs(q).^2);
        M4 = mean(abs(q).^4);

        signalPower = sqrt(max(2*M2^2-M4,0));
        noisePower = max(M2-signalPower,eps);

        cn0(k) = 10*log10(max(signalPower/noisePower,eps)/T);
    end
end
