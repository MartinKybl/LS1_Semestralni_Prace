%matice z ukolu 3.b
A = [-0.0091,0.0038;0.0038,-0.0091];
B = [0.0050,0;0,0.0037];
C_1 = [1,0]; %ze zadani
D = [0,0]; 
s = sym("s");
%vypocet F(s)
clc;
F = C_1*inv(s*eye(size(A))-A)*B;
F1 = vpa(simplify(F(1)),5)
F2 = vpa(simplify(F(2)),5)

%kontrola
sys = ss(A, B, C_1, D);
F_tf = tf(sys);

F1_tf = F_tf(1);
F2_tf = F_tf(2);

% Výpis nul, pólů a statického zesílení
zpk(F1_tf), dcgain(F1_tf)
zpk(F2_tf), dcgain(F2_tf)

%% 3.f
clc;
num = [0.0050, 0.0050*0.0091];%citatel
den = [1,0.0182,6.837e-5]; %jmenovatel, roznasobeny
F1 = tf(num, den) %definice prechodove funkce (transfer function)

t = 0:1:1000;
h_analyt = 0.0025*exp(-0.0129*t) + 0.0025*exp(-0.0053*t);
g_analyt = 0.6655 - 0.1938*exp(-0.0129*t) - 0.4717*exp(-0.0053*t);

[h_sim, t_h] = impulse(F1, t); %simulace odezvy na diracuv puls
[g_sim, t_g] = step(F1, t); %simulace odezvy na jednotkovy skok

figure;
subplot(2,1,1);
plot(t_h, h_sim, 'b', 'LineWidth', 2); hold on;
plot(t, h_analyt, 'r--', 'LineWidth', 1.5);
grid on; title('Impulsní odezva h(t)');
xlabel('t [s]'); ylabel('h(t)');
legend('MATLAB (impulse)', 'Analytický výpočet');

subplot(2,1,2);
plot(t_g, g_sim, 'b', 'LineWidth', 2); hold on;
plot(t, g_analyt, 'r--', 'LineWidth', 1.5);
grid on; title('Přechodová odezva g(t)');
xlabel('t [s]'); ylabel('g(t)');
legend('MATLAB (step)', 'Analytický výpočet', 'Location', 'southeast');
%% 3.g
% frobeniova
A_f = [0, 1; 
      -6.837e-5, -0.0182];
B_f = [0; 
       1];
C_f = [4.55e-5, 0.0050];
D_f = 0;

st_f = eig(A_f)
rid_f = rank(ctrb(A_f,B_f))
poz_f = rank(obsv(A_f,C_f))

% jordanova
A_j = [-0.0129, 0; 
        0, -0.0053];
B_j = [1; 
       1];
C_j = [0.0025, 0.0025];
D_j = 0;

st_j = eig(A_j)
rid_j = rank(ctrb(A_j,B_j))
poz_j = rank(obsv(A_j,C_j))

%% Srovnání vstupně-výstupního chování (přenos vs. Frobenius vs. Jordan)
sys_f  = ss(A_f, B_f, C_f, D_f); % Frobeniova forma
sys_j  = ss(A_j, B_j, C_j, D_j);% Jordanova forma
sys_tf = tf([0.005, 4.55e-5], [1, 0.0182, 6.837e-5]);% Přenos F1(s)

%Časový vektor a simulace odezvy na jednotkový skok
t = 0:1:1000;
y_tf = step(sys_tf, t);
y_f  = step(sys_f, t);
y_j  = step(sys_j, t);

%Výpočet a výpis maximálních odchylek
err_f = y_f - y_tf;
err_j = y_j - y_tf;
fprintf('Max |y_f - y_tf| = %.2e\n', max(abs(err_f)));
fprintf('Max |y_j - y_tf| = %.2e\n', max(abs(err_j)));

%Graf porovnání odezev + rozdílový graf
% Menší okno = větší osy, popisky i legenda v poměru ke grafu
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5 5 14 11.5]);

ax1 = subplot(2,1,1);
plot(t, y_tf, 'b-',  'LineWidth', 2.2); hold on;
plot(t, y_f,  'r--', 'LineWidth', 1.6);
plot(t, y_j,  ':',   'Color', [0 0.6 0], 'LineWidth', 1.8);
grid on;
set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'GridColor', [0.15 0.15 0.15], 'GridAlpha', 0.15, ...
    'FontSize', 10.5);
