function gps_save_results(inputFile,result)
%GPS_SAVE_RESULTS Збереження MAT і CSV.

    [folder,name] = fileparts(inputFile);
    matFile = fullfile(folder,[name '_gps_results_v4.mat']);
    acqFile = fullfile(folder,[name '_acquisition_v4.csv']);
    measFile = fullfile(folder,[name '_measurements_v4.csv']);

    save(matFile,'result','-v7.3');
    writetable(struct2table(result.acquisition),acqFile);

    if ~isempty(result.measurements)
        writetable(result.measurements,measFile);
    end

    fprintf('\nЗбережено:\n%s\n%s\n',matFile,acqFile);
    if ~isempty(result.measurements)
        fprintf('%s\n',measFile);
    end
end
