%% definice konstant
T_poc = 23 + 273.15;
m = 0.004; %hmotnost
c_p = 500; %tep. kapacita.
T_ok = 23 + 273.15; %musi byt v kelvinech

A = 7e-4; %ploacha
A_int = 12e-4-A; %interakční plocha

U = 10; %koeficient přestupu do okolí
sigma = 5.670374e-8; %stefan-boltzmanova konstanta
epsilon = 0.5; %emisivita 

alfa = 0.01; %skalovani inzenyrskych jednotek z procent na Watty dodavaneho vykonu
alfa2 = 0.0075; %druhe topeni ma mensi vykon 0.75W !
%% nastaveni pozadovane teploty
T_want_C = 50;              % požadovaná teplota [°C] (pro TCLab a grafy)
T_want = 50 + 273.15 % pozadovana teplota, Musi byt v kelvinech !!!!
%% Spuštění simulace pro pozdější porovnání
P = 15;
I = 0.05;
out = sim('mat_model_2_telesa.slx');
%% graficke zpracovani
close all;
figure(1);
hold on;
plot(out.T_out_1.Time, out.T_out_1.Data, 'r', 'LineWidth', 2);
ax = gca;
ax.FontSize = 20;
xlabel('Čas [s]'); ylabel('Teplota [°C]');
plot(out.T_out_1.Time, out.Q_in_out_1.Data, 'b', 'LineWidth', 2);
ax = gca;
ax.FontSize = 20;
xlabel('Čas [s]'); ylabel('Výkon [%], Teplota [°C]');
legend('Teplota [°C]','Výkon [%]');
grid on;


%% Inicializace hardwaru
tclab;

figure(1);

% Nastavení obou topení na 0
h1(0); 
h2(0); 

% Vytvoření polí
t1s = [];
h1s = [];
cas = [];

ht1 = 0;
int_e = 0;

try
    t_start = tic;
    t_prev = 0;

    for i = 1:1800
        t_akt = toc(t_start);
        dt = t_akt - t_prev;
        t_prev = t_akt;

        %Čtení teploty a výpočet PI regulátoru
        t1 = T1C();
        e = T_want_C - t1;

        u = P*e + I*int_e;
        ht1 = min(max(u, 0), 100); % saturace 0-100 %

        % Anti-windup (integruje jen mimo saturaci)
        if (u == ht1) || (u > 100 && e < 0) || (u < 0 && e > 0)
            int_e = int_e + e*dt;
        end

        h1(ht1);

        % Ukládání dat
        t1s = [t1s, t1];
        h1s = [h1s, ht1];
        cas = [cas, t_akt];

        % Vykreslování průběžného stavu
        clf;
        subplot(2,1,1);
        plot(cas, t1s, 'r.', 'MarkerSize', 10); hold on;
        yline(T_want_C, 'k--');
        ylabel('Teplota [°C]'); title('Průběh experimentu');
        grid on;

        subplot(2,1,2);
        plot(cas, h1s, 'b-', 'LineWidth', 2);
        ylabel('Výkon topení [%]'); xlabel('Čas [s]');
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
save('mereni_4a.mat', 'cas', 't1s', 'h1s', 'T_want_C', 'P', 'I');

%% Finální porovnání (Zadání 4a)
fig = figure(2);
theme(fig, 'light'); % přepne motiv
set(fig, 'Color', 'w'); % čistě bílé pozadí
plot(cas, t1s, 'r', 'LineWidth', 2, 'DisplayName', 'Reálný T_1 [°C]'); hold on;
plot(cas, h1s, 'b', 'LineWidth', 2, 'DisplayName', 'Reálný Q_1 [%]');
plot(out.T_out_1.Time, out.T_out_1.Data, '--r', 'LineWidth', 2, 'DisplayName', 'Simulace T_1 [°C]');
plot(out.Q_in_out_1.Time, out.Q_in_out_1.Data, '--b', 'LineWidth', 2, 'DisplayName', 'Simulace Q_1 [%]');
xlabel('Čas [s]'); ylabel('Výkon [%], Teplota [°C]');
ylim([0 105]);
xlim([0 1800]);
legend;
grid on;