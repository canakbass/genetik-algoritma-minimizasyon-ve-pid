% =========================================================================
%  GENETIK ALGORITMA ILE PID PARAMETRE OPTIMIZASYONU (SIMULINK)
% =========================================================================
%  Harettin Can Akbas - 232801068
%
%  Sistem : DC motor hiz kontrolu, motor gerilimi +-24 V ile sinirli
%           (motor parametreleri: University of Michigan, Control Tutorials
%           for MATLAB & Simulink, "DC Motor Speed: System Modeling")
%  Aranan : PID kazanclari Kp, Ki, Kd
%  Maliyet: ITAE = integral_0^T  t * |e(t)| dt     (e = referans - hiz)
%  Uygunluk: F = 1 / (1 + ITAE)                   (ilk odevdeki formulun aynisi)
%
%  Genetik algoritma ilk odevdeki (ga_ornek.m) ile ayni:
%    ikili kodlama, rulet tekerlegi, tek noktali caprazlama, bit cevirme,
%    elitizm ve ayni rastgele sayi ureteci (rasgele.m).
%  Fark: kromozom 3 kazanci tasir (her biri 10 bit, toplam 30 bit) ve her
%  bireyin maliyeti bir SIMULINK simulasyonu ile olculur.
%
%  Neden Simulink?  Gerilim sinirlamasi (doygunluk) dogrusal olmayan bir
%  etkidir. Dogrusal modele gore yapilan klasik ayar bunu hesaba katmaz;
%  GA ise her adayi sinirlamanin oldugu gercek modelde dener.
%
%  Calistirma: >> ga_pid
%  Simulink yoksa (or. GNU Octave) ayni sistem pid_kod_sim.m ile simule edilir.
% =========================================================================

clear; clc; close all;

%% ---------------------- 1) PARAMETRELER -------------------------------
% DC motor
P.Jm = 0.01;    % rotor eylemsizligi  [kg m^2]
P.bm = 0.1;     % surtunme katsayisi  [N m s]
P.Km = 0.01;    % motor sabiti        [V/(rad/s)] = [N m/A]
P.Rm = 1;       % sargi direnci       [Ohm]
P.Lm = 0.5;     % sargi enduktansi    [H]
P.Vmax = 24;    % surucunun verebilecegi en buyuk gerilim [V]
P.Nf = 100;     % PID turev filtresi katsayisi
P.T  = 3;       % simulasyon suresi [s]
P.dt = 1e-3;    % sabit adim (ode4) [s]
P.model = 'dc_motor_pid';

% Simulink var mi?  (MATLAB + Simulink ise true)
P.simulink = ~exist('OCTAVE_VERSION', 'builtin') && ~isempty(ver('simulink'));

% Genetik algoritma
N   = 20;                       % populasyon buyuklugu
B   = 10;                       % kazanc basina bit sayisi
L   = 3 * B;                    % kromozom uzunlugu (30 bit)
Pc  = 0.8;                      % caprazlama olasiligi
Pm  = 0.05;                     % mutasyon olasiligi (bit basina)
G   = 30;                       % maksimum nesil sayisi
tohum = 232801068;              % rastgele sayi tohumu (ogrenci numaram)
aralik = [200 100 20];          % Kp in [0,200], Ki in [0,100], Kd in [0,20]
agirlik = 2.^(B-1:-1:0);        % [512 256 ... 2 1]

% Kod cozme: her 10 bitlik parca 0..1023 arasi bir tamsayi -> [0, ust sinir]
coz = @(pop) [pop(:, 1:B)       * agirlik', ...
              pop(:, B+1:2*B)   * agirlik', ...
              pop(:, 2*B+1:3*B) * agirlik'] / (2^B - 1) .* repmat(aralik, size(pop,1), 1);

if P.simulink
    if ~exist([P.model '.slx'], 'file')
        pid_model_olustur(P);
    end
    load_system(P.model);
    open_system(P.model);
    set_param(P.model, 'FastRestart', 'on');   % her simulasyonda yeniden derleme yapma
    fprintf('Degerlendirme: SIMULINK modeli (%s.slx)\n\n', P.model);
else
    fprintf('Degerlendirme: kodla simulasyon (pid_kod_sim.m) - Simulink bulunamadi\n\n');
end

%% ------------------ 2) BASLANGIC POPULASYONU --------------------------
pop = zeros(N, L);
for i = 1:N
    for j = 1:L
        [r, tohum] = rasgele(tohum);
        pop(i, j) = (r < 0.5);
    end
