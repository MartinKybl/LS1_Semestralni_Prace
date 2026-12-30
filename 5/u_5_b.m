%% Úkol 5b: Návrh PI regulátoru metodou GMK (kompenzace pólu, čistý MATLAB)
clearvars; close all; clc;

% Načtení identifikovaného P2D modelu z úkolu 5a
load('modely_5a.mat', 'num_2', 'den_2', 'Q10', 'Q20', 'T10_mer');
K = num_2(1);
T_poles = sort(-1 ./ roots(den_2), 'descend'); % T1 >= T2
T1 = T_poles(1);
T2 = T_poles(2);
a1 = 1 / T1;
a2 = 1 / T2;
Ti_krit = (T1 * T2) / (T1 + T2); % těžiště asymptot sigma_a = 0

fprintf('Model P2D: K = %.4f °C/%%, T1 = %.2f s, T2 = %.2f s\n', K, T1, T2);
fprintf('Kritická časová konstanta integrace: Ti_krit = %.2f s\n\n', Ti_krit);

%% 1. Analytický návrh PI regulátoru (Ti = T1, překmit <= 20 %)
Mp_cil = 20;   % cílový překmit [%] (pro rezervu pod 20 % lze dát např. 18)

zeta = -log(Mp_cil / 100) / sqrt(pi^2 + log(Mp_cil / 100)^2);
wn   = 1 / (2 * zeta * T2);
wd   = wn * sqrt(1 - zeta^2);

Ti = T1;                   % kompenzace pólu soustavy (nula -1/Ti = -1/T1)
Kp = (wn^2 * T1 * T2) / K;
Ki = Kp / Ti;
s_zvolene = [-zeta*wn + 1j*wd, -zeta*wn - 1j*wd];

%% 2. Výpočet indexů stability (gm, pm, sm)
w = logspace(-5, 0, 4000);
s = 1j * w;
L = Kp * (1 + 1 ./ (Ti * s)) .* (K ./ ((T1*s + 1) .* (T2*s + 1)));

denom_k = T1 * T2 - Ti * (T1 + T2);
if denom_k <= 0
    gm = Inf;
else
    gm = (Ti * (T1 + T2)) / (K * denom_k * Kp);
end

mag = abs(L);
ph_deg = -90 + atand(w * Ti) - atand(w * T1) - atand(w * T2);
idx_wc = find(mag(1:end-1) >= 1 & mag(2:end) < 1, 1, 'first');
frac = (1 - mag(idx_wc)) / (mag(idx_wc+1) - mag(idx_wc));
wc = w(idx_wc) + frac * (w(idx_wc+1) - w(idx_wc));
pm = 180 + ph_deg(idx_wc) + frac * (ph_deg(idx_wc+1) - ph_deg(idx_wc));

sm = min(abs(1 + L));

%% 3. Skoková odezva a ukazatele kvality
t = (0:1:1000)';
phi = acos(zeta);
y  = 1 - (exp(-zeta * wn * t) / sqrt(1 - zeta^2)) .* sin(wd * t + phi);
dy = (wn / sqrt(1 - zeta^2)) * exp(-zeta * wn * t) .* sin(wd * t);
u  = Kp * (1 - y) + (T2 / K) * dy + (1 / K) * y;

[y_max, idx_tp] = max(y);
Mp = max(0, (y_max - 1) * 100);
tp = t(idx_tp);
tr = t(find(y >= 0.9, 1, 'first')) - t(find(y >= 0.1, 1, 'first'));
idx_out = find(abs(y - 1) > 0.02, 1, 'last');
if isempty(idx_out)
    ts = 0;
elseif idx_out == numel(t)
    ts = Inf;
else
    ts = t(idx_out + 1);
end
umax = max(abs(u));

%% Výpis výsledků
fprintf('--- Navržený PI regulátor (GMK, kompenzace pólu Ti = T1) ---\n');
fprintf('Kp = %.4f %%/°C, Ti = %.2f s, Ki = %.5f %%/(°C·s)\n', Kp, Ti, Ki);
fprintf('Zvolené póly: %.5f ± %.5fi s^-1 (zeta = %.3f, wn = %.5f rad/s)\n', ...
    real(s_zvolene(1)), abs(imag(s_zvolene(1))), zeta, wn);
