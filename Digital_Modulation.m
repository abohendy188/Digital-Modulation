clc; close all; clearvars;
%% bits generation and parameters selection
no_bits = 15000;
binary_data = randi([0, 1], 1, no_bits); % generates random vector of binary data
binary_data_BFSK = binary_data';
Tb = 1;                     
fs = 1000;
t = 0:1/fs:Tb - 1/fs;
nc=10;                      % number of coherent carrier cycles per second
Delta_f = 1/(2*Tb);         % Frequency separation (minimum for orthogonality)
F1_BFSK = (nc+1)/Tb; 
F2_BFSK =(nc+2)/Tb;
Eb_No_dB_start = -4;        % identify Eb/No (dB) range
Eb_No_dB_end = 14;
Eb_No_dB = Eb_No_dB_start : Eb_No_dB_end;
Eb_No = 10 .^ (Eb_No_dB / 10);  % converting Eb/No to linear scale

%% Theoretical BER Calculation
theoretical_BER_BPSK = zeros(length(Eb_No_dB), 1);
theoretical_BER_QPSK = zeros(length(Eb_No_dB), 1);
theoretical_BER_8PSK = zeros(length(Eb_No_dB), 1);
theoretical_BER_16QAM = zeros(length(Eb_No_dB), 1);
theoretical_BER_BFSK = zeros(length(Eb_No_dB), 1);
for i = 1 : length(Eb_No_dB)
      theoretical_BER_BPSK(i) = 0.5 * erfc(sqrt(Eb_No(i)));
      theoretical_BER_QPSK(i) = 0.5 * erfc(sqrt(Eb_No(i)));
      theoretical_BER_8PSK(i) = (1/3) * erfc(sqrt(3*Eb_No(i)) * sin(pi/8));
      theoretical_BER_16QAM(i) = (3/8) * erfc(sqrt(Eb_No(i)/2.5));
      theoretical_BER_BFSK(i) = 0.5 * erfc(sqrt(Eb_No(i)/2));
end

%% To plot all modulations BER
% Mapper
[bits_per_symbol_BPSK, no_symbols_BPSK, symbols_BPSK, BB_eq_BPSK, mapped_BPSK] = BPSK_mapper(no_bits, binary_data);
[bits_per_symbol_QPSK, no_symbols_QPSK, symbols_QPSK, BB_eq_QPSK, mapped_QPSK] = QPSK_mapper(no_bits, binary_data);
[symbols_QPSK_nongray, BB_eq_QPSK_nongray, mapped_QPSK_nongray] = QPSK_nongray_mapper(no_bits, binary_data);
[bits_per_symbol_8PSK, no_symbols_8PSK, symbols_8PSK, BB_eq_8PSK, mapped_8PSK] = eight_PSK_mapper(no_bits, binary_data);
[bits_per_symbol_16QAM, no_symbols_16QAM, symbols_16QAM, BB_eq_16QAM, mapped_16QAM] = sixteen_QAM_mapper(no_bits, binary_data);
[~, ~, BB_eq_BFSK] = BFSK_mapper(no_bits, binary_data_BFSK,t,F1_BFSK,F2_BFSK );

%% channel
channel_signal_BPSK = zeros(length(Eb_No_dB), no_symbols_BPSK);
channel_signal_QPSK = zeros(length(Eb_No_dB), no_symbols_QPSK);
channel_signal_QPSK_nongray = zeros(length(Eb_No_dB), no_symbols_QPSK);
channel_signal_8PSK = zeros(length(Eb_No_dB), no_symbols_8PSK);
channel_signal_16QAM = zeros(length(Eb_No_dB), no_symbols_16QAM);
for i = 1 : length(Eb_No_dB)
    channel_signal_BPSK(i, :) = AWGN_channel_BPSK(Eb_No(i), bits_per_symbol_BPSK, no_symbols_BPSK, BB_eq_BPSK  );
    [channel_signal_QPSK(i, :),channel_signal_QPSK_nongray(i,:)] = AWGN_channel_QPSK(Eb_No(i), bits_per_symbol_QPSK, no_symbols_QPSK, BB_eq_QPSK, BB_eq_QPSK_nongray);
    channel_signal_8PSK(i, :) = AWGN_channel(Eb_No(i), bits_per_symbol_8PSK, no_symbols_8PSK, BB_eq_8PSK);
    channel_signal_16QAM(i, :) = AWGN_channel(Eb_No(i), bits_per_symbol_16QAM, no_symbols_16QAM, BB_eq_16QAM);
end

%% Demapper
decision_vector_BPSK = zeros(length(Eb_No_dB), no_symbols_BPSK);
reshaped_estimated_data_BPSK = zeros(length(Eb_No_dB), no_bits);
decision_vector_QPSK = zeros(length(Eb_No_dB), no_symbols_QPSK);
reshaped_estimated_data_QPSK = zeros(length(Eb_No_dB), no_bits);
decision_vector_QPSK_nongray = zeros(length(Eb_No_dB), no_symbols_QPSK);
reshaped_estimated_data_QPSK_nongray = zeros(length(Eb_No_dB), no_bits);
decision_vector_8PSK = zeros(length(Eb_No_dB), no_symbols_8PSK);
reshaped_estimated_data_8PSK = zeros(length(Eb_No_dB), no_bits);
decision_vector_16QAM = zeros(length(Eb_No_dB), no_symbols_16QAM);
reshaped_estimated_data_16QAM = zeros(length(Eb_No_dB), no_bits);

for i = 1 : length(Eb_No_dB)
    [decision_vector_BPSK(i, :), reshaped_estimated_data_BPSK(i, :)] = BPSK_demapper(channel_signal_BPSK(i, :));
    [decision_vector_QPSK(i, :), reshaped_estimated_data_QPSK(i, :)] = QPSK_demapper(no_symbols_QPSK, no_bits, channel_signal_QPSK(i, :), mapped_QPSK);
    [decision_vector_QPSK_nongray(i, :), reshaped_estimated_data_QPSK_nongray(i, :)] = QPSK_nongray_demapper(no_symbols_QPSK, no_bits, channel_signal_QPSK_nongray(i, :), mapped_QPSK_nongray);
    [decision_vector_8PSK(i, :), reshaped_estimated_data_8PSK(i, :)] = eight_PSK_demapper(no_symbols_8PSK, no_bits, channel_signal_8PSK(i, :), mapped_8PSK);
    [decision_vector_16QAM(i, :), reshaped_estimated_data_16QAM(i, :)] = sixteen_QAM_demapper(no_symbols_16QAM, no_bits, channel_signal_16QAM(i, :), mapped_16QAM);
end
%% Mapper for BFSK
[bits_per_symbol_BFSK, total_symbols_BFSK, baseband_signal_BFSK] = BFSK_mapper(no_bits, binary_data_BFSK, t, F1_BFSK, F2_BFSK);

%% Channel and Demapper for BFSK
[estimated_data_BFSK] = AWGN_channel_and_Demapper_BFSK(Eb_No_dB, baseband_signal_BFSK, F1_BFSK,F2_BFSK, t);

%% symbol and error rates
symbol_error_BPSK = (decision_vector_BPSK - 1) ~= symbols_BPSK; % comparing received and transmitted symbols
SER_BPSK = sum(symbol_error_BPSK, 2) / no_symbols_BPSK;         % taking average for the symbol error where the one refer to an error
BER_BPSK_1 = SER_BPSK / bits_per_symbol_BPSK;                   % evaluating the approximate BER = SER/nb
bit_error_BPSK = reshaped_estimated_data_BPSK ~= binary_data;   % comparing received and transmitted bits
BER_BPSK_2 = sum(bit_error_BPSK, 2) / no_bits;                  % evaluating average bit error (BER)

symbol_error_QPSK = (decision_vector_QPSK - 1) ~= symbols_QPSK;
SER_QPSK = sum(symbol_error_QPSK, 2) / no_symbols_QPSK;
BER_QPSK_1 = SER_QPSK / bits_per_symbol_QPSK;
bit_error_QPSK = reshaped_estimated_data_QPSK ~= binary_data;
BER_QPSK_2 = sum(bit_error_QPSK, 2) / no_bits;

symbol_error_QPSK_nongray = (decision_vector_QPSK_nongray - 1) ~= symbols_QPSK_nongray;
SER_QPSK_nongray = sum(symbol_error_QPSK_nongray, 2) / no_symbols_QPSK;
BER_QPSK_nongray_1 = SER_QPSK_nongray / bits_per_symbol_QPSK;
bit_error_QPSK_nongray = reshaped_estimated_data_QPSK_nongray ~= binary_data;
BER_QPSK_nongray_2 = sum(bit_error_QPSK_nongray, 2) / no_bits; 

