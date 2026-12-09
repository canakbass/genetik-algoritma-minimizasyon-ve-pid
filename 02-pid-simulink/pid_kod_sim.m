function [J, t, W, U] = pid_kod_sim(K, P)
% PID_KOD_SIM  Simulink modelinin (pid_model_olustur.m) kodla yazilmis esi.
% Simulink olmayan ortamlarda (ornegin GNU Octave) ve yedek olarak kullanilir.
%
%   [J, t, W, U] = pid_kod_sim(K, P)
%
%   K : n x 3  ([Kp Ki Kd] her satir bir birey)  veya  n x 4  ([Kp Ki Kd N])
%   P : parametre yapisi (motor, Vmax, Nf, T, dt)
%   J : n x 1  ITAE degerleri  (integral t*|e(t)| dt)
%   t : zaman vektoru,  W : hiz cevaplari,  U : motora uygulanan gerilim
%
% Kapali cevrim:  e = 1 - w
%                 u = Kp*e + Ki*integral(e) + Kd * N*s/(s+N) * e   (filtreli turev)
%                 V = doygunluk(u, -Vmax, +Vmax)
%                 J_m*dw/dt = K_m*i - b_m*w        (mekanik)
%                 L_m*di/dt = V - R_m*i - K_m*w    (elektrik)
% Cozum: 4. dereceden Runge-Kutta, sabit adim dt (Simulink'teki ode4 ile ayni).

    n  = size(K, 1);
    Kp = K(:,1);  Ki = K(:,2);  Kd = K(:,3);
    if size(K, 2) >= 4, Nf = K(:,4); else, Nf = P.Nf * ones(n,1); end

    adim = round(P.T / P.dt);
    t = (0:adim)' * P.dt;
    W = zeros(adim+1, n);  U = zeros(adim+1, n);

    % durum: [w, i, xi (integral e), xf (turev filtresi), itae]
    x = zeros(n, 5);
    for k = 1:adim
        tk = t(k);
        [k1, V] = turev(x, tk, Kp, Ki, Kd, Nf, P);
        U(k, :) = V';
        k2 = turev(x + P.dt/2 * k1, tk + P.dt/2, Kp, Ki, Kd, Nf, P);
        k3 = turev(x + P.dt/2 * k2, tk + P.dt/2, Kp, Ki, Kd, Nf, P);
        k4 = turev(x + P.dt   * k3, tk + P.dt,   Kp, Ki, Kd, Nf, P);
        x  = x + P.dt/6 * (k1 + 2*k2 + 2*k3 + k4);
        W(k+1, :) = x(:,1)';
    end
    [~, V] = turev(x, t(end), Kp, Ki, Kd, Nf, P);
    U(end, :) = V';
    J = x(:,5);
end

function [dx, V] = turev(x, tt, Kp, Ki, Kd, Nf, P)
% Kapali cevrimin durum turevleri (her satir bir birey)
    w = x(:,1);  i = x(:,2);  xi = x(:,3);  xf = x(:,4);
    e = 1 - w;
    u = Kp .* e + Ki .* xi + Kd .* Nf .* (e - xf);
    V = min(max(u, -P.Vmax), P.Vmax);
    dx = [ (P.Km * i - P.bm * w) / P.Jm, ...
           (V - P.Rm * i - P.Km * w) / P.Lm, ...
           e, ...
           Nf .* (e - xf), ...
           tt * abs(e) ];
end
