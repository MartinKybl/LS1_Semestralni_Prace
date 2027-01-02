syms s k;
r_p = 1.8070;
r_i = 0.02195;
F_R = r_p + r_i/s;
F_P2D = 0.6672/ ((82.34*s + 1)*(82.12*s + 1));

[char_poly, ~] = numden(1 + k*F_R*F_P2D);

char_poly = vpa(expand(char_poly), 5)
%% faze a zpozdeni

s = tf('s');
F_R = 1.8070 + 0.02195/s;
F_P2D = 0.6672 / ((82.34*s + 1)*(82.12*s + 1));
F_o = F_R * F_P2D;

[Gm, Pm, Wcg, Wcp] = margin(F_o);
Pm %fazova bezpecnost ve stupnich
Wcp %prusecikova frekvence s jednotkovou kruznici :)
%% simulace :)
%soubor u_5_c_sim simulink
a = sim("u_5_c_sim.slx")
%%
figure('Color', 'w');
hold on
plot(a.tempout.Time, a.tempout.Data, 'LineWidth', 1.5);
plot(a.Q_out.Time, a.Q_out.Data, 'LineWidth', 1.5);
grid on;

% Popisky os a titulek
xlabel('Čas [s]', 'FontSize', 15);
ylabel('Teplota [deg], Výkon [%]', 'FontSize', 15);
title('Odezva uzavřené smyčky na mezi stability (\tau_{d,max} = 77,1 s)', 'FontSize', 17);
legend("Teplota [deg]","Výkon [%]",'FontSize', 15)
set(gca, 'FontSize', 13);
% Rozumné ohraničení osy X podle délky simulace
xlim([0 max(a.tempout.Time)]);