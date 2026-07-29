function gps_plot_tracking(tracking)
%GPS_PLOT_TRACKING Окремі діагностичні фігури для кожного PRN.

    for k = 1:numel(tracking)
        t = (0:numel(tracking(k).IP)-1)/1000;
        prn = tracking(k).PRN;

        figure('Name',sprintf('PRN %02d: Prompt correlators',prn));
        plot(t,tracking(k).IP);
        hold on;
        plot(t,tracking(k).QP);
        grid on;
        xlabel('Час, с');
        ylabel('Корелятор');
        legend('I_P','Q_P');
        title(sprintf('PRN %02d: Prompt I/Q',prn));

        figure('Name',sprintf('PRN %02d: Doppler',prn));
        plot(t,tracking(k).carrierDopplerHz);
        grid on;
        xlabel('Час, с');
        ylabel('Doppler, Гц');
        title(sprintf('PRN %02d: оцінка Doppler',prn));

        figure('Name',sprintf('PRN %02d: CN0',prn));
        plot(t,tracking(k).CN0DbHz);
        grid on;
        xlabel('Час, с');
        ylabel('C/N0, dB-Hz');
        title(sprintf('PRN %02d: C/N0',prn));

        figure('Name',sprintf('PRN %02d: DLL/FLL/PLL',prn));
        plot(t,tracking(k).dllError);
        hold on;
        plot(t,tracking(k).pllErrorCycles);
        plot(t,tracking(k).fllErrorHz/1000);
        grid on;
        xlabel('Час, с');
        legend('DLL error','PLL error, cycles','FLL error/1000');
        title(sprintf('PRN %02d: дискримінатори',prn));
    end
end
