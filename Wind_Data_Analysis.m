%Calculation for M2 Buoy
disp('Calculation for M2 Buoy ');
% Reading the Excel file
data = readtable('Irish Marine Weather Buoy Dataset (5 Years) - M2 Buoy.xlsx', 'VariableNamingRule', 'preserve');

% Renaming columns for easier access
data.Properties.VariableNames = {'Time', 'WindSpeed'};

% Removing rows with missing values
data = rmmissing(data);

% Converting time column to datetime format
data.Time = datetime(data.Time, 'InputFormat', 'yyyy-MM-dd''T''HH:mm:ss''Z''', 'TimeZone', 'UTC');

% Ensuring WindSpeed is numeric and converting from knots to m/s
data.WindSpeed = str2double(string(data.WindSpeed)) * 0.51444;
data = rmmissing(data); % Removing invalid conversions

% Extracting Year and Month
data.Year = year(data.Time);
data.Month = month(data.Time);

% Filtering the data for the year 2022 only
data2022 = data(data.Year == 2022, :);

% Creating a unique list of months present in 2022
uniqueMonths2022 = unique(data2022.Month);

% Generating all possible months (1 to 12)
allMonths = (1:12)'; 

% Finding missing months by set difference
missingMonths = setdiff(allMonths, uniqueMonths2022);

% Converting numerical month to month names for more readable output
missingMonthNames = month(datetime(2022, missingMonths, 1), 'name');

% Displaying missing months if any
if ~isempty(missingMonths)
    disp('Missing data for the following months in the year 2022:');
    disp(missingMonthNames);
else
    disp('No monthly data is missing for the year 2022.');
end

% Computing mean and standard deviation of wind speed in m/s
mean_wind_speed = mean(data.WindSpeed);
std_wind_speed = std(data.WindSpeed);
disp(['M2 Buoy: Mean Wind Speed: ', num2str(mean_wind_speed), ' m/s']);
disp(['M2 Buoy: Standard Deviation: ', num2str(std_wind_speed), ' m/s']);

% Calculating wind power density (W/m^2)
rho = 1.225; % Air density in kg/m^3 (standard atmospheric conditions)
power_density = 0.5 * rho * (mean_wind_speed).^3;
disp(['M2 Buoy: Mean Wind Power Density: ', num2str(power_density), ' W/m^2']);

% Plotting Wind Speed vs Time for full dataset
figure;
plot(data.Time, data.WindSpeed, 'b-', 'LineWidth', 0.9);
grid on;
xlabel('Time (hours)');
ylabel('Wind Speed (m/s)');
title('M2 Buoy : Wind Speed Variation Over Time');

% Computing weekly average wind speed
data.Week = dateshift(data.Time, 'start', 'week');
weekly_avg = varfun(@mean, data, 'InputVariables', 'WindSpeed', 'GroupingVariables', 'Week');

% Plotting Weekly Average Wind Speed
figure;
plot(weekly_avg.Week, weekly_avg.mean_WindSpeed, 'r-', 'LineWidth', 1);
grid on;
xlabel('Time (hours)');
ylabel('Weekly Average Wind Speed (m/s)');
title('M2 Buoy : Weekly Average Wind Speed Over the Year');

% Automatically calculate number of bins using cube root rule (Manwell et al., 2009)
n = numel(data.WindSpeed);  % Number of observations
num_bins = ceil(n^(1/3));   % Cube root rule for optimal bin count

% Perform statistical analysis using computed number of bins
[counts, bin_edges] = histcounts(data.WindSpeed, num_bins, 'Normalization', 'pdf');
bin_centers = (bin_edges(1:end-1) + bin_edges(2:end)) / 2;

% Plot Probability Density Function (PDF)
figure;
bar(bin_centers, counts, 'FaceColor', 'c', 'EdgeColor', 'b');
grid on;
xlabel('Wind Speed (m/s)');
ylabel('Probability Density');
title('M2 Buoy: Probability Density Function of Wind Speed');

