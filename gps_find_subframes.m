function [subframes,polarity] = gps_find_subframes(bits)
%GPS_FIND_SUBFRAMES Пошук преамбули 10001011 і перевірка parity.

    bits = bits(:).';
    preamble = [1 0 0 0 1 0 1 1];
    subframes = struct([]);
    polarity = 1;

    for pol = [1 -1]
        if pol == 1
            b = bits;
        else
            b = 1-bits;
        end

        candidates = strfind(char(b+'0'),char(preamble+'0'));
        found = struct([]);
        count = 0;

        for c = candidates
            if c+299 > numel(b)
                continue;
            end

            raw = b(c:c+299);
            [ok,words] = gps_check_subframe_parity(raw);
            if ~ok
                continue;
            end

            sfid = bits_to_uint(words(2,20:22));
            towCount = bits_to_uint(words(2,1:17));

            if sfid < 1 || sfid > 5
                continue;
            end

            count = count+1;
            found(count).startBit = c; %#ok<AGROW>
            found(count).subframeID = sfid;
            found(count).towSeconds = towCount*6;
            found(count).rawBits = raw;
            found(count).dataWords = words;
        end

        if ~isempty(found)
            subframes = found;
            polarity = pol;
            return;
        end
    end
end

function value = bits_to_uint(bits)
    value = sum(double(bits(:).').*2.^(numel(bits)-1:-1:0));
end
