function [allOk,dataWords] = gps_check_subframe_parity(raw300)
%GPS_CHECK_SUBFRAME_PARITY Перевірка parity десяти LNAV-слів.

    raw300 = raw300(:).';
    dataWords = zeros(10,24);

    for prev29 = 0:1
        for prev30 = 0:1
            p29 = prev29;
            p30 = prev30;
            decoded = zeros(10,24);
            ok = true;

            for w = 1:10
                word = raw300((w-1)*30+1:w*30);
                data = word(1:24);
                if p30
                    data = 1-data;
                end

                if any(gps_lnav_parity(data,p29,p30) ~= word(25:30))
                    ok = false;
                    break;
                end

                decoded(w,:) = data;
                p29 = word(29);
                p30 = word(30);
            end

            if ok
                allOk = true;
                dataWords = decoded;
                return;
            end
        end
    end

    allOk = false;
end