% Fitting Rayleigh distribution
sigma_rayleigh = mean_wind_speed * sqrt(2/pi);
x_rayleigh = linspace(min(data.WindSpeed), max(data.WindSpeed), 100);
pdf_rayleigh = (x_rayleigh ./ sigma_rayleigh^2) .* exp(-x_rayleigh.^2 / (2 * sigma_rayleigh^2));

% Displaying Weibull parameters
disp(['M2 Buoy : Weibull Shape Parameter k: ', num2str(k)]);
disp(['M2 Buoy : Weibull Scale Parameter c: ', num2str(c)]);

% Fitting Weibull distribution using Least Squares Estimation (alternative to wblfit)
weibull_fun = @(params, x) (params(1) / params(2)) * (x / params(2)).^(params(1) - 1) .* exp(-(x / params(2)).^params(1));
weibull_params0 = [1, mean_wind_speed]; % Initial guess
weibull_params = lsqcurvefit(weibull_fun, weibull_params0, bin_centers, counts);
k_weibull = (std_wind_speed / mean_wind_speed)^-1.086; % Shape parameter
lambda_weibull = mean_wind_speed / gamma(1 + 1/k); % Scale parameter
x_weibull = linspace(min(data.WindSpeed), max(data.WindSpeed), 100);
pdf_weibull = weibull_fun([k_weibull, lambda_weibull], x_weibull);

% Plotting Rayleigh and Weibull distributions with the PDF
figure;
bar(bin_centers, counts, 'FaceColor', 'c', 'EdgeColor', 'b', 'FaceAlpha', 0.5);
hold on;
plot(x_rayleigh, pdf_rayleigh, 'r-', 'LineWidth', 2, 'DisplayName', 'Rayleigh Distribution');
plot(x_weibull, pdf_weibull, 'g-', 'LineWidth', 2, 'DisplayName', 'Weibull Distribution');
legend;
grid on;
xlabel('Wind Speed (m/s)');
ylabel('Probability Density');
title('M2 Buoy : Comparison of Wind Speed Distributions');
hold off;

% --- TURBINE POWER CURVE FROM MANUFACTURER ---

cut_in_speed    = 3.5;   
rated_speed     = 14;    
cut_off_speed   = 25;    
rated_power     = 10000; 

Speed_data      = [3.5	4	4.5	5	5.5	6	6.5	7	7.5	8	8.5	9	9.5	10	10.5	11	11.5	12	12.5	13	13.5	14	14.5	15 ...
            15.5	16	16.5	17	17.5	18	18.5	19	19.5	20	20.5	21	21.5	22	22.5	23	23.5	24	24.5	25]; % m/s
Power_data      = [94	209	480	801	1240	1713	2310	2920	3625	4333	5265	6201	7150	8092	8800	9299	9620 ...
            9824	9910	9962	9990	10000	10000	10000	10000	10000	10000	10000	10000	10000	10000	10000	10000	10000 ...
            10000	10000	10000	10000	10000	10000	10000	10000	10000	10000]; % kW

power_curve     = @(v) (v < cut_in_speed | v >= cut_off_speed) * 0 + ...
                   (v >= cut_in_speed & v < cut_off_speed) .* interp1(Speed_data, Power_data, v, 'pchip');
% Wind Turbine Power Curve - Bar Graph
figure;
plot(Speed_data, Power_data, 'k'); % Bar plot 
xlabel('Wind Speed (m/s)');
ylabel('Power Output (kW)');
title('Siemens-Gamesa SG 10.0-193 DD Power Curve');
grid on;
xlim([min(Speed_data), max(Speed_data)]); % Adjust x-axis limits
ylim([0, max(Power_data) * 1.1]); % Slightly extend y-axis for visibility
set(gca, 'FontSize', 12); % Improve readability

ref_height = 4.5;  % measured data is at 4.5m height
target_height = 100;  % desired height for turbine deployment

