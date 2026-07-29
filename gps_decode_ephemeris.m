function eph = gps_decode_ephemeris(subframes)
%GPS_DECODE_EPHEMERIS Декодування GPS LNAV subframes 1, 2, 3.

    eph = gps_empty_ephemeris();

    i1 = find([subframes.subframeID]==1,1);
    i2 = find([subframes.subframeID]==2,1);
    i3 = find([subframes.subframeID]==3,1);

    if isempty(i1) || isempty(i2) || isempty(i3)
        return;
    end

    w1 = subframes(i1).dataWords;
    w2 = subframes(i2).dataWords;
    w3 = subframes(i3).dataWords;

    eph.TOW = subframes(i1).towSeconds;
    eph.weekNumber10bit = u(w1,3,1,10);
    eph.health = u(w1,3,17,6);
    eph.IODC = u(w1,3,23,2)*256+u(w1,8,1,8);
    eph.TGD = s(w1,7,17,8)*2^-31;
    eph.Toc = u(w1,8,9,16)*2^4;
    eph.af2 = s(w1,9,1,8)*2^-55;
    eph.af1 = s(w1,9,9,16)*2^-43;
    eph.af0 = s(w1,10,1,22)*2^-31;

    eph.IODE2 = u(w2,3,1,8);
    eph.Crs = s(w2,3,9,16)*2^-5;
    eph.deltaN = s(w2,4,1,16)*2^-43*pi;
    eph.M0 = sj(w2,4,17,8,5,1,24)*2^-31*pi;
    eph.Cuc = s(w2,6,1,16)*2^-29;
    eph.e = uj(w2,6,17,8,7,1,24)*2^-33;
    eph.Cus = s(w2,8,1,16)*2^-29;
    eph.sqrtA = uj(w2,8,17,8,9,1,24)*2^-19;
    eph.Toe = u(w2,10,1,16)*2^4;

    eph.Cic = s(w3,3,1,16)*2^-29;
    eph.Omega0 = sj(w3,3,17,8,4,1,24)*2^-31*pi;
    eph.Cis = s(w3,5,1,16)*2^-29;
    eph.i0 = sj(w3,5,17,8,6,1,24)*2^-31*pi;
    eph.Crc = s(w3,7,1,16)*2^-5;
    eph.omega = sj(w3,7,17,8,8,1,24)*2^-31*pi;
    eph.OmegaDot = s(w3,9,1,24)*2^-43*pi;
    eph.IODE3 = u(w3,10,1,8);
    eph.IDOT = s(w3,10,9,14)*2^-43*pi;

    eph.valid = eph.IODE2==eph.IODE3 && ...
        mod(eph.IODC,256)==eph.IODE2 && ...
        eph.sqrtA>0 && eph.e>=0 && eph.e<1;
end

function v = u(w,wn,b,n)
    v = bu(w(wn,b:b+n-1));
end
function v = s(w,wn,b,n)
    v = bs(w(wn,b:b+n-1));
end
function v = uj(w,w1,b1,n1,w2,b2,n2)
    v = bu([w(w1,b1:b1+n1-1),w(w2,b2:b2+n2-1)]);
end
function v = sj(w,w1,b1,n1,w2,b2,n2)
    v = bs([w(w1,b1:b1+n1-1),w(w2,b2:b2+n2-1)]);
end
function v = bu(bits)
    v = sum(double(bits(:).').*2.^(numel(bits)-1:-1:0));
end
function v = bs(bits)
    v = bu(bits);
    if bits(1)
        v = v-2^numel(bits);
    end
end