fprintf('\n--- Indexy bezpečnosti ve stabilitě ---\n');
fprintf('gm = %.2f (Inf = neomezená), pm = %.2f° (wc = %.5f rad/s), sm = %.3f\n', gm, pm, wc, sm);
fprintf('\n--- Parametry odezvy (pásmo ±2 %%) ---\n');
fprintf('Mp = %.2f %% (tp = %.1f s), tr(10–90%%) = %.1f s, ts(2%%) = %.1f s\n', Mp, tp, tr, ts);
fprintf('Max. akční zásah max(|dQ1|/dw) = %.2f %%/°C (ustáleně %.2f %%/°C)\n', umax, 1/K);

save('pi_5b.mat', 'Kp', 'Ti', 'Ki', 'zeta', 'wn', 'gm', 'pm', 'sm', 'wc', ...
    'Mp', 'tp', 'tr', 'ts', 'umax', 'K', 'T1', 'T2', 'Q10', 'Q20', 'T10_mer');

%% Graf 1: GMK (pro diskusi umístění nuly PI regulátoru)
Ti_cases = [30, T1, 150];
titles_cases = { ...
    '', ...
    sprintf('', T1), ...
    ''};
k_vec = logspace(-7, -2.5, 2000);

fig1 = figure(1);
clf(fig1);
theme(fig1, 'light'); set(fig1, 'Color', 'w', 'Position', [100, 100, 1220, 400]);

for idx = 1:3
    Ti_c = Ti_cases(idx);
    z0_c = 1 / Ti_c;
    r_pts = zeros(3, numel(k_vec));
    for m = 1:numel(k_vec)
        kk = k_vec(m);
        r_pts(:, m) = roots([1, (a1 + a2), (a1*a2 + kk), kk * z0_c]);
    end

    subplot(1, 3, idx);
    plot(real(r_pts(:)), imag(r_pts(:)), '.', 'Color', [0 0.447 0.741], ...
        'MarkerSize', 3); hold on;
    plot([0, -a1, -a2], [0, 0, 0], 'rx', 'MarkerSize', 9, 'LineWidth', 1.8);
    plot(-z0_c, 0, 'go', 'MarkerSize', 8, 'LineWidth', 1.8);
    sigma_a = (z0_c - (a1 + a2)) / 2;
    xline(sigma_a, 'm-.', 'LineWidth', 1);
    xline(0, 'k--', 'LineWidth', 0.8);
    yline(0, 'k:', 'LineWidth', 0.7);

    if idx == 2
        r_ray = 0.032;
        plot([0, -r_ray*zeta], [0,  r_ray*sqrt(1 - zeta^2)], 'k--', 'LineWidth', 1);
        plot([0, -r_ray*zeta], [0, -r_ray*sqrt(1 - zeta^2)], 'k--', 'LineWidth', 1);
        plot(real(s_zvolene), imag(s_zvolene), 'kp', 'MarkerSize', 10, ...
            'MarkerFaceColor', 'y');
    end

    xlim([-0.038, 0.014]); ylim([-0.028, 0.028]);
    grid on; title(titles_cases{idx});
    xlabel('Re(s) [s^{-1}]'); ylabel('Im(s) [s^{-1}]');
end
sgtitle('Vliv umístění nuly PI regulátoru na tvar GMK');
%% Graf 2: Skoková odezva uzavřené smyčky
fig2 = figure(2);
theme(fig2, 'light'); set(fig2, 'Color', 'w');
plot(t, y, 'b', 'LineWidth', 2, 'DisplayName', ...
    sprintf('Odezva \\Delta T_1 / \\Delta w (M_p = %.1f %%, t_s = %.0f s)', Mp, ts)); hold on;
yline(1.0, 'k-', 'LineWidth', 0.8, 'HandleVisibility', 'off');
yline(1 + Mp_cil/100, 'r--', 'LineWidth', 1, ...
    'DisplayName', sprintf('Limit překmitu %d %%', Mp_cil));
yline(1.02, 'Color', [0.5 0.5 0.5], 'LineStyle', ':', 'HandleVisibility', 'off');
yline(0.98, 'Color', [0.5 0.5 0.5], 'LineStyle', ':', 'HandleVisibility', 'off');
plot(tp, y_max, 'ro', 'MarkerSize', 6, 'LineWidth', 1.5, 'HandleVisibility', 'off');
xlabel('Čas [s]'); ylabel('Výstup \Delta T_1 / \Delta w [-]');
title(sprintf('Jednotková skoková odezva (K_p = %.2f, T_i = %.2f s)', Kp, Ti));
legend('Location', 'best'); grid on; xlim([0 1000]);