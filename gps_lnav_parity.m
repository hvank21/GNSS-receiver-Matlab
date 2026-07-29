function parity = gps_lnav_parity(d,d29s,d30s)
%GPS_LNAV_PARITY GPS LNAV parity.

    d = logical(d(:).');
    x = @(i) d(i);

    D25 = xor_many([d29s,x(1),x(2),x(3),x(5),x(6),x(10),x(11),x(12),x(13),x(14),x(17),x(18),x(20),x(23)]);
    D26 = xor_many([d30s,x(2),x(3),x(4),x(6),x(7),x(11),x(12),x(13),x(14),x(15),x(18),x(19),x(21),x(24)]);
    D27 = xor_many([d29s,x(1),x(3),x(4),x(5),x(7),x(8),x(12),x(13),x(14),x(15),x(16),x(19),x(20),x(22)]);
    D28 = xor_many([d30s,x(2),x(4),x(5),x(6),x(8),x(9),x(13),x(14),x(15),x(16),x(17),x(20),x(21),x(23)]);
    D29 = xor_many([d30s,x(1),x(3),x(5),x(6),x(7),x(9),x(10),x(14),x(15),x(16),x(17),x(18),x(21),x(22),x(24)]);
    D30 = xor_many([d29s,x(3),x(5),x(6),x(8),x(9),x(10),x(11),x(13),x(15),x(19),x(22),x(23),x(24)]);

    parity = double([D25 D26 D27 D28 D29 D30]);
end

function y = xor_many(v)
    y = false;
    for k = 1:numel(v)
        y = xor(y,logical(v(k)));
    end
end
