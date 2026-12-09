% =========================================================================
%  GENETIK ALGORITMA ILE TEK DEGISKENLI FONKSIYON MINIMIZASYONU
% =========================================================================
%  Optimizasyon Final Odevi - Harettin Can Akbas - 232801068
%
%  Problem:   min  f(x) = (x-25)^2/20 + 10*(1 - cos(2*pi*(x-25)/8))
%             x tamsayi, 0 <= x <= 31
%  Ozellik:   COK TEPELI (cok vadili) fonksiyon. Yerel minimumlar:
%             x = 1, 9, 17, 25, 31.  Global minimum: x* = 25, f(x*) = 0
%             (sonucu kontrol edebilmek icin cevabi bilinen bir problem;
%             gradyan/yerel arama yontemleri yanlis vadiye takilabilir)
%
%  Kullanilan GA bilesenleri:
%    Kodlama     : 5 bitlik ikili (binary) kromozom   (2^5 = 32 deger: 0..31)
%    Uygunluk    : F(x) = 1 / (1 + f(x))   (f kuculdukce F buyur)
%    Secim       : Rulet tekerlegi (uygunlukla orantili secim)
%    Caprazlama  : Tek noktali caprazlama, olasilik Pc
%    Mutasyon    : Bit cevirme (0->1, 1->0), her bit icin olasilik Pm
%    Elitizm     : Onceki neslin en iyisi yeni neslin en kotusunun yerine
%    Durdurma    : Maksimum nesil sayisina ulasinca
%
%  Calistirma: Bu dosya ile rasgele.m ayni klasorde olmali.
%              MATLAB veya GNU Octave'da  >> ga_ornek
% =========================================================================

clear; clc; close all;

%% ---------------------- 1) PARAMETRELER -------------------------------
f   = @(x) (x - 25).^2 / 20 + 10 * (1 - cos(2*pi*(x - 25) / 8));  % amac fonksiyonu
N   = 6;                        % populasyon buyuklugu (birey sayisi)
L   = 5;                        % kromozom uzunlugu (bit sayisi)
Pc  = 0.8;                      % caprazlama olasiligi
Pm  = 0.05;                     % mutasyon olasiligi (bit basina)
G   = 30;                       % maksimum nesil sayisi (durdurma kriteri)
tohum = 232801068;              % rastgele sayi tohumu (ogrenci numaram)
agirlik = 2.^(L-1:-1:0);        % [16 8 4 2 1]: ikiliden onluga cevirme

DETAY  = true;                  % true: 1. ureme adimini adim adim yazdir
ANIMASYON = true;               % true: populasyonun hareketini ciz

% Nesillere gore kayit (nesil 0 = baslangic populasyonu)
en_iyi_f  = zeros(G+1, 1);      % her neslin en iyi (en kucuk) f degeri
ort_f     = zeros(G+1, 1);      % her neslin ortalama f degeri
en_iyi_x  = zeros(G+1, 1);      % her neslin en iyi bireyinin x degeri
tum_x     = zeros(G+1, N);      % her neslin tum bireyleri (grafik icin)

%% ------------------ 2) BASLANGIC POPULASYONU --------------------------
% Her bit icin bir rastgele sayi cekilir: r < 0.5 ise bit = 1, degilse 0.
pop = zeros(N, L);
for i = 1:N
    for j = 1:L
        [r, tohum] = rasgele(tohum);
        pop(i, j) = (r < 0.5);
    end
end

