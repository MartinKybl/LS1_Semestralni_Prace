clear; close all; clc;

%% Zadaný pracovní bod
Q10 = 60; 
Q20 = 80; 

K2C = 273.15;
tinf = 23 + K2C; % teplota okolí
m = 4e-3; % hmotnost
cp = 500; % měrná tepelná kapacita
A = 7e-4; % povrch topení
As = 12e-4 - A;% povrch mezi tělesy
U = 10; % koeficient přestupu tepla [W/(m^2*K)]
eps = 0.5; % emisivita 
sig = 5.67e-8; % Stefan-Boltzmannova konstanta
alfa = 0.01;
alfa2 = 0.0075;

% Pomocné konstanty
k1 = U*A/(m*cp);
k2 = eps*sig*A/(m*cp);
k3 = U*As/(m*cp);
k4 = eps*sig*As/(m*cp);
ku1 = alfa/(m*cp);
ku2 = alfa2/(m*cp);

%% Výpočet pracovního bodu
% Počáteční odhad
c1 = k1*tinf + k2*tinf^4 + ku1*Q10;
c2 = k1*tinf + k2*tinf^4 + ku2*Q20;
Arov = [(-k1 - k3), k3; k3, (-k1 - k3)];
xk = Arov \ [-c1; -c2];

% Newtonova metoda pro dT1/dt = 0, dT2/dt = 0
for k = 1:15
    f = [
        k1*(tinf - xk(1)) + k2*(tinf^4 - xk(1)^4) + k3*(xk(2) - xk(1)) + k4*(xk(2)^4 - xk(1)^4) + ku1*Q10;
        k1*(tinf - xk(2)) + k2*(tinf^4 - xk(2)^4) - k3*(xk(2) - xk(1)) - k4*(xk(2)^4 - xk(1)^4) + ku2*Q20
    ];
    J = [
        -4*k2*xk(1)^3 - 4*k4*xk(1)^3 - k1 - k3,   4*k4*xk(2)^3 + k3;
         4*k4*xk(1)^3 + k3,                      -4*k2*xk(2)^3 - 4*k4*xk(2)^3 - k1 - k3
    ];
    xk = xk - J \ f;
end

T10 = xk(1);
T20 = xk(2);
T10_C = T10 - K2C;
T20_C = T20 - K2C;

fprintf('Pracovní bod');
fprintf('T10 = %.4f K (%.4f °C), T20 = %.4f K (%.4f °C)\n\n', T10, T10_C, T20, T20_C);

%% Lineární numerický model v přírůstkových souřadnicích
Ass = [-4*k2*T10^3 - 4*k4*T10^3 - k1 - k3,  4*k4*T20^3 + k3;
        4*k4*T10^3 + k3,                   -4*k2*T20^3 - 4*k4*T20^3 - k1 - k3];
Bss = diag([ku1, ku2]);
Css = eye(2);
Dss = zeros(2);

%% Ustálené stavy lin a nelin modelu
% Matice statického zesílení lineárního modelu
K_stat = -Css * (Ass \ Bss);
fprintf('Matice statického zesílení K');
disp(K_stat);

Q1_range = linspace(0, 100, 101);
T1_lin   = zeros(size(Q1_range));
T2_lin   = zeros(size(Q1_range));
T1_nelin = zeros(size(Q1_range));
T2_nelin = zeros(size(Q1_range));

xk_step = [T10; T20];

for i = 1:length(Q1_range)
    Q1 = Q1_range(i);

    %Ustálený stav lineárního modelu
    dQ = [Q1 - Q10; 0];
    dT_u = K_stat * dQ;
    T1_lin(i) = (T10 + dT_u(1)) - K2C;
    T2_lin(i) = (T20 + dT_u(2)) - K2C;

    %Ustálený stav nelineárního modelu pro Q1 a fixní Q20
    for k = 1:15
        f = [
            k1*(tinf - xk_step(1)) + k2*(tinf^4 - xk_step(1)^4) + k3*(xk_step(2) - xk_step(1)) + k4*(xk_step(2)^4 - xk_step(1)^4) + ku1*Q1;
            k1*(tinf - xk_step(2)) + k2*(tinf^4 - xk_step(2)^4) - k3*(xk_step(2) - xk_step(1)) - k4*(xk_step(2)^4 - xk_step(1)^4) + ku2*Q20
        ];
        J = [
            -4*k2*xk_step(1)^3 - 4*k4*xk_step(1)^3 - k1 - k3,   4*k4*xk_step(2)^3 + k3;
             4*k4*xk_step(1)^3 + k3,                           -4*k2*xk_step(2)^3 - 4*k4*xk_step(2)^3 - k1 - k3
        ];
        xk_step = xk_step - J \ f;
    end
    T1_nelin(i) = xk_step(1) - K2C;
    T2_nelin(i) = xk_step(2) - K2C;
end

%% Vykreslení
figure('Name', 'Staticke charakteristiky');


fig = figure;
theme(fig, 'light'); % tmavý motiv grafu na světlý
set(fig, 'Color', 'w'); % bílé pozadí okna
subplot(2,1,1);
plot(Q1_range, T1_nelin, 'b-', 'LineWidth', 1.8); hold on;
plot(Q1_range, T1_lin, 'r--', 'LineWidth', 1.5);
plot(Q10, T10_C, 'ko', 'MarkerSize', 7, 'MarkerFaceColor', 'g');
grid on;
xlabel('Výkon prvního topení Q_1 [%]');
ylabel('Ustálená teplota T_1 [°C]');
title('Statická charakteristika pro T_1 (Q_{20} = 80 %)');
legend('Nelineární model', 'Lineární model', 'Pracovní bod', 'Location', 'NorthWest');

subplot(2,1,2);
plot(Q1_range, T2_nelin, 'b-', 'LineWidth', 1.8); hold on;
plot(Q1_range, T2_lin, 'r--', 'LineWidth', 1.5);
plot(Q10, T20_C, 'ko', 'MarkerSize', 7, 'MarkerFaceColor', 'g');
grid on;
xlabel('Výkon prvního topení Q_1 [%]');
ylabel('Ustálená teplota T_2 [°C]');
title('Statická charakteristika pro T_2 (Q_{20} = 80 %)');
legend('Nelineární model', 'Lineární model', 'Pracovní bod', 'Location', 'NorthWest');