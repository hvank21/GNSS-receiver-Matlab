function [bestOffset,navBits] = gps_bit_sync(IP)
%GPS_BIT_SYNC Пошук 20-мс границь навігаційних бітів.

    bestMetric = -inf;
    bestOffset = NaN;
    navBits = [];

    for offset = 0:19
        usable = floor((numel(IP)-offset)/20)*20;
        if usable < 1200
            continue;
        end

        x = reshape(IP(offset+1:offset+usable),20,[]);
        s = sum(x,1);
        metric = mean(abs(s))/max(std(abs(s)),eps);

        if metric > bestMetric
            bestMetric = metric;
            bestOffset = offset;
            navBits = double(s>=0);
        end
    end
end
