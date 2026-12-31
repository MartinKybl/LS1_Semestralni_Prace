%% Konstanty
T_poc = 23 + 273.15;
m = 0.004; c_p = 500; T_ok = 23 + 273.15;
A = 7e-4; A_int = 12e-4 - A;
U = 10; sigma = 5.670374e-8; epsilon = 0.5;
alfa = 0.01; alfa2 = 0.0075;

%% Scenar 5d (pracovni bod + skok w + porucha Q2)
T_want_0_C = 84.26; dW = 5;
T_want_1_C = T_want_0_C + dW;
T_want_0_K = T_want_0_C + 273.15;
T_want_1_K = T_want_1_C + 273.15;

Q20 = 80; Q2_dist = 60;
t_step_w = 900; t_step_q2 = 1800; t_end = 2700;

%% 1) Simulace obou regulatoru
% V Simulinku staci mit dva bloky Step (pro w a pro Q2) s promennymi vyse.
P = 15; I = 0.05;
out_4a = sim('mat_model_2_telesa_r.slx', 'StopTime', num2str(t_end));

P = 1.8070; I = 0.02195;
out_5b = sim('mat_model_2_telesa_r.slx', 'StopTime', num2str(t_end));

fig1 = figure(1); clf;
theme(fig1, 'light');
set(fig1, 'Color', 'w');

subplot(2,1,1); hold on; grid on;
set(gca, 'Color', 'w');
plot(out_4a.T_out_1.Time, out_4a.T_out_1.Data, 'r', 'LineWidth', 2);
plot(out_5b.T_out_1.Time, out_5b.T_out_1.Data, 'b', 'LineWidth', 2);
stairs([0 t_step_w t_end], [T_want_0_C T_want_1_C T_want_1_C], 'k--');
legend('4a: T_1', '5b: T_1', 'w'); ylabel('Teplota [°C]');

subplot(2,1,2); hold on; grid on;
set(gca, 'Color', 'w');
plot(out_4a.Q_in_out_1.Time, out_4a.Q_in_out_1.Data, 'r', 'LineWidth', 2);
plot(out_5b.Q_in_out_1.Time, out_5b.Q_in_out_1.Data, 'b', 'LineWidth', 2);
stairs([0 t_step_q2 t_end], [Q20 Q2_dist Q2_dist], 'k--');
legend('4a: Q_1', '5b: Q_1', 'Q_2'); ylabel('Výkon [%]'); xlabel('Čas [s]');
%% 2) Realne mereni (spust jednou s '4a', pak zmen na '5b')
rezim = '5b';
if strcmp(rezim, '4a'), P = 15;     I = 0.05;
else,                   P = 1.8070; I = 0.02195;
end

tclab; h1(0); h2(0);
cas = []; t1s = []; h1s = []; h2s = []; ws = [];
int_e = 0; t_prev = 0; t_start = tic;

try
    for i = 1:t_end
        t_akt = toc(t_start);
        dt = t_akt - t_prev; t_prev = t_akt;

        w  = T_want_0_C + (t_akt >= t_step_w)  * dW;
        q2 = Q20        + (t_akt >= t_step_q2) * (Q2_dist - Q20);

        t1 = T1C();
        e = w - t1;
        u = P*e + I*int_e;
        ht1 = min(max(u, 0), 100);
        if (u == ht1) || (u > 100 && e < 0) || (u < 0 && e > 0)
            int_e = int_e + e*dt;
        end

        h1(ht1); h2(q2);
        cas(end+1) = t_akt; t1s(end+1) = t1;
        h1s(end+1) = ht1;   h2s(end+1) = q2; ws(end+1) = w;

        if mod(i, 30) == 0
            fprintf('t=%ds | T1=%.1f °C | Q1=%.1f %% | Q2=%.0f %%\n', i, t1, ht1, q2);
        end
        pause(max(0, i - toc(t_start)));
    end
catch ME
    h1(0); h2(0); rethrow(ME);
end
h1(0); h2(0);
save(['mereni_5d_' rezim '.mat'], 'cas', 't1s', 'h1s', 'h2s', 'ws', 'P', 'I');

%% 3) Porovnani namerenych dat
d4 = load('mereni_5d_4a.mat');
d5 = load('mereni_5d_5b.mat');

fig = figure(2); clf;
theme(fig, 'light');       % světlý motiv (bílé pozadí os a legendy, černý text)
set(fig, 'Color', 'w');    % čistě bílé okolí kolem grafů

subplot(2,1,1); hold on; grid on;
set(gca, 'Color', 'w');    
plot(d4.cas, d4.t1s, 'r', 'LineWidth', 1.5);
plot(d5.cas, d5.t1s, 'b', 'LineWidth', 1.5);
plot(d4.cas, d4.ws, 'k--', 'LineWidth', 1.2);
legend('4a: T_1', '5b: T_1', 'w'); ylabel('Teplota [°C]');

subplot(2,1,2); hold on; grid on;
set(gca, 'Color', 'w');    
plot(d4.cas, d4.h1s, 'r', 'LineWidth', 1.5);
plot(d5.cas, d5.h1s, 'b', 'LineWidth', 1.5);
plot(d4.cas, d4.h2s, 'k--', 'LineWidth', 1.2);
legend('4a: Q_1', '5b: Q_1', 'Q_2'); ylabel('Výkon [%]'); xlabel('Čas [s]');