%% ----------------------- 3) ANA DONGU ---------------------------------
for nesil = 0:G

    % --- 3a) Kod cozme (decode) ve degerlendirme ---
    x   = pop * agirlik';               % ikili -> onluk  (N x 1)
    fx  = f(x);                         % amac fonksiyonu degerleri
    F   = 1 ./ (1 + fx);                % uygunluk (fitness) degerleri

    [f_min, i_en_iyi] = min(fx);        % bu neslin en iyi bireyi
    en_iyi_birey = pop(i_en_iyi, :);    % elitizm icin sakla

    en_iyi_f(nesil+1) = f_min;
    ort_f(nesil+1)    = mean(fx);
    en_iyi_x(nesil+1) = x(i_en_iyi);
    tum_x(nesil+1, :) = x';

    if DETAY && nesil == 0
        fprintf('==================== NESIL 0 (BASLANGIC) ====================\n');
        fprintf(' Birey  Kromozom   x      f(x)     F=1/(1+f)   p=F/sum(F)  Kumulatif\n');
    end

    % --- 3b) Durdurma kriteri: son nesil degerlendirildiyse dur ---
    if nesil == G
        break;
    end

    % --- 3c) SECIM: Rulet tekerlegi ---
    % Her bireyin secilme olasiligi uygunluguyla orantilidir.
    p   = F / sum(F);                   % secilme olasiliklari (toplam 1)
    kum = cumsum(p);                    % kumulatif olasiliklar

    if DETAY && nesil == 0
        for i = 1:N
            fprintf('  %d     %s    %2d   %7.2f    %8.4f    %8.4f    %8.4f\n', ...
                i, sprintf('%d', pop(i,:)), x(i), fx(i), F(i), p(i), kum(i));
        end
        fprintf(' Ortalama f = %.2f   En iyi: x = %d, f = %.2f\n\n', ...
            mean(fx), x(i_en_iyi), f_min);
        fprintf('---------- SECIM (rulet tekerlegi) ----------\n');
    end

    secilen = zeros(N, L);
    for k = 1:N
        [r, tohum] = rasgele(tohum);
        idx = find(r <= kum, 1, 'first');   % r'nin dustugu dilim
        if isempty(idx), idx = N; end       % yuvarlama hatasina karsi
        secilen(k, :) = pop(idx, :);
        if DETAY && nesil == 0
            fprintf('  r = %.4f  ->  birey %d secildi  (%s, x = %d)\n', ...
                r, idx, sprintf('%d', pop(idx,:)), x(idx));
        end
    end

    % --- 3d) CAPRAZLAMA: Tek noktali ---
    % Secilenler (1,2), (3,4), (5,6) seklinde ciftlenir. Her cift icin
    % r < Pc ise rastgele bir kesme noktasindan sonraki bitler takas edilir.
    if DETAY && nesil == 0
        fprintf('\n---------- CAPRAZLAMA (Pc = %.2f) ----------\n', Pc);
    end
    cocuk = secilen;
    for k = 1:2:N
        [r, tohum] = rasgele(tohum);
        if r < Pc
            [r2, tohum] = rasgele(tohum);
            nokta = 1 + floor(r2 * (L-1));  % kesme noktasi: 1..L-1
            a = secilen(k, :);
            b = secilen(k+1, :);
            cocuk(k,   :) = [a(1:nokta), b(nokta+1:L)];
            cocuk(k+1, :) = [b(1:nokta), a(nokta+1:L)];
            if DETAY && nesil == 0
                fprintf('  Cift (%d,%d): r = %.4f < Pc -> kesme noktasi %d\n', ...
                    k, k+1, r, nokta);
                fprintf('     %s | %s   ->   %s\n', sprintf('%d', a(1:nokta)), ...
                    sprintf('%d', a(nokta+1:L)), sprintf('%d', cocuk(k,:)));
                fprintf('     %s | %s   ->   %s\n', sprintf('%d', b(1:nokta)), ...
                    sprintf('%d', b(nokta+1:L)), sprintf('%d', cocuk(k+1,:)));
            end
        else
            if DETAY && nesil == 0
                fprintf('  Cift (%d,%d): r = %.4f >= Pc -> caprazlama yok\n', ...
                    k, k+1, r);
            end
        end
    end

    % --- 3e) MUTASYON: Bit cevirme ---
    % Her bit icin r < Pm ise o bit tersine cevrilir.
    if DETAY && nesil == 0
        fprintf('\n---------- MUTASYON (Pm = %.2f) ----------\n', Pm);
    end
    for i = 1:N
        for j = 1:L
            [r, tohum] = rasgele(tohum);
            if r < Pm
                eski = cocuk(i, :);
                cocuk(i, j) = 1 - cocuk(i, j);
                if DETAY && nesil == 0
                    fprintf('  Birey %d, bit %d: r = %.4f < Pm -> %s => %s\n', ...
                        i, j, r, sprintf('%d', eski), sprintf('%d', cocuk(i,:)));
                end
            end
        end
    end

    % --- 3f) ELITIZM ---
    % Eski neslin en iyisi, yeni neslin en kotusunun yerine konur.
    % Boylece bulunan en iyi cozum asla kaybolmaz.
    f_cocuk = f(cocuk * agirlik');
    [~, i_en_kotu] = max(f_cocuk);
    cocuk(i_en_kotu, :) = en_iyi_birey;
    if DETAY && nesil == 0
        fprintf('\n---------- ELITIZM ----------\n');
        fprintf('  Yeni neslin en kotusu (birey %d) yerine eski en iyi %s konuldu\n', ...
            i_en_kotu, sprintf('%d', en_iyi_birey));
    end

    % --- 3g) Yeni nesil ---
    pop = cocuk;

    if DETAY && nesil == 0
        xy = pop * agirlik';
        fprintf('\n==================== NESIL 1 ====================\n');
        for i = 1:N
            fprintf('  %d     %s    %2d   %7.2f\n', i, sprintf('%d', pop(i,:)), ...
                xy(i), f(xy(i)));
        end
        fprintf(' Ortalama f = %.2f\n\n', mean(f(xy)));
        fprintf('=========== NESILLERE GORE OZET ===========\n');
        fprintf(' Nesil   En iyi x   En iyi f   Ortalama f   Populasyon (x)\n');
    end
