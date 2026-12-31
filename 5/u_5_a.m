%% definice konstant
T_poc = 23 + 273.15;
m = 0.004; %hmotnost
c_p = 500; %tep. kapacita.
T_ok = 23 + 273.15; %musi byt v kelvinech

A = 7e-4; %plocha
A_int = 12e-4-A; %interakční plocha

U = 10; %koeficient přestupu do okolí
sigma = 5.670374e-8; %stefan-boltzmanova konstanta
epsilon = 0.5; %emisivita 

alfa = 0.01; %skalovani inzenyrskych jednotek z procent na Watty dodavaneho vykonu
alfa2 = 0.0075; %druhe topeni ma mensi vykon 0.75W !

%% nastaveni pracovniho bodu a skoku (shodne s bloky Step v Simulinku)
Q10 = 60;          % pracovní bod 1. topení [%]
Q20 = 80;          % pracovní bod 2. topení [%]
dQ1 = -20;         % velikost skoku výkonu Q1 v okolí prac. bodu [%] (dolů: 60 -> 40 -> 60 %)

Q1_skok = min(max(Q10 + dQ1, 0), 100);
dQ1 = Q1_skok - Q10;

N = 2100;          % celková doba měření [s] (= StopTime v Simulinku)
t_skok = 900;      % čas skoku z Q10 na Q10 + dQ1 [s] (blok Step)
t_navrat = 1500;   % čas návratu zpět na Q10 [s] (blok Step3)

%% Spuštění simulace pro pozdější porovnání
% Využívá bloky Step / Step1 / Step2 / Step3 přímo v mat_model_2_telesa.slx
out = sim('mat_model_2_telesa_1.slx', 'StopTime', num2str(N));

%% graficke zpracovani (kontrola simulace pred spustenim HW)
close all;
figure(1);
hold on;
plot(out.T_out_1.Time, out.T_out_1.Data, 'r', 'LineWidth', 2);
plot(out.Q_in_out_1.Time, out.Q_in_out_1.Data, 'b', 'LineWidth', 2);
ax = gca;
ax.FontSize = 20;
xlim([0 N]);
ylim([0 105]);
xlabel('Čas [s]'); ylabel('Výkon [%], Teplota [°C]');
legend('Teplota T_1 [°C]', 'Výkon Q_1 [%]', 'Location', 'best');
grid on;

%% Inicializace hardwaru
tclab;

figure(1);

% Nastavení obou topení na 0
h1(0);
h2(0);

% Vytvoření polí
t1s = [];
t2s = [];
h1s = [];
h2s = [];
cas = [];

try
    t_start = tic;
    t_prev = 0;

    for i = 1:N
        t_akt = toc(t_start);
        dt = t_akt - t_prev;
        t_prev = t_akt;

        % Čtení teplot
        t1 = T1C();
        t2 = T2C();

        % Otevřená smyčka: ustálení v pracovním bodě + skok dolů + návrat
        if t_akt < t_skok
            ht1 = Q10;
        elseif t_akt < t_navrat
            ht1 = Q1_skok;
        else
            ht1 = Q10;
        end
        ht2 = Q20;

        h1(ht1);
        h2(ht2);

        % Ukládání dat
        t1s = [t1s, t1];
        t2s = [t2s, t2];
        h1s = [h1s, ht1];
        h2s = [h2s, ht2];
        cas = [cas, t_akt];

        % Vykreslování průběžného stavu
        clf;
        subplot(2,1,1);
        plot(cas, t1s, 'r.', 'MarkerSize', 10); hold on;
        xline(t_skok, 'k--');
        xline(t_navrat, 'k--');
        ylabel('Teplota [°C]'); title('Průběh experimentu (5a)');
        grid on;

        subplot(2,1,2);
        plot(cas, h1s, 'b-', 'LineWidth', 2);
        ylabel('Výkon topení Q_1 [%]'); xlabel('Čas [s]');
        ylim([0 105]);
        grid on;
        drawnow;

        pause(max(0, i - toc(t_start))); % zajištění kroku cca 1 sekunda
    end