h_hub = 100;
    h_ref = 4.5;
    z0    = 0.001;
    alpha = 0.096*log10(z0) + 0.016*(log10(z0))^2 + 0.24;
    
    data.WindSpeed_100m_power   = data.WindSpeed.*(h_hub/h_ref).^alpha;
    mean_speed_100m_power       = mean(data.WindSpeed_100m_power);
    
    data.WindSpeed_100m_log     = data.WindSpeed.*(log(h_hub/z0)./log(h_ref/z0));
    mean_speed_100m_log         = mean(data.WindSpeed_100m_log);
    
    figure;
    plot(data.Time, data.WindSpeed_100m_power, 'r-', 'DisplayName','Power Law');
    hold on;
    plot(data.Time, data.WindSpeed_100m_log,   'b-', 'DisplayName','Log Law');
    xlabel('Time (hours)','FontSize',12);
    ylabel('Wind Speed (m/s)','FontSize',12);
    title('Power law log law estimation over 100m');
    legend('FontSize',10);
    grid on;
datetick('x','keeplimits');
hold off;

% Power Law adjustment
data.WindSpeed_100m_power = data.WindSpeed .* (target_height / ref_height).^alpha;

% Log Law adjustment
data.WindSpeed_100m_log = data.WindSpeed .* ...
    (log(target_height / z0) ./ log(ref_height / z0));

% Displaying results
mean_power_100m = mean(data.WindSpeed_100m_power);
mean_log_100m = mean(data.WindSpeed_100m_log);

disp(['M2: Estimated Mean Wind Speed at 100m (Power Law, alpha = ', num2str(alpha), '): ', ...
    num2str(mean_power_100m), ' m/s']);
disp(['M2: Estimated Mean Wind Speed at 100m (Log Law, z0 = ', num2str(z0), ' m): ', ...
    num2str(mean_log_100m), ' m/s']);

% Estimate power output for M2 Buoy wind speed value in the dataset
data.EstimatedPower_kW = arrayfun(power_curve, data.WindSpeed_100m_power); % in kW

% Compute average estimated power output
mean_estimated_power = mean(data.EstimatedPower_kW);

% Estimate power output for M2 Buoy wind speed value in the dataset
data.Estimatedlog_kW = arrayfun(power_curve, data.WindSpeed_100m_log); % in kW

% Compute average estimated power output
mean_estimated_log = mean(data.Estimatedlog_kW);

% Display results
disp(['M2 Buoy: Estimated Mean Power Output (from supplier curve): ', num2str(mean_estimated_power), ' kW']);

% Optional: weekly average power
weekly_power = varfun(@mean, data, 'InputVariables', 'EstimatedPower_kW', 'GroupingVariables', 'Week');
figure;
plot(weekly_power.Week, weekly_power.mean_EstimatedPower_kW, 'k-', 'LineWidth', 1.2);
xlabel('Week');
ylabel('Weekly Avg Estimated Power (kW)');
title('M2 Buoy: Weekly Average Power Output (Supplier Power Curve)');
grid on;

% Calculate turbine power output for each wind speed sample
data.PowerOutput_power = power_curve(data.WindSpeed_100m_power); % in kW
data.PowerOutput_log = power_curve(data.WindSpeed_100m_log); % in kW

% Determine operational hours
operational_indices_power = data.WindSpeed_100m_power >= cut_in_speed & data.WindSpeed_100m_power < cut_off_speed;
operational_indices_log = data.WindSpeed_100m_log >= cut_in_speed & data.WindSpeed_100m_log < cut_off_speed;
operational_hours_power = sum(operational_indices_power); % Assuming 1 sample per hour
op_time_power  = mean(data.WindSpeed_100m_power >= cut_in_speed & data.WindSpeed_100m_power < cut_off_speed) * 100; % % time operational
operational_hours_log = sum(operational_indices_log); % Assuming 1 sample per hour
op_time_log  = mean(data.WindSpeed_100m_log >= cut_in_speed & data.WindSpeed_100m_log < cut_off_speed) * 100; % % time operational