end

%% ----------------------- 4) SONUCLAR ----------------------------------
for g = 0:G
    fprintf('  %2d       %2d       %6.2f      %6.2f     %s\n', g, ...
        en_iyi_x(g+1), en_iyi_f(g+1), ort_f(g+1), mat2str(tum_x(g+1, :)));
end

[f_son, i_son] = min(en_iyi_f);
ilk_nesil = find(en_iyi_f == f_son, 1, 'first') - 1;
fprintf('\nSONUC: x = %d (%s), f(x) = %.2f   [ilk bulundugu nesil: %d]\n', ...
    en_iyi_x(i_son), sprintf('%d', bitget(en_iyi_x(i_son), L:-1:1)), ...
    f_son, ilk_nesil);
fprintf('Gercek (global) minimum: x = 25, f = 0\n');

%% ----------------------- 5) GRAFIKLER ---------------------------------
% Grafik 1: Yakinsama egrisi
figure(1);
plot(0:G, ort_f, 'o-', 'LineWidth', 1.5); hold on;
plot(0:G, en_iyi_f, 's-', 'LineWidth', 1.5);
xlabel('Nesil'); ylabel('f(x)');
title('Yakinsama: nesillere gore en iyi ve ortalama f');
legend('Ortalama f', 'En iyi f'); grid on;

% Grafik 2: Populasyonun fonksiyon uzerindeki hareketi
if ANIMASYON
    figure(2);
    xs = 0:0.1:31;              % egriyi duzgun cizmek icin ince izgara
    for g = 0:G
        clf;
        plot(xs, f(xs), 'k-', 'LineWidth', 1); hold on;
        plot(25, 0, 'gp', 'MarkerSize', 16, 'MarkerFaceColor', 'g');
        xg = tum_x(g+1, :);
        plot(xg, f(xg), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
        % ayni noktada birden fazla birey varsa sayisini yaz
        degerler = unique(xg);
        for v = degerler
            adet = sum(xg == v);
            if adet > 1
                text(v + 0.6, f(v) + 2, sprintf('x%d', adet));
            end
        end
        xlabel('x'); ylabel('f(x)'); axis([0 31 -2 45]); grid on;
        title(sprintf('Nesil %d  |  en iyi x = %d, f = %.2f', ...
            g, en_iyi_x(g+1), en_iyi_f(g+1)));
        drawnow; pause(0.6);
    end
end