end
K = coz(pop);
[J, t, W] = pid_degerlendir(K, P);     % her birey icin bir simulasyon

%% ------------------ grafik penceresi ----------------------------------
gecmis_J  = zeros(G+1, 1);  gecmis_ort = zeros(G+1, 1);  gecmis_K = zeros(G+1, 3);
sekil = figure('Name', 'GA ile PID ayari', 'Position', [80 120 1150 470]);
try, theme(sekil, 'light'); catch, end     % MATLAB karanlik temadaysa grafikler acik kalsin
ax1 = subplot(1, 2, 1); hold(ax1, 'on'); grid(ax1, 'on');
plot(ax1, [0 P.T], [1 1], 'k--');
xlabel(ax1, 'Zaman [s]'); ylabel(ax1, 'Hiz [rad/s]');
title(ax1, 'Her neslin en iyi bireyinin basamak cevabi');
axis(ax1, [0 P.T 0 1.3]);
ax2 = subplot(1, 2, 2); grid(ax2, 'on');
renk1 = [0.75 0.80 0.88];  renk2 = [0.12 0.54 0.52];   % acik -> koyu

fprintf(' Nesil     Kp        Ki        Kd       En iyi ITAE   Ortalama ITAE\n');

%% ----------------------- 3) ANA DONGU ---------------------------------
for nesil = 0:G

    % --- 3a) en iyi bireyi bul, kaydet, ciz ---
    [J_min, i_en_iyi] = min(J);
    en_iyi_birey = pop(i_en_iyi, :);
    w_en_iyi     = W(:, i_en_iyi);
    gecmis_J(nesil+1)   = J_min;
    gecmis_ort(nesil+1) = mean(J);
    gecmis_K(nesil+1,:) = K(i_en_iyi, :);
    fprintf('  %2d    %7.2f   %7.2f   %7.3f    %10.5f    %10.5f\n', nesil, ...
        K(i_en_iyi,1), K(i_en_iyi,2), K(i_en_iyi,3), J_min, mean(J));

    if nesil == 0      % baslangic populasyonunun tamami: nereden basladigimiz
        plot(ax1, t, W, 'Color', [0.86 0.86 0.86], 'LineWidth', 0.5);
    end
    oran = nesil / G;
    plot(ax1, t, w_en_iyi, 'Color', (1-oran)*renk1 + oran*renk2, 'LineWidth', 1 + oran);
    semilogy(ax2, 0:nesil, gecmis_ort(1:nesil+1), 'o-', 0:nesil, gecmis_J(1:nesil+1), 's-', 'LineWidth', 1.5);
    grid(ax2, 'on'); xlim(ax2, [0 G]);
    xlabel(ax2, 'Nesil'); ylabel(ax2, 'ITAE (log olcek)');
    legend(ax2, 'Ortalama ITAE', 'En iyi ITAE');
    title(ax2, sprintf('Nesil %d:  Kp = %.1f  Ki = %.1f  Kd = %.2f', nesil, ...
        K(i_en_iyi,1), K(i_en_iyi,2), K(i_en_iyi,3)));
    drawnow;

    % --- 3b) durdurma kriteri ---
    if nesil == G
        break;
    end

    % --- 3c) SECIM: rulet tekerlegi ---
    F   = 1 ./ (1 + J);
    kum = cumsum(F / sum(F));
    secilen = zeros(N, L);
    for k = 1:N
        [r, tohum] = rasgele(tohum);
        idx = find(r <= kum, 1, 'first');
        if isempty(idx), idx = N; end
        secilen(k, :) = pop(idx, :);
    end

    % --- 3d) CAPRAZLAMA: tek noktali ---
    cocuk = secilen;
    for k = 1:2:N
        [r, tohum] = rasgele(tohum);
        if r < Pc
            [r2, tohum] = rasgele(tohum);
            nokta = 1 + floor(r2 * (L-1));
            a = secilen(k, :);  b = secilen(k+1, :);
            cocuk(k,   :) = [a(1:nokta), b(nokta+1:L)];
            cocuk(k+1, :) = [b(1:nokta), a(nokta+1:L)];
        end
    end

    % --- 3e) MUTASYON: bit cevirme ---
    for i = 1:N
        for j = 1:L
            [r, tohum] = rasgele(tohum);
            if r < Pm
                cocuk(i, j) = 1 - cocuk(i, j);
            end
        end
    end

    % --- 3f) cocuklari degerlendir (her biri bir simulasyon) ---
    K_cocuk = coz(cocuk);
    [J_cocuk, ~, W_cocuk] = pid_degerlendir(K_cocuk, P);

    % --- 3g) ELITIZM: en kotu cocuk yerine onceki neslin en iyisi ---
    [~, i_en_kotu] = max(J_cocuk);
    cocuk(i_en_kotu, :)   = en_iyi_birey;
    J_cocuk(i_en_kotu)    = J_min;          % zaten biliniyor, tekrar simule etme
    W_cocuk(:, i_en_kotu) = w_en_iyi;

    % --- 3h) yeni nesil ---
    pop = cocuk;  K = coz(pop);  J = J_cocuk;  W = W_cocuk;