% Calculate total annual energy production in MWh
annual_energy_MWh_power = (mean_estimated_power*24*365) / 1000; % Convert kWh to MWh
annual_energy_MWh_log = (mean_estimated_log*24*365) / 1000; % Convert kWh to MWh

% Display results
fprintf('M2 Buoy : Total operational hours in the year (using Power Law) : %.0f hours\n', operational_hours_power);
fprintf('M2 Buoy : Total percentage of operational hours in the year (using Power Law) : %.0f \n', op_time_power);
fprintf('M2 Buoy : Estimated annual energy production (using Power Law) : %.2f MWh\n', annual_energy_MWh_power);

fprintf('M2 Buoy : Total operational hours in the year (using Log Law) : %.0f hours\n', operational_hours_log);
fprintf('M2 Buoy : Total percentage of operational hours in the year (using Log Law) : %.0f \n', op_time_log);
fprintf('M2 Buoy : Estimated annual energy production: (using Log Law): %.2f MWh\n', annual_energy_MWh_log);

%% Calculation for M4 Buoy
disp('Calculation for M4 Buoy ');
% Reading the Excel file
data = readtable('Irish Marine Weather Buoy Dataset (5 Years) - M4 Buoy.xlsx', 'VariableNamingRule', 'preserve');

% Renaming columns for easier access
data.Properties.VariableNames = {'Time', 'WindSpeed'};

% Removing rows with missing values
data = rmmissing(data);

% Converting time column to datetime format
data.Time = datetime(data.Time, 'InputFormat', 'yyyy-MM-dd''T''HH:mm:ss''Z''', 'TimeZone', 'UTC');

% Ensuring WindSpeed is numeric and converting from knots to m/s
data.WindSpeed = str2double(string(data.WindSpeed)) * 0.51444;
data = rmmissing(data); % Remove invalid conversions

% Extracting Year and Month
data.Year = year(data.Time);
data.Month = month(data.Time);

% Filtering the data for the year 2020 only
data2020 = data(data.Year == 2020, :);

% Creating a unique list of months present in 2020
uniqueMonths2022 = unique(data2020.Month);

% Generating all possible months (1 to 12)
allMonths = (1:12)'; 

% Finding missing months by set difference
missingMonths = setdiff(allMonths, uniqueMonths2022);

% Converting numerical month to month names for more readable output
missingMonthNames = month(datetime(2020, missingMonths, 1), 'name');

% Displaying missing months if any
if ~isempty(missingMonths)
    disp('Missing data for the following months in the year 2020:');
    disp(missingMonthNames);
else
    disp('No monthly data is missing for the year 2020.');
end

% Computing mean and standard deviation of wind speed in m/s
mean_wind_speed = mean(data.WindSpeed);
std_wind_speed = std(data.WindSpeed);
disp(['M4 Buoy : Mean Wind Speed: ', num2str(mean_wind_speed), ' m/s']);
disp(['M4 Buoy : Standard Deviation: ', num2str(std_wind_speed), ' m/s']);

% Calculating wind power density (W/m^2)
rho = 1.225; % Air density in kg/m^3 (standard atmospheric conditions)
power_density = 0.5 * rho * (mean_wind_speed).^3;
disp(['M4 Buoy : Mean Wind Power Density: ', num2str(power_density), ' W/m^2']);

% Plotting Wind Speed vs Time for full dataset
figure;
plot(data.Time, data.WindSpeed, 'b-', 'LineWidth', 0.9);
grid on;
xlabel('Time (hours)');
ylabel('Wind Speed (m/s)');
title('M4 Buoy : Wind Speed Variation Over Time');

% Computing weekly average wind speed
data.Week = dateshift(data.Time, 'start', 'week');
weekly_avg = varfun(@mean, data, 'InputVariables', 'WindSpeed', 'GroupingVariables', 'Week');

% Plotting Weekly Average Wind Speed
figure;
plot(weekly_avg.Week, weekly_avg.mean_WindSpeed, 'r-', 'LineWidth', 1);
grid on;
xlabel('Time (hours)');
ylabel('Weekly Average Wind Speed (m/s)');
title('M4 Buoy : Weekly Average Wind Speed Over the Year');