catch ME
    h1(0);
    h2(0);
    rethrow(ME);
end

% Bezpečnostní vypnutí
disp('Konec a vypnutí');
h1(0);
h2(0);

% Uložení naměřených dat
save('mereni_5a.mat', 'cas', 't1s', 't2s', 'h1s', 'h2s', 'Q10', 'Q20', ...
    'dQ1', 'Q1_skok', 't_skok', 't_navrat', 'N', 'out');

%% Finální porovnání (Zadání 5a - celý průběh)
fig = figure(2);
theme(fig, 'light'); % přepne motiv
set(fig, 'Color', 'w'); % čistě bílé pozadí
plot(cas, t1s, 'r', 'LineWidth', 2, 'DisplayName', 'Reálný T_1 [°C]'); hold on;
plot(cas, h1s, 'b', 'LineWidth', 2, 'DisplayName', 'Reálný Q_1 [%]');
plot(out.T_out_1.Time, out.T_out_1.Data, '--r', 'LineWidth', 2, 'DisplayName', 'Simulace T_1 [°C]');
plot(out.Q_in_out_1.Time, out.Q_in_out_1.Data, '--b', 'LineWidth', 2, 'DisplayName', 'Simulace Q_1 [%]');
xlabel('Čas [s]'); ylabel('Výkon [%], Teplota [°C]');
ylim([0 105]);
xlim([0 N]);
legend;
grid on;

%% Identifikace přesnějšího modelu – 2. řád + dopravní zpoždění (SIT)
% Načte jen naměřená data (BEZ starého 'out', aby se nepřepsala nová simulace!)
load('mereni_5a.mat', 'cas', 't1s', 't2s', 'h1s', 'h2s', ...
    'Q10', 'Q20', 'dQ1', 'Q1_skok', 't_skok', 't_navrat', 'N');

% Definice konstant pro Simulink
T_poc = 23 + 273.15;
m = 0.004;
c_p = 500;
T_ok = 23 + 273.15;
A = 7e-4;
A_int = 12e-4 - A;
U = 10;
sigma = 5.670374e-8;
epsilon = 0.5;
alfa = 0.01;
alfa2 = 0.0075;

% Spuštění simulace přímo z nového souboru až PO načtení dat
model_name = 'mat_model_2_telesa_1';
fprintf('Použitý model: %s\n', which([model_name, '.slx']));
out = sim(model_name, 'StopTime', num2str(N));

% Okamžitá kontrola vstupu a rozsahu teplot
q1_min = min(out.Q_in_out_1.Data);
q1_max = max(out.Q_in_out_1.Data);
fprintf('Q1_sim min/max: %.1f / %.1f %%\n', q1_min, q1_max);
fprintf('T1_sim min/max: %.1f / %.1f °C\n', min(out.T_out_1.Data), max(out.T_out_1.Data));
fprintf('T1_mer min/max: %.1f / %.1f °C\n', min(t1s), max(t1s));

if abs(q1_min - Q1_skok) < 0.5 && abs(q1_max - Q10) < 0.5
    save('mereni_5a.mat', 'out', '-append');
    fprintf('OK: Q1_sim odpovídá %.0f / %.0f %%, nový out uložen do mereni_5a.mat.\n', Q1_skok, Q10);
else
    warning('Q1_sim (%.1f / %.1f %%) nesedí s %.0f / %.0f %%! Zkontroluj bloky Step/Step3/Subtract3 v %s.slx a soubor ulož (Ctrl+S).', ...
        q1_min, q1_max, Q1_skok, Q10, model_name);
end

% Výběr okna kolem pracovního bodu (ponecháme 60 s ustáleného stavu před skokem)
t_ident_start = max(t_skok - 60, cas(1));
mask_pb = (cas >= t_ident_start) & (cas < t_skok);

T10_mer = mean(t1s(mask_pb));
Q10_mer = mean(h1s(mask_pb));

