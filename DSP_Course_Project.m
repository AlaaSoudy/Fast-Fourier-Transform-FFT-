%DSP Course Project: Recursive FFT Implementation and Display with Plots
%Author: Alaa Soudy Ibrahim Ibrahim
%Section: 5

clear; clc; close all;

%% FFT function (not using built-in fft)
function X = myfft(x)
    N = length(x);
   
    % Base case: if only 1 point, return it as is
    if N == 1
        X = x;
        return;
    end
    
    % Split into even and odd indexed parts
    even = myfft(x(1:2:end));  % Even indices: x[0], x[2], x[4], ...
    odd  = myfft(x(2:2:end));  % Odd indices:  x[1], x[3], x[5], ...
    
    % Create rotation factors (twiddle factors)
    % W = exp(-j*2*pi*k/N) where k = 0, 1, ..., N/2-1
    % These are complex numbers on the unit circle
    k = 0:N/2-1;
    W = exp(-1i*2*pi*k/N);  %Twiddle Factor
    
    % Combine results 
    X = zeros(1,N);
    X(1:N/2)   = even + W .* odd;   % First half
    X(N/2+1:N) = even - W .* odd;   % Second half
end

%% Main Program
% Define input signals
x4 = [0, 8, 6, 0];           % 4-point signal, N=4
x8 = [2, 2, 2, 5, 0, 8, 6, 0]; % 8-point signal, N=8

% List of signals to process
signals = {x4, x8};
Ns = [4, 8];  % Signal lengths

for idx = 1:2
    x = signals{idx};  % Current signal
    N = Ns(idx);       % Its length
    
    % Compute FFT using our function
    X = myfft(x);
    
    %% Plot input signal
    figure;
    stem(0:N-1, x, 'filled');
    title(['Input Signal (N=' num2str(N) ')']);
    xlabel('n'); ylabel('x[n]');
    grid on;
    
    %% Plot magnitude spectrum
    figure;
    stem(0:N-1, abs(X), 'filled');
    title(['FFT Magnitude (N=' num2str(N) ')']);
    xlabel('k'); ylabel('|X(k)|');
    grid on;
    
    %% Plot phase spectrum
    figure;
    stem(0:N-1, angle(X), 'filled');
    title(['FFT Phase (N=' num2str(N) ')']);
    xlabel('k'); ylabel('Phase (rad)');
    grid on;
    
    %% Display and verify results
    disp(['--- N=' num2str(N) ' ---'])
     showFFT(x, X);
    verifyfft(x, X);
    disp('-------------------------')
end

%% Function to display FFT results in nice format
function showFFT(x, X)
    % Display each input-output pair
    for n = 0:length(x)-1
        re = real(X(n+1));  % Real part
        im = imag(X(n+1));  % Imaginary part
        
        % Format based on number type
        if abs(im) < 1e-10
            fprintf('x(%d) = %.4f -> FFT = %.4f\n', n, x(n+1), re);
        elseif abs(re) < 1e-10
            fprintf('x(%d) = %.4f -> FFT = %.4fi\n', n, x(n+1), im);
        else
            fprintf('x(%d) = %.4f -> FFT = %.4f%+.4fi\n', ...
                    n, x(n+1), re, im);
        end
    end
    
    % Display complete FFT result as array
    s = '(';
    for n = 1:length(X)
        re = real(X(n));
        im = imag(X(n));
        
        if abs(im) < 1e-10
            s = [s, sprintf(' %.4f', re)];        % Pure real
        elseif abs(re) < 1e-10
            s = [s, sprintf(' %.4fi', im)];       % Pure imaginary
        else
            s = [s, sprintf(' %.4f%+.4fi', re, im)];  % Complex
        end
        
        if n ~= length(X)
            s = [s, ','];
        end
    end
    s = [s, ' )'];
    disp(['FFT Result: ', s])
end

%% Function to verify results against MATLAB's built-in fft
function verifyfft(x, X)
    % Get MATLAB's result for comparison
    X_matlab = fft(x);
    
    % Calculate maximum difference between results
    error = max(abs(X - X_matlab));
    
    % Display error and verification result
    fprintf('Maximum error compared to MATLAB fft: %e\n', error);
    if error < 1e-10
        disp('FFT implementation is correct!');
    else
        disp('Warning: FFT results differ from MATLAB fft');
    end
end