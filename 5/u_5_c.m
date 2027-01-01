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