% Převzorkování na přesně rovnoměrnou periodu Ts = 1 s
Ts = 1;
cas_u = (ceil(max(t_ident_start, cas(1))):Ts:floor(cas(end)))';
t1_u = interp1(cas, t1s, cas_u, 'linear');
h1_u = interp1(cas, h1s, cas_u, 'previous');

% Ošetření případných duplicitních časů z řešiče Simulinku
[t_sim_u, idx_uniq] = unique(out.T_out_1.Time, 'last');
T1_sim_raw = out.T_out_1.Data(idx_uniq);
T1_sim_u = interp1(t_sim_u, T1_sim_raw, cas_u, 'linear');
T10_sim = mean(T1_sim_u(cas_u < t_skok));

% Převod do přírůstkových souřadnic
du_u = h1_u - Q10_mer;
dy_u = t1_u - T10_mer;

data_id = iddata(dy_u, du_u, Ts);
data_id.InputName = 'Delta Q1';  data_id.InputUnit = '%';
data_id.OutputName = 'Delta T1'; data_id.OutputUnit = '°C';
data_u = iddata([], du_u, Ts);

% Identifikace pomocí System Identification Toolbox (P2D)
opt = procestOptions('Focus', 'simulation');
sys_2 = procest(data_id, 'P2D', opt);

num_2 = sys_2.Kp;
den_2 = conv([sys_2.Tp1, 1], [sys_2.Tp2, 1]);

fprintf('\n--- Model 2. řádu + zpoždění (P2D) ---\n');
fprintf('K = %.4f °C/%%, T1 = %.2f s, T2 = %.2f s, Td = %.2f s\n', ...
    sys_2.Kp, sys_2.Tp1, sys_2.Tp2, sys_2.Td);
fprintf('F_P2D(s) = %.4f / ((%.2f*s + 1)*(%.2f*s + 1)) * exp(-%.2f*s)\n', ...
    sys_2.Kp, sys_2.Tp1, sys_2.Tp2, sys_2.Td);
fprintf('         = %.4f / (%.2f*s^2 + %.2f*s + 1) * exp(-%.2f*s)\n', ...
    sys_2.Kp, den_2(1), den_2(2), sys_2.Td);

% Simulace odezvy P2D a vyhodnocení přesnosti
y_2_id = sim(sys_2, data_u);
y_2 = y_2_id.OutputData;

calc_fit = @(y, yhat) (1 - norm(y - yhat) / norm(y - mean(y))) * 100;
calc_rmse = @(y, yhat) sqrt(mean((y - yhat).^2));

fprintf('\nUstálená T1 před skokem: reálná = %.2f °C, simulace = %.2f °C\n', T10_mer, T10_sim);
fprintf('--- Srovnání přesnosti modelů v identifikačním okně ---\n');
fprintf('Původní mat.-fyz. model (absolutní T1):  FIT = %6.2f %%, RMSE = %.3f °C\n', ...
    calc_fit(t1_u, T1_sim_u), calc_rmse(t1_u, T1_sim_u));
fprintf('Původní mat.-fyz. model (pouze dT1):     FIT = %6.2f %%, RMSE = %.3f °C\n', ...
    calc_fit(dy_u, T1_sim_u - T10_sim), calc_rmse(dy_u, T1_sim_u - T10_sim));
fprintf('Identifikovaný P2D model:                FIT = %6.2f %%, RMSE = %.3f °C\n', ...
    calc_fit(t1_u, T10_mer + y_2), calc_rmse(t1_u, T10_mer + y_2));

% Uložení modelu pro úkol 5b
save('modely_5a.mat', 'sys_2', 'num_2', 'den_2', ...
    'data_id', 'T10_mer', 'Q10_mer', 'Q10', 'Q20', 'dQ1', 'Ts');

%% Přímá kontrola v System Identification Toolbox (compare)
fig4 = figure(4);
theme(fig4, 'light');
set(fig4, 'Color', 'w');
compare(data_id, sys_2);