% Automatically calculate number of bins using cube root rule (Manwell et al., 2009)
n = numel(data.WindSpeed);
num_bins = ceil(n^(1/3));  % Cube root rule for number of bins

% Perform statistical analysis
[counts, bin_edges] = histcounts(data.WindSpeed, num_bins, 'Normalization', 'pdf');
bin_centers = (bin_edges(1:end-1) + bin_edges(2:end)) / 2;

% Plot Probability Density Function (PDF)
figure;
bar(bin_centers, counts, 'FaceColor', 'c', 'EdgeColor', 'b');
grid on;
xlabel('Wind Speed (m/s)');
ylabel('Probability Density');
title('M4 Buoy: Probability Density Function of Wind Speed');

% Fitting Rayleigh distribution
sigma_rayleigh = mean_wind_speed * sqrt(2/pi);
x_rayleigh = linspace(min(data.WindSpeed), max(data.WindSpeed), 100);
pdf_rayleigh = (x_rayleigh ./ sigma_rayleigh^2) .* exp(-x_rayleigh.^2 / (2 * sigma_rayleigh^2));

% Weibull parameters calculation
k = (std_wind_speed / mean_wind_speed)^-1.086;  % Shape parameter
c = mean_wind_speed / gamma(1 + 1/k);           % Scale parameter

% Fitting Weibull distribution using Least Squares Estimation (alternative to wblfit)
weibull_fun = @(params, x) (params(1) / params(2)) * (x / params(2)).^(params(1) - 1) .* exp(-(x / params(2)).^params(1));
weibull_params0 = [1, mean_wind_speed]; % Initial guess
weibull_params = lsqcurvefit(weibull_fun, weibull_params0, bin_centers, counts);
k_weibull = (std_wind_speed / mean_wind_speed)^-1.086; % Shape parameter
lambda_weibull = mean_wind_speed / gamma(1 + 1/k); % Scale parameter
x_weibull = linspace(min(data.WindSpeed), max(data.WindSpeed), 100);
pdf_weibull = weibull_fun([k_weibull, lambda_weibull], x_weibull);

% Plotting Rayleigh and Weibull distributions with the PDF
figure;
bar(bin_centers, counts, 'FaceColor', 'c', 'EdgeColor', 'b', 'FaceAlpha', 0.5);
hold on;
plot(x_rayleigh, pdf_rayleigh, 'r-', 'LineWidth', 2, 'DisplayName', 'Rayleigh Distribution');
plot(x_weibull, pdf_weibull, 'g-', 'LineWidth', 2, 'DisplayName', 'Weibull Distribution');
legend;
grid on;
xlabel('Wind Speed (m/s)');
ylabel('Probability Density');
title('M4 Buoy : Comparison of Wind Speed Distributions');
hold off;

ref_height = 4.5;  % measured data is at 4.5m height
target_height = 100;  % desired height for turbine deployment

h_hub = 100;
    h_ref = 4.5;
    z0    = 0.001;
    alpha = 0.096*log10(z0) + 0.016*(log10(z0))^2 + 0.24;
    
    data.WindSpeed_100m_power   = data.WindSpeed.*(h_hub/h_ref).^alpha;
    mean_speed_100m_power       = mean(data.WindSpeed_100m_power);
    
    data.WindSpeed_100m_log     = data.WindSpeed.*(log(h_hub/z0)./log(h_ref/z0));
    mean_speed_100m_log         = mean(data.WindSpeed_100m_log);
    
    figure;
    plot(data.Time, data.WindSpeed_100m_power, 'r-', 'DisplayName','Power Law');
    hold on;
    plot(data.Time, data.WindSpeed_100m_log,   'b-', 'DisplayName','Log Law');
    xlabel('Time (hours)','FontSize',12);
    ylabel('Wind Speed (m/s)','FontSize',12);
    title('Power law log law estimation over 100m');
    legend('FontSize',10);
    grid on;
datetick('x','keeplimits');
hold off;