xlabel('t [s]', 'Color', 'k', 'FontSize', 12);
ylabel('g(t)', 'Color', 'k', 'FontSize', 12);
title('Porovnání přechodové odezvy všech tří reprezentací', 'Color', 'k', 'FontSize', 11.5);
lgd1 = legend('Přenos F_1(s)', 'Frobeniova forma', 'Jordanova forma', 'Location', 'southeast');
set(lgd1, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k', 'FontSize', 10);

ax2 = subplot(2,1,2);
plot(t, err_f, 'r-',  'LineWidth', 1.2); hold on;
plot(t, err_j, '--',  'Color', [0 0.6 0], 'LineWidth', 1.2);
grid on;
set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'GridColor', [0.15 0.15 0.15], 'GridAlpha', 0.15, ...
    'FontSize', 10.5);
xlabel('t [s]', 'Color', 'k', 'FontSize', 12);
ylabel('Odchylka', 'Color', 'k', 'FontSize', 12);
title('Rozdíl oproti přenosové funkci F_1(s)', 'Color', 'k', 'FontSize', 11.5);
lgd2 = legend('y_f - y_{tf}', 'y_j - y_{tf}', 'Location', 'best');
set(lgd2, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k', 'FontSize', 10);
%% 3.h
%Bodeho
omega = [1e-3, 1e-2, 1e-1, 1]; %dobre vybrane frekvence
[mag, phase] = bode(F1, omega);
mag = squeeze(mag)
phase = squeeze(phase)
for i=1:4
    w = omega(i);
    
    time = linspace(0,8*pi/w,1000);
    u = sin(w*time);
    y = lsim(F1,u,time);

    subplot(2,2,i)
    grid on;
    plot(time, u, 'b--', 'LineWidth', 1);
    hold on;
    plot(time, y, 'r', 'LineWidth', 1.5);
    grid on;
    title(['\omega_' num2str(i) ' = ' num2str(w) ' rad/s'],"Fontsize",15);
    xlabel('t [s]'); ylabel('u(t), y(t)');
    if i == 1
        legend('Vstup u(t)', 'Výstup y(t)');
    end
end
%%
omega = [0.001, 0.01, 0.1, 1];
amp_dB = 20 * log10([0.6559, 0.3660, 0.0497, 0.0050]);
faze   = [-8.85, -52.16, -84.82, -89.48];
%Bode
figure(1);
[mag,faz,w_out] = bode(F1);
subplot(2,1,1);
osy_font = 15;
title_font = osy_font + 3;

semilogx(w_out,20 * log10(squeeze(mag)))
hold on;
grid on;
scatter(omega,amp_dB,"red","+","SizeData",100,"LineWidth",1.3)
ylabel("Amplituda [dB]","Fontsize",osy_font)
title("LAFCH","Fontsize",15)
set(gca, 'FontSize', 13);
hold off;

subplot(2,1,2);

semilogx(w_out,squeeze(faz))
hold on;
grid on;
scatter(omega,faze,"red","+","SizeData",100,"LineWidth",1.2)
ylabel("Fáze [deg]","Fontsize",osy_font)
xlabel("\omega [rad\cdot s^{-1}]","Fontsize",osy_font)
title("LFFCH","Fontsize",title_font)
set(gca, 'FontSize', 13);
hold off;
%% Nyquist
figure(2); clf;

% Vykreslení přes nyquistplot s uložením handle 'h'
h = nyquistplot(F1);
hold on; grid on;

% Vykreslení červených bodů do stejného grafu
plot(Re, Im, "ro", "MarkerSize", 8, "MarkerFaceColor", "r");

% Úprava fontů a popisků přímo přes možnosti nyquistplotu
opts = getoptions(h);
opts.TickLabel.FontSize = 14;   % Čísla na osách (Re i Im)
opts.XLabel.FontSize = 15;      % Popisek osy X
opts.YLabel.FontSize = 15;      % Popisek osy Y
opts.Title.FontSize = 18;       % Nadpis grafu
opts.XLabel.String = "Re";      % Vlastní text osy X
opts.YLabel.String = "Im";      % Vlastní text osy Y
opts.Title.String = "Nyquistův diagram"; % Vlastní nadpis
setoptions(h, opts);