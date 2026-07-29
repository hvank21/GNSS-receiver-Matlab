[README_UA.md](https://github.com/user-attachments/files/30508822/README_UA.md)
# MATLAB GPS L1 C/A BIN Receiver v4

Перероблена версія приймача для `int16` IQ-файлів.

## Головні зміни v4

- FLL-assisted PLL протягом перших 200 мс;
- обмеження Doppler та швидкості його зміни;
- carrier-aided DLL;
- стабільне структурне збереження tracking;
- оцінка C/N0 методом моментів;
- реальний індикатор tracking lock;
- окремі діагностичні фігури:
  - Prompt I/Q;
  - Doppler;
  - C/N0;
  - DLL/FLL/PLL errors;
- фіктивні псевдовідстані видалені;
- `Pseudorange_m` залишається `NaN`, доки не отримано точну часову прив'язку.

## Запуск

```matlab
clear functions;
rehash;
run_gps_receiver
```

## Формати

Один канал:

```text
I Q I Q ...
```

Два канали:

```text
I1 Q1 I2 Q2 ...
```

Тип — `int16 little-endian`.

## Як трактувати результат

Надійний канал повинен мати:

- плавний Doppler;
- C/N0 переважно вище 24–30 dB-Hz;
- `TrackingLock = true`;
- стабільні Prompt I/Q;
- після достатнього часу — валідні LNAV subframes 1–3.

`Acquisition candidates` — лише кандидати. Реальними супутниками вважаються
канали у `result.lockedPRN`.

## Результати

```matlab
gpsResult.acquisition
gpsResult.tracking
gpsResult.lockedPRN
gpsResult.ephemeris
gpsResult.validPRN
gpsResult.measurements
```
