function x = gps_read_bin(fileName,settings,startSeconds,durationSeconds)
%GPS_READ_BIN Читання комплексних int16 IQ-даних.

    switch string(settings.fileFormat)
        case "IQ_INT16"
            valuesPerSample = 2;
        case "I1Q1I2Q2_INT16"
            valuesPerSample = 4;
        otherwise
            error('Невідомий формат файла.');
    end

    startSample = floor(startSeconds*settings.Fs);
    numSamples = floor(durationSeconds*settings.Fs);
    byteOffset = startSample*valuesPerSample*2;

    fid = fopen(fileName,'rb',settings.byteOrder);
    if fid < 0
        error('Не вдалося відкрити файл: %s',fileName);
    end
    cleaner = onCleanup(@() fclose(fid)); %#ok<NASGU>

    if fseek(fid,byteOffset,'bof') ~= 0
        error('Не вдалося перейти до потрібної позиції файла.');
    end

    raw = fread(fid,numSamples*valuesPerSample,'int16=>double');

    if valuesPerSample == 2
        raw = raw(1:2*floor(numel(raw)/2));
        raw = reshape(raw,2,[]);
        x = complex(raw(1,:),raw(2,:)).';
    else
        raw = raw(1:4*floor(numel(raw)/4));
        raw = reshape(raw,4,[]);
        if settings.channel == 1
            x = complex(raw(1,:),raw(2,:)).';
        else
            x = complex(raw(3,:),raw(4,:)).';
        end
    end

    if settings.removeDC && ~isempty(x)
        x = x-mean(x);
    end

    if settings.normalizeInput && ~isempty(x)
        s = sqrt(mean(abs(x).^2));
        if s > 0
            x = x/s;
        end
    end
end
