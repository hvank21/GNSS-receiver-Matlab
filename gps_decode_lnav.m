function nav = gps_decode_lnav(track)
%GPS_DECODE_LNAV Декодування LNAV лише для ділянок зі tracking lock.

    nav = struct( ...
        'navBits',[],'bitPolarity',1,'bitSyncOffsetMs',NaN, ...
        'subframes',[],'ephemeris',gps_empty_ephemeris());

    if isempty(track.IP) || mean(track.lockIndicator,'omitnan') < 0.4
        return;
    end

    IP = track.IP(:);
    [offset,bits] = gps_bit_sync(IP);
    nav.bitSyncOffsetMs = offset;

    if isempty(bits)
        return;
    end

    [subframes,polarity] = gps_find_subframes(bits);
    nav.navBits = bits*polarity;
    nav.bitPolarity = polarity;
    nav.subframes = subframes;

    if ~isempty(subframes)
        nav.ephemeris = gps_decode_ephemeris(subframes);
    end
end
