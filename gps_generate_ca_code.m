function ca = gps_generate_ca_code(prn)
%GPS_GENERATE_CA_CODE GPS L1 C/A код PRN 1...32, значення +1/-1.

    taps = [ ...
         2  6; 3  7; 4  8; 5  9; 1  9; 2 10; 1  8; 2  9;
         3 10; 2  3; 3  4; 5  6; 6  7; 7  8; 8  9; 9 10;
         1  4; 2  5; 3  6; 4  7; 5  8; 6  9; 1  3; 4  6;
         5  7; 6  8; 7  9; 8 10; 1  6; 2  7; 3  8; 4  9];

    g1 = ones(1,10);
    g2 = ones(1,10);
    bits = zeros(1,1023);

    for k = 1:1023
        bits(k) = xor(g1(10),xor(g2(taps(prn,1)),g2(taps(prn,2))));
        fb1 = xor(g1(3),g1(10));
        fb2 = xor(xor(xor(xor(xor(g2(2),g2(3)),g2(6)),g2(8)),g2(9)),g2(10));
        g1 = [fb1 g1(1:9)];
        g2 = [fb2 g2(1:9)];
    end

    ca = 1-2*bits;
end
