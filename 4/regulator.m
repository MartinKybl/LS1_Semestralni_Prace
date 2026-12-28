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