end

if P.simulink
    set_param(P.model, 'FastRestart', 'off');
end
K_ga = gecmis_K(end, :);
fprintf('\nSONUC (GA): Kp = %.3f, Ki = %.3f, Kd = %.4f, ITAE = %.5f\n', ...
    K_ga(1), K_ga(2), K_ga(3), gecmis_J(end));

%% ------------------ 4) KARSILASTIRMA ----------------------------------
% Dogrusal (gerilim siniri olmayan) modele gore yapilmis klasik ayar:
% Control Tutorials'in DC motor hiz ornegindeki PID kazanclari.
adlar = {'GA (bu calisma)', 'Dogrusal tasarim (Kp=100, Ki=200, Kd=10)'};
Kref  = [K_ga, P.Nf;  100, 200, 10, P.Nf];

% MATLAB'in pidtune fonksiyonu varsa onun ayari da eklenir (dogrusal modele gore)
if ~exist('OCTAVE_VERSION', 'builtin') && ~isempty(ver('control'))
    sis = tf(P.Km, [P.Jm*P.Lm, P.Jm*P.Rm + P.bm*P.Lm, P.bm*P.Rm + P.Km^2]);
    C = pidtune(sis, 'PIDF');
    adlar{end+1} = 'pidtune (dogrusal model)';
    if C.Tf > 0, Nt = 1 / C.Tf; else, Nt = P.Nf; end
    Kref(end+1, :) = [C.Kp, C.Ki, C.Kd, Nt];
end

[Jref, t, Wref, Uref] = pid_degerlendir(Kref, P);

% Ayni dogrusal ayarin "kagit uzerindeki" davranisi (gerilim siniri yok)
P_sinirsiz = P;  P_sinirsiz.Vmax = 1e6;
[~, ~, W_kagit] = pid_degerlendir(Kref(2, :), P_sinirsiz);

fprintf('\n%-44s %8s %8s %8s   %7s  %10s   %8s\n', 'Ayar', 'Kp', 'Ki', 'Kd', 'Asim', 'Yerlesme', 'ITAE');
for k = 1:numel(adlar)
    w = Wref(:, k);
    asim = 100 * max(0, max(w) - 1);
    disi = find(abs(w - 1) > 0.02);              % %2 bandinin disi
    if isempty(disi), ts = 0; else, ts = t(min(disi(end) + 1, numel(t))); end
    fprintf('%-44s %8.2f %8.2f %8.3f   %%%5.1f  %8.2f s   %8.5f\n', adlar{k}, ...
        Kref(k,1), Kref(k,2), Kref(k,3), asim, ts, Jref(k));
end

sekil2 = figure('Name', 'Karsilastirma', 'Position', [120 80 900 620]);
try, theme(sekil2, 'light'); catch, end
renkler = [0.12 0.54 0.52; 0.89 0.34 0.18; 0.42 0.48 0.59];
subplot(2, 1, 1); hold on; grid on;
for k = 1:numel(adlar)
    plot(t, Wref(:, k), 'Color', renkler(k,:), 'LineWidth', 2);
end
plot(t, W_kagit, '--', 'Color', [0.89 0.34 0.18], 'LineWidth', 1);
plot([0 P.T], [1 1], 'k:');
ylabel('Hiz [rad/s]'); title('Basamak cevabi (motor gerilimi +-24 V ile sinirli)');
legend([adlar, {'Dogrusal tasarim, siniri yok sayarsak (kagit uzerinde)'}], 'Location', 'southeast');
axis([0 P.T 0 1.35]);
subplot(2, 1, 2); hold on; grid on;
for k = 1:numel(adlar)
    plot(t, Uref(:, k), 'Color', renkler(k,:), 'LineWidth', 1.5);
end
xlabel('Zaman [s]'); ylabel('Motor gerilimi [V]');
title('Kontrol sinyali (doygunluk: +-24 V)');
axis([0 P.T -26 26]);
