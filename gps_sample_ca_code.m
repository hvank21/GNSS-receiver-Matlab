function code = gps_sample_ca_code(prn,Fs,numSamples,codePhaseChips)
%GPS_SAMPLE_CA_CODE Дискретизація C/A-коду.

    if nargin < 4
        codePhaseChips = 0;
    end

    ca = gps_generate_ca_code(prn);
    idx = floor(codePhaseChips+(0:numSamples-1)*1.023e6/Fs);
    idx = mod(idx,1023)+1;
    code = ca(idx).';
end