symbol_error_8PSK = (decision_vector_8PSK - 1) ~= symbols_8PSK;
SER_8PSK = sum(symbol_error_8PSK, 2) / no_symbols_8PSK;
BER_8PSK_1 = SER_8PSK / bits_per_symbol_8PSK;
bit_error_8PSK = reshaped_estimated_data_8PSK ~= binary_data;
BER_8PSK_2 = sum(bit_error_8PSK, 2) / no_bits;

symbol_error_16QAM = (decision_vector_16QAM - 1) ~= symbols_16QAM;
SER_16QAM = sum(symbol_error_16QAM, 2) / no_symbols_16QAM;
BER_16QAM_1 = SER_16QAM / bits_per_symbol_16QAM;
bit_error_16QAM = reshaped_estimated_data_16QAM ~= binary_data;
BER_16QAM_2 = sum(bit_error_16QAM, 2) / no_bits;
bit_error_rate_BFSK = sum(estimated_data_BFSK ~= binary_data_BFSK) /no_bits;

%% Plot BER vs Eb/No for each modulation scheme
figure;
semilogy(Eb_No_dB, BER_BPSK_2, 'b-o', Eb_No_dB, theoretical_BER_BPSK, 'r--','LineWidth',1.5);
grid on;
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
legend('Simulated BER', 'Theoretical BER');
title('BER vs Eb/No for BPSK modulated signal');

figure;
semilogy(Eb_No_dB, BER_QPSK_2, 'b-o', Eb_No_dB, BER_QPSK_nongray_2, 'k-s', Eb_No_dB, theoretical_BER_QPSK, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
legend('Simulated BER', 'Non-gray BER', 'Theoretical BER');
title('BER vs Eb/No for QPSK modulated signal');

figure;
semilogy(Eb_No_dB, BER_8PSK_2, 'b-o', Eb_No_dB, theoretical_BER_8PSK, 'r--','LineWidth',1.5);
grid on;
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
legend('Simulated BER', 'Theoretical BER');
title('BER vs Eb/No for 8PSK modulated signal');

figure;
semilogy(Eb_No_dB, BER_16QAM_2, 'b-o', Eb_No_dB, theoretical_BER_16QAM, 'r--','LineWidth',1.5);
grid on;
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
legend('Simulated BER', 'Theoretical BER');
title('BER vs Eb/No for 16QAM modulated signal');

figure;
semilogy(Eb_No_dB, bit_error_rate_BFSK, 'bo-', 'LineWidth', 1.5);
hold on;
semilogy(Eb_No_dB, theoretical_BER_BFSK, 'r--', 'LineWidth', 1.5);
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
title('BFSK: Simulated vs. Theoretical BER');
legend('Simulated BER', 'Theoretical BER');
grid on;

%% BER plot for all modulations
figure;
semilogy(Eb_No_dB, BER_BPSK_2, 'r-o', Eb_No_dB, BER_QPSK_2, 'y-o', Eb_No_dB, BER_8PSK_2, 'g-o', Eb_No_dB, BER_16QAM_2, 'b-o');
grid on;
xlabel('Eb/No (dB)');
ylabel('Bit Error Rate (BER)');
legend('BPSK', 'QPSK', '8PSK', '16QAM');
title('BER vs Eb/No');

%% constellation and received points
figure
hold on
% Plot channel signal
plot(real(channel_signal_BPSK(Eb_No_dB_end, :)), imag(channel_signal_BPSK(Eb_No_dB_end, :)), '.', 'MarkerSize', 5)
% Plot mapped points
plot(real(mapped_BPSK(:)), imag(mapped_BPSK(:)), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5)

xline(0, '-', 'Color', 'r', 'LineWidth', 1.5);% Plot the boundary of BPSK
yline(0, '-k', 'LineWidth', 1)

xlabel('In-phase')
ylabel('Quadrature')
title('Signal space of BPSK')
axis equal
grid on
hold off

figure
hold on
plot(real(channel_signal_QPSK(Eb_No_dB_end, :)), imag(channel_signal_QPSK(Eb_No_dB_end, :)), '.', 'MarkerSize', 5)
plot(real(mapped_QPSK(:)), imag(mapped_QPSK(:)), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5)
% Compute and plot the Voronoi diagram (decision boundaries)
[vx, vy] = voronoi(real(mapped_QPSK), imag(mapped_QPSK));
plot(vx, vy, 'r-'); % Plot the edges of the Voronoi cells

xline(0, '-k', 'LineWidth', 1)
yline(0, '-k', 'LineWidth', 1)

xlabel('In-phase')
ylabel('Quadrature')
title('Signal space of QPSK')
axis equal
grid on
hold off

figure
hold on
plot(real(channel_signal_8PSK(Eb_No_dB_end, :)), imag(channel_signal_8PSK(Eb_No_dB_end, :)), '.', 'MarkerSize', 5)
plot(real(mapped_8PSK(:)), imag(mapped_8PSK(:)), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5)
[vx, vy] = voronoi(real(mapped_8PSK), imag(mapped_8PSK));
plot(vx, vy, 'r-'); 

xline(0, '-k', 'LineWidth', 1)
yline(0, '-k', 'LineWidth', 1)

xlabel('In-phase')
ylabel('Quadrature')
title('Signal space of 8PSK')
axis equal
grid on
hold off

figure
hold on
plot(real(channel_signal_16QAM(Eb_No_dB_end, :)), imag(channel_signal_16QAM(Eb_No_dB_end, :)), '.', 'MarkerSize', 5)
plot(real(mapped_16QAM(:)), imag(mapped_16QAM(:)), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5)
[vx, vy] = voronoi(real(mapped_16QAM), imag(mapped_16QAM));
plot(vx, vy, 'r-'); 

xline(0, '-k', 'LineWidth', 1)
yline(0, '-k', 'LineWidth', 1)

xlabel('In-phase')
ylabel('Quadrature')
title('Signal space of 16QAM')
axis equal
grid on
hold off

%% PSD Simulation for BFSK
BFSK_PSD_Simulation(); 

%% BFSK_constellation
BFSK_Constellation(Tb, no_bits, t, Delta_f);

%% Mapper functions
function [bits_per_symbol, no_symbols, binary_data, BB_eq, mapped_BPSK] = BPSK_mapper(no_bits, binary_data)
     bits_per_symbol = 1;
     no_symbols = no_bits;
     mapped_BPSK = [-1; 1]; % constellations
     BB_eq = 2*binary_data - 1; % converting to the baseband equivalent '-1' and '1'
end

function [bits_per_symbol, no_symbols, symbols, BB_eq, mapped_QPSK] = QPSK_mapper(no_bits, binary_data)
    bits_per_symbol = 2;
    no_symbols = ceil(no_bits / bits_per_symbol);
    symbols = zeros(1, no_symbols);
    BB_eq = zeros(1, no_symbols);
    mapped_QPSK = [-1-1j; -1+1j; 1-1j; 1+1j];   % constellations
    for i = 1 : no_symbols
        symbols(i) = binary_data(2*i - 1 : 2*i) * (2.^(1 : -1 : 0))';  % convert binary to decimal, ' is transpose
        BB_eq(i) = mapped_QPSK(symbols(i) + 1); % converting to the baseband equivalent using constellations mapping
    end
end

function [symbols_nongray, BB_eq_nongray, mapped_QPSK_nongray] = QPSK_nongray_mapper(no_bits, binary_data)
    bits_per_symbol = 2;
    no_symbols = ceil(no_bits / bits_per_symbol);
    symbols_nongray = zeros(1, no_symbols);
    BB_eq_nongray = zeros(1, no_symbols);
    mapped_QPSK_nongray = [-1-1j; -1+1j; 1+1j; 1-1j];   % constellations
    for i = 1 : no_symbols
        symbols_nongray(i) = binary_data(2*i - 1 : 2*i) * (2.^(1 : -1 : 0))';  % convert binary to decimal
        BB_eq_nongray(i) = mapped_QPSK_nongray(symbols_nongray(i) + 1); % converting to the baseband equivalent using constellations mapping
    end
end

function [bits_per_symbol, no_symbols, symbols, BB_eq, mapped_8PSK] = eight_PSK_mapper(no_bits, binary_data)
    bits_per_symbol = 3;
    no_symbols = ceil(no_bits / bits_per_symbol);
    symbols = zeros(1, no_symbols);
    BB_eq = zeros(1, no_symbols);
    mapped_8PSK = [1; cos(pi/4)+sin(pi/4)*j;  -cos(pi/4)+sin(pi/4)*j; 1j; cos(pi/4)-sin(pi/4)*j; -1j; -1; -cos(pi/4)-sin(pi/4)*j];  % constellations
    for i = 1 : no_symbols
        symbols(i) = binary_data(3*i - 2 : 3*i) * (2.^(2 : -1 : 0))';   % convert binary to decimal
        BB_eq(i) = mapped_8PSK(symbols(i) + 1); % converting to the baseband equivalent using constellations mapping
    end
end

function [bits_per_symbol, no_symbols, symbols, BB_eq, mapped_16QAM] = sixteen_QAM_mapper(no_bits, binary_data)
    bits_per_symbol = 4;
    no_symbols = ceil(no_bits / bits_per_symbol);
    symbols = zeros(1, no_symbols);
    BB_eq = zeros(1, no_symbols);
    mapped_16QAM = [-3-3j; -3-1j; -3+3j; -3+1j; -1-3j; -1-1j; -1+3j; -1+1j; 3-3j; 3-1j; 3+3j; 3+1j; 1-3j; 1-1j; 1+3j; 1+1j];    % constellations
    for i = 1 : no_symbols
        symbols(i) = binary_data(4*i - 3 : 4*i) * (2.^(3 : -1 : 0))';   % convert binary to decimal
        BB_eq(i) = mapped_16QAM(symbols(i) + 1);    % converting to the baseband equivalent using constellations mapping
    end
end


%% AWGN channel function
function [channel_signal] = AWGN_channel(Eb_No, bits_per_symbol, no_symbols, BB_eq)
    E_avg = BB_eq * BB_eq' / no_symbols;    % evaluating average energy
    complex_noise = sqrt(E_avg / (bits_per_symbol * Eb_No * 2))*(randn(1, no_symbols) + randn(1, no_symbols)*j);    % generating the AWGN
    channel_signal = BB_eq + complex_noise; % adding the noise
end

% special function for BPSK (In-phase noise only)
function [channel_signal] = AWGN_channel_BPSK(Eb_No, bits_per_symbol, no_symbols, BB_eq)    
    E_avg = BB_eq * BB_eq' / no_symbols;    % evaluating average energy
    complex_noise = sqrt(E_avg / (bits_per_symbol * Eb_No * 2))*randn(1, no_symbols);   % generating the In-phase AWGN 
    channel_signal = BB_eq + complex_noise; % adding the noise
end

% special function for QPSK (to add non gray)
function [channel_signal, channel_signal_nongray] = AWGN_channel_QPSK(Eb_No, bits_per_symbol, no_symbols, BB_eq, BB_eq_nongray) 
    E_avg = BB_eq * BB_eq' / no_symbols;    % evaluating average energy
    complex_noise = sqrt(E_avg / (bits_per_symbol * Eb_No * 2))*(randn(1, no_symbols) + randn(1, no_symbols)*j);    % generating the AWGN
    channel_signal = BB_eq + complex_noise; % adding the noise
    channel_signal_nongray = BB_eq_nongray + complex_noise; % adding the noise to the non-gray encoding
end

%% Demapper functions
% BPSK
function [decision_vector, reshaped_estimated_data] = BPSK_demapper(channel_signal)
    decision_vector = sign(channel_signal); % building decision vector based on the sign
    reshaped_estimated_data = (decision_vector + 1) / 2;    % getting the estimated binary data to compare later with the sent data
    decision_vector = reshaped_estimated_data + 1;
end

% QPSK (gray)
function [decision_vector, reshaped_estimated_data, min_vector, mapped_QPSK] = QPSK_demapper(no_symbols, no_bits, channel_signal, mapped_QPSK)
    x = repmat(mapped_QPSK, 1, no_symbols); % reshaping the constellations to fit the data
    [min_vector, decision_vector] = min(abs(channel_signal - x));   % building decision vector based on the minimum distance
    estimated_data = dec2bin(decision_vector - 1);  % getting the estimated binary data to compare later with the sent data
    estimated_data = estimated_data - '0';  % converting string to float
    reshaped_estimated_data = reshape(estimated_data', 1, no_bits); % reshape the estimated data
end

% QPSK (non-gray)
function [decision_vector_nongray, reshaped_estimated_data_nongray, min_vector_nongray, mapped_QPSK_nongray] = QPSK_nongray_demapper(no_symbols, no_bits, channel_signal_nongray, mapped_QPSK_nongray)
    x_nongray = repmat(mapped_QPSK_nongray, 1, no_symbols); % reshaping the constellations to fit the data
    [min_vector_nongray, decision_vector_nongray] = min(abs(channel_signal_nongray - x_nongray));   % building decision vector based on the minimum distance
    estimated_data_nongray = dec2bin(decision_vector_nongray - 1);  % getting the estimated binary data to compare later with the sent data
    estimated_data_nongray = estimated_data_nongray - '0';  % converting string to float
    reshaped_estimated_data_nongray = reshape(estimated_data_nongray', 1, no_bits); % reshape the estimated data
end

% 8PSK
function [decision_vector, reshaped_estimated_data, min_vector] = eight_PSK_demapper(no_symbols, no_bits, channel_signal, mapped_8PSK)
    x = repmat(mapped_8PSK, 1, no_symbols); % reshaping the constellations to fit the data
    [min_vector, decision_vector] = min(abs(channel_signal - x));   % building decision vector based on the minimum distance
    estimated_data = dec2bin(decision_vector - 1);  % getting the estimated binary data to compare later with the sent data
    estimated_data = estimated_data - '0';  % converting string to float
    reshaped_estimated_data = reshape(estimated_data', 1, no_bits); % reshape the estimated data
end

% 16QAM
function [decision_vector, reshaped_estimated_data, min_vector] = sixteen_QAM_demapper(no_symbols, no_bits, channel_signal, mapped_16QAM)
    x = repmat(mapped_16QAM, 1, no_symbols);    % reshaping the constellations to fit the data
    [min_vector, decision_vector] = min(abs(channel_signal - x));   % building decision vector based on the minimum distance
    estimated_data = dec2bin(decision_vector - 1);  % getting the estimated binary data to compare later with the sent data
    estimated_data = estimated_data - '0';  % converting string to float
    reshaped_estimated_data = reshape(estimated_data', 1, no_bits); % reshape the estimated data
end

%% BFSK Mapper Function
function [bits_per_symbol, total_symbols, baseband_signal] = BFSK_mapper(num_bits, input_data, time_vector, freq_0, freq_1)
    bits_per_symbol = 1;
    total_symbols = num_bits;
    baseband_signal = zeros(num_bits, length(time_vector));
    for i = 1:num_bits
        if input_data(i) == 0
            baseband_signal(i, :) = cos(2*pi*freq_0*time_vector);
        else
            baseband_signal(i, :) = cos(2*pi*freq_1*time_vector);
        end
    end
end

%% AWGN Channel + Demapper
function [estimated_data] = AWGN_channel_and_Demapper_BFSK(SNR_dB, baseband_signal, freq_0, freq_1, time_vector)
    average_energy = mean(sum(baseband_signal.^2, 2));
    estimated_data = zeros(size(baseband_signal,1), length(SNR_dB));
    for i = 1:length(SNR_dB)
        SNR = 10^(SNR_dB(i)/10);
        noise_power = average_energy / SNR;
        noise = sqrt(noise_power/2)*randn(size(baseband_signal));   % generating the AWGN
        received_signal = baseband_signal + noise;  % adding the noise
        % BFSK reciever (correlator and decision taker)
        correlation_0 = sum(received_signal .* cos(2*pi*freq_0*time_vector), 2);
        correlation_1 = sum(received_signal .* cos(2*pi*freq_1*time_vector), 2);
        estimated_data(:, i) = correlation_1 > correlation_0;
    end
end

%% BFSK PSD Simulation Function 
function BFSK_PSD_Simulation()
% BFSK_PSD_Simulation
% This function calculates and plots the simulated and theoretical 
% Power Spectral Density (PSD) for BFSK modulation.

% Generate random data (Ensemble)
num_bits_ensemble = 100;
num_realizations = 1000;
samples_per_bit = 5;
ensemble_data = randi([0, 1], num_realizations, num_bits_ensemble);
ensemble_data_rep = repelem(ensemble_data, 1, samples_per_bit);

sampling_rate = 100;                            % Sampling frequency (Hz)
sampling_period = 1/sampling_rate;              % Sampling Period
bit_duration = sampling_period * samples_per_bit; % Bit duration period  
time_vector = 0: sampling_period: bit_duration - 0.01;

TX_data = zeros(num_realizations, num_bits_ensemble * samples_per_bit);

% Mapping the ensemble data into BFSK baseband symbols
bit_energy = 1; % Bit energy
symbol_0 = sqrt((2 * bit_energy) / bit_duration); % Symbol representing '0'
symbol_1 = sqrt((2 * bit_energy) / bit_duration) * complex(cos((2 * pi/bit_duration) * time_vector), sin((2 * pi/bit_duration) * time_vector)); % Symbol representing '1'

count = 1;
for i = 1:size(TX_data, 1)
    for j = 1:size(TX_data, 2)
        if ensemble_data_rep(i, j) == 0
            TX_data(i, j) = symbol_0;       
        else
            if count > samples_per_bit
                count = 1;
            end
            TX_data(i, j) = symbol_1(count);
            count = count + 1;
        end
    end
end

% Calculate the statistical Autocorrelation Function
stat_ACF = zeros(1, num_bits_ensemble * samples_per_bit);
N = length(stat_ACF);

for tau = (-N/2 + 1):(N/2)
    stat_ACF(tau + N/2) = sum(conj(TX_data(:, N/2)) .* TX_data(:, N/2 + tau)) / num_realizations;
end

% Calculate the PSD of the BFSK (Simulated & Theoretical)
PSD_BFSK_simulated = abs(fftshift(fft(stat_ACF)));
freq_range = (-N/2:N/2-1) * (sampling_rate/N);        % Frequency range before normalization
freq_range_norm = (-N/2:N/2-1) * (sampling_rate/N) * bit_duration; % Frequency range after normalization

delta1 = abs(freq_range) < 0.01;  
delta2 = abs(freq_range - 1/bit_duration) < 0.01;

PSD_Theoretical = (2 * bit_energy/bit_duration) * (delta1 + delta2) + ...
    (8 * bit_energy * cos(pi * bit_duration * (freq_range - 0.5/bit_duration)).^2) ./ (pi^2 * (4 * bit_duration^2 * (freq_range - 0.5/bit_duration).^2 - 1).^2);

% Plotting the results
figure;
plot(freq_range_norm, PSD_Theoretical, 'r', 'LineWidth', 1);
hold on;
plot(freq_range_norm, (PSD_BFSK_simulated/sampling_rate)/(2 * bit_energy), 'b', 'LineWidth', 1);
title('PSD of BFSK Signal');
xlabel('Normalized Frequency "fTb"');
ylabel('Normalized PSD, S_B(F)/2E_b');
legend('PSD of BFSK (Theoretical)', 'PSD of BFSK (Simulated)');
ylim([0 2]);
xlim([-2.5 2.5]);
grid on;

end
%% BFSK Constellation
function BFSK_Constellation(Tb,no_bits,t,Delta_f)

Eb = 1;                   % Energy per bit

% Baseband Equivalent Signals
S0 = sqrt(2*Eb/Tb) * ones(1, no_bits);                     % Constant signal for bit 0
S1 = sqrt(2*Eb/Tb) * exp(1j*2*pi*Delta_f*t);               % Rotating phasor for bit 1

% Sample at the end of Tb (final point)
point0 = S0(end);
point1 = S1(end);

% Plot Constellation
figure;
plot(real(point0), imag(point0), 'bo', 'MarkerSize',10, 'LineWidth',2); hold on;
plot(real(point1), imag(point1), 'ro', 'MarkerSize',10, 'LineWidth',2);

% Axes
plot([-2 2], [0 0], 'k--'); % Real axis
plot([0 0], [-2 2], 'k--'); % Imag axis

grid on;
axis equal;
xlim([-2 2]);
ylim([-2 2]);
xlabel('In-phase (I)');
ylabel('Quadrature (Q)');
title('Constellation Diagram of BFSK (Baseband Equivalent)');
legend('Bit 0','Bit 1');

end