% Power Law adjustment
data.WindSpeed_100m_power = data.WindSpeed .* (target_height / ref_height).^alpha;

% Log Law adjustment
data.WindSpeed_100m_log = data.WindSpeed .* ...
    (log(target_height / z0) ./ log(ref_height / z0));

% Displaying results
mean_power_100m = mean(data.WindSpeed_100m_power);
mean_log_100m = mean(data.WindSpeed_100m_log);

disp(['M4: Estimated Mean Wind Speed at 100m (Power Law, alpha = ', num2str(alpha), '): ', ...
    num2str(mean_power_100m), ' m/s']);
disp(['M4: Estimated Mean Wind Speed at 100m (Log Law, z0 = ', num2str(z0), ' m): ', ...
    num2str(mean_log_100m), ' m/s']);

% Estimate power output for M4 Buoy wind speed value in the dataset
data.EstimatedPower_kW = arrayfun(power_curve, data.WindSpeed_100m_power); % in kW

% Compute average estimated power output
mean_estimated_power = mean(data.EstimatedPower_kW);

% Estimate power output for M4 Buoy wind speed value in the dataset
data.Estimatedlog_kW = arrayfun(power_curve, data.WindSpeed_100m_log); % in kW

% Compute average estimated power output
mean_estimated_log = mean(data.Estimatedlog_kW);

% Display results
disp(['M4 Buoy: Estimated Mean Power Output (from supplier curve): ', num2str(mean_estimated_power), ' kW']);

% Optional: weekly average power
weekly_power = varfun(@mean, data, 'InputVariables', 'EstimatedPower_kW', 'GroupingVariables', 'Week');
figure;
plot(weekly_power.Week, weekly_power.mean_EstimatedPower_kW, 'k-', 'LineWidth', 1.2);
xlabel('Week');
ylabel('Weekly Avg Estimated Power (kW)');
title('M4 Buoy: Weekly Average Power Output (Supplier Power Curve)');
grid on;

% Calculate turbine power output for each wind speed sample
data.PowerOutput_power = power_curve(data.WindSpeed_100m_power); % in kW
data.PowerOutput_log = power_curve(data.WindSpeed_100m_log); % in kW

% Determine operational hours
operational_indices_power = data.WindSpeed_100m_power >= cut_in_speed & data.WindSpeed_100m_power < cut_off_speed;
operational_indices_log = data.WindSpeed_100m_log >= cut_in_speed & data.WindSpeed_100m_log < cut_off_speed;
operational_hours_power = sum(operational_indices_power); % Assuming 1 sample per hour
op_time_power  = mean(data.WindSpeed_100m_power >= cut_in_speed & data.WindSpeed_100m_power < cut_off_speed) * 100; % % time operational
operational_hours_log = sum(operational_indices_log); % Assuming 1 sample per hour
op_time_log  = mean(data.WindSpeed_100m_log >= cut_in_speed & data.WindSpeed_100m_log < cut_off_speed) * 100; % % time operational

% Calculate total annual energy production in MWh
annual_energy_MWh_power = (mean_estimated_power*24*365) / 1000; % Convert kWh to MWh
annual_energy_MWh_log = (mean_estimated_log*24*365) / 1000; % Convert kWh to MWh

% Display results
fprintf('M4 Buoy : Total operational hours in the year (using Power Law) : %.0f hours\n', operational_hours_power);
fprintf('M4 Buoy : Total percentage of operational hours in the year (using Power Law) : %.0f \n', op_time_power);
fprintf('M4 Buoy : Estimated annual energy production (using Power Law) : %.2f MWh\n', annual_energy_MWh_power);

fprintf('M4 Buoy : Total operational hours in the year (using Log Law) : %.0f hours\n', operational_hours_log);
fprintf('M4 Buoy : Total percentage of operational hours in the year (using Log Law) : %.0f \n', op_time_log);
fprintf('M4 Buoy : Estimated annual energy production: (using Log Law): %.2f MWh\n', annual_energy_MWh_log);