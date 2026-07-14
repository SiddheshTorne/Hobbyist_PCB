% Models: Inverting TLV1805 Buffer, IEC-62196 Vehicle Load, and Arduino State Machine
clear; clc; close all;

%% 1. Simulation Setup & Time Vector
Fs = 1e6;                   % 1 MHz sampling frequency for high-fidelity transients
T_sim = 0.15;               % Total simulation duration: 150 ms
t = 0:1/Fs:T_sim;           % Time vector
N = length(t);

% Allocate arrays for telemetry logging
V_pin10 = zeros(1, N);      % Arduino MCU Pin 10 Output (0V or 5V)
V_cp = zeros(1, N);         % True Control Pilot Line Voltage (-12V to +12V)
V_A0 = zeros(1, N);         % Scaled Voltage at Arduino ADC Pin A0
ADC_A0 = zeros(1, N);       % Quantized 10-bit ADC Digital Value (0-1023)
Relay_State = zeros(1, N);  % Electromechanical Relay Tracking (0=Open, 1=Closed)

%% 2. Hardware Constants (From Your Schematic)
R_source = 1000;            % 1 kOhm Source Impedance
R4 = 300e3;                 % 300 kOhm Attenuator
R5 = 220e3;                 % 220 kOhm to GND
R6 = 100e3;                 % 100 kOhm Pull-up
V_cc_mcu = 5.0;             % Microcontroller Reference Rails
V_pos_rail = 12.0;          % Comparator Positive Rail
V_neg_rail = -12.0;         % Comparator Negative Rail

% Equivalent Parallel Resistance for the A0 node divider network
R_eq = 1 / ((1/R4) + (1/R5) + (1/R6)); 

%% 3. Dynamic State & Vehicle Setup over Time
R_vehicle = inf(1, N);
for i = 1:N
    if t(i) >= 0.04 && t(i) < 0.09
        R_vehicle(i) = 2740;  % State B Load (9V standard target)
    elseif t(i) >= 0.09
        R_vehicle(i) = 882;   % State C Load (6V standard target)
    end
end

%% 4. Main Time-Domain Simulation Loop
current_state = 'a';

for i = 1:N
    %% A. FIRMWARE STATE MACHINE EXECUTION (Emulating Arduino Loop)
    % Drive Pin 10 based on state. 
    % Note: Since the hardware circuit is inverting, to get a +12V continuous DC 
    % signal on the CP line in State A, Pin 10 must be held LOW (0V).
    if current_state == 'a'
        V_pin10(i) = 0.0;    % Pin 10 LOW -> Hardware Inverts -> CP becomes steady +12V DC
        Relay_State(i) = 0;
    elseif current_state == 'b'
        % Command 50% charging duty cycle (1kHz = 0.001s period)
        V_pin10(i) = (mod(t(i), 0.001) < 0.5 * 0.001) * 5.0; 
        Relay_State(i) = 0;
    elseif current_state == 'c'
        % Keep PWM active during charging
        V_pin10(i) = (mod(t(i), 0.001) < 0.5 * 0.001) * 5.0;
        Relay_State(i) = 1;  % Energize Relay Coils
    end
    
    %% B. PHYSICAL CIRCUIT SOLVER (Corrected Hardware Inversion)
    % Step 1: Compute Ideal TLV1805 Inverting Comparator Output
    if V_pin10(i) > 2.5      
        V_comparator_out = V_neg_rail;  % Arduino HIGH (5V) -> -12V Rails
    else
        V_comparator_out = V_pos_rail;  % Arduino LOW (0V)  -> +12V Rails
    end
    
    % Step 2: Determine CP Line Voltage handling the vehicle resistor network
    if V_comparator_out > 0
        % Positive cycle: Vehicle resistor network pulls line down
        R_ev = R_vehicle(i);
        V_cp(i) = V_comparator_out * (R_ev / (R_source + R_ev));
    else
        % Negative cycle: Vehicle diode blocks, preventing attenuation. Drops to -12V.
        V_cp(i) = V_neg_rail; 
    end
    
    % Step 3: Compute Superposition at Analog Sensing Node A0 (0-5V scaling)
    V_A0(i) = ((V_cp(i)/R4) + (V_cc_mcu/R6)) * R_eq;
    ADC_A0(i) = (V_A0(i) / V_cc_mcu) * 1023; 
    
    %% C. FIRMWARE TELEMETRY INTERRUPT ROUTINE (State Transitions)
    % Every 10 ms, evaluate the peak ADC integer to shift states
    if mod(i, 10000) == 0
        lookback_window = ADC_A0(max(1, i-10000):i);
        calculated_peak = max(lookback_window);
        
        % Core decision criteria based on your schematic attenuation
        if calculated_peak > 950
            current_state = 'a';
        elseif calculated_peak > 840
            current_state = 'b';
        elseif calculated_peak > 720
            current_state = 'c';
        else
            current_state = 'f'; % Error state safe mode
        end
    end
end

%% 5. Plotting 
fig = figure('Units', 'inches', 'Position', [1, 1, 7, 7]);

% Subplot 1: True Hardware Control Pilot Signal
subplot(3,1,1);
plot(t*1000, V_cp, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.5); hold on;
grid on; ax = gca; ax.GridLineStyle = ':'; ax.FontName = 'Times New Roman';
ylabel('CP Line Voltage (V)', 'FontWeight', 'bold');
title('Level 2 AC EVSE Physical Validation Waveforms', 'FontSize', 12, 'FontName', 'Times New Roman');
ylim([-14 14]);
text(5, 13, 'State A: 12V DC', 'FontName', 'Times New Roman', 'Color', 'k', 'FontWeight', 'bold');
text(45, 10, 'State B: 9V / -12V PWM', 'FontName', 'Times New Roman', 'Color', 'k', 'FontWeight', 'bold');
text(95, 7.5, 'State C: 6V / -12V PWM', 'FontName', 'Times New Roman', 'Color', 'k', 'FontWeight', 'bold');

% Subplot 2: Scaled Telemetry read by MCU ADC Input Pin A0
subplot(3,1,2);
plot(t*1000, V_A0, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.5); hold on;
yyaxis right;
plot(t*1000, ADC_A0, 'LineStyle', 'none'); 
ylabel('ADC Digital Registration (0-1023)', 'FontWeight', 'bold');
ylim([0 1023]);
yyaxis left;
grid on; ax = gca; ax.GridLineStyle = ':'; ax.FontName = 'Times New Roman';
ylabel('ADC Pin A0 Voltage (V)', 'FontWeight', 'bold');
ylim([0 5]);

% Subplot 3: Relay Switching Action
subplot(3,1,3);
stairs(t*1000, Relay_State, 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 1.8);
grid on; ax = gca; ax.GridLineStyle = ':'; ax.FontName = 'Times New Roman';
xlabel('Simulation Timeline Duration (ms)', 'FontWeight', 'bold');
ylabel('Relay Coil Command', 'FontWeight', 'bold');
ylim([-0.2 1.2]);
ax.YTick = [0 1];
ax.YTickLabel = {'Open (De-energized)', 'Closed (Power Delivery)'};

set(findall(gcf,'-property','FontName'),'FontName','Times New Roman');