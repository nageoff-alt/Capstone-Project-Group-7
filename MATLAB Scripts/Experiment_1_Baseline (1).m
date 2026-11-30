clear;
clc;
close all;

%{
Set random seed to ensure reproducible simulation results
rng(42);
----------------------------------------------------------------
Capstone Project 2: Modeling Forest Fire Spread
Approach: Cellular Automata
Group Members: Aminah Bashir
             : Ikigu Elizabeth 
             : Geoffrey Kiiti

 Experiment 1: Baseline - 85 Forest Density with Eastward Wind
 ----------------------------------------------------------------
%}

% Name of this experiment
experiment_name = 'Baseline_85_Wind';

% -------------------------------------------------------------------------
% 1. GRID SETUP AND INITIAL FOREST
% -------------------------------------------------------------------------

% Define the size and resolution of the forest grid
rows = 100; % number of rows
cols = 100; % number of columns
steps = 300; % maximum number of simulation time steps

% The forest uses numbers to represent the condition of each cell:
% 0 = Healthy tree (dominant state)
% 1 = Burning tree
% 2 = Burnt ground
% 3 = Empty space where there is no tree

% Start by creating a forest where all cells contain healthy trees
forest = zeros(rows, cols);

% Create a forest with approximately 85% tree density (15% empty spaces)
forest(rand(rows, cols) >= 0.85) = 3;

% Small cluster of initial burning trees (fire source)
forest(49:51, 49:51) = 1;

burn_timer = zeros(rows, cols); % how long each cell has burned
burn_timer(forest == 1) = 1; % initial fire starts at age 1

% -------------------------------------------------------------------------
% 2. FIRE SPREAD RULES
% -------------------------------------------------------------------------

ignition_threshold = 2; % tree ignites with >= 2 burning neighbours
p_spread = 0.85; % probability of ignition once threshold is met
burn_duration = 5; % steps a tree burns before becoming burnt

% -------------------------------------------------------------------------
% 3. ENVIRONMENTAL FACTORS
% -------------------------------------------------------------------------

% Wind blows toward the East.
% Downwind (East) neighbours get a probability boost.
% Set wind_factor = 0.3

wind_factor = 0.3;

% -------------------------------------------------------------------------
% 4. SET UP THE FIGURE (VISUALIZATION)
% -------------------------------------------------------------------------

% Open a new figure to display the forest
figure;

colormap([0 0.8 0;        % 0 = Healthy → green
          1 0.4 0;        % 1 = Burning → orange
          0.2 0.2 0.2;    % 2 = Burnt → dark grey
          1 1 1]);        % 3 = Empty → white

caxis([0 3]);

colorbar('Ticks',[0 1 2 3], ...
    'TickLabels',{'Healthy','Burning','Burnt','Empty'});

axis equal tight;
xlabel('Columns');
ylabel('Rows');

% -------------------------------------------------------------------------
% 5. TRACKING ARRAYS
% -------------------------------------------------------------------------

healthy_count = zeros(steps,1);
burning_count = zeros(steps,1);
burnt_count   = zeros(steps,1);

% -------------------------------------------------------------------------
% 6. MAIN SIMULATION LOOP
% -------------------------------------------------------------------------

for t = 1:steps

    % Display current forest state
    imagesc(forest);
    title(sprintf('Forest Fire Simulation - Time Step: %d', t));
    axis equal tight;
    drawnow;

    % Save animation frames for the report
    if mod(t,20) == 0
        saveas(gcf, sprintf('%s_frame_%03d.png', experiment_name, t));
    end

    % Copy for simultaneous update
    next_forest = forest;
    next_timer  = burn_timer;

    % Sweep every cell
    for i = 1:rows
        for j = 1:cols

            % Rule A: Burning tree ages, then becomes burnt
            if forest(i,j) == 1

                next_timer(i,j) = burn_timer(i,j) + 1;

                if next_timer(i,j) > burn_duration
                    next_forest(i,j) = 2; % burnt after burn duration
                end
            end

            % Rule B: Healthy tree may ignite
            if forest(i,j) == 0

                % Count burning neighbours (Moore neighbourhood = 8 cells)
                % and how many are to the West (upwind side)

                burning_neighbors  = 0;
                downwind_neighbors = 0;

                for di = -1:1
                    for dj = -1:1

                        if di == 0 && dj == 0
                            continue;
                        end

                        ni = i + di;
                        nj = j + dj;

                        if ni >= 1 && ni <= rows && nj >= 1 && nj <= cols

                            if forest(ni,nj) == 1

                                burning_neighbors = burning_neighbors + 1;

                                if nj < j
                                    downwind_neighbors = downwind_neighbors + 1;
                                end
                            end
                        end
                    end
                end

                % Ignite only if threshold is met.
                % Wind increases the probability of fire spreading East.

                if burning_neighbors >= ignition_threshold

                    current_p = p_spread;

                    if downwind_neighbors > 0
                        current_p = min(1, current_p + wind_factor);
                    end

                    if rand() < current_p
                        next_forest(i,j) = 1;
                        next_timer(i,j)  = 1;
                    end
                end
            end

            % States 2 (burnt) and 3 (empty) never change

        end
    end

    % Commit updates
    forest     = next_forest;
    burn_timer = next_timer;

    % Record counts
    healthy_count(t) = sum(forest(:) == 0);
    burning_count(t) = sum(forest(:) == 1);
    burnt_count(t)   = sum(forest(:) == 2);

    % Stop early if fire dies out
    if ~any(forest(:) == 1)
        disp(['Fire stopped naturally at time step: ', num2str(t)]);
        break;
    end

    pause(0.05);

end

% -------------------------------------------------------------------------
% 7. RESULTS PLOT AND SUMMARY
% -------------------------------------------------------------------------

figure;

plot(1:t, healthy_count(1:t), 'g', 'LineWidth', 2);
hold on;

plot(1:t, burning_count(1:t), 'r', 'LineWidth', 2);

plot(1:t, burnt_count(1:t), 'k', 'LineWidth', 2);

title('Changes in Forest Conditions Over Time');
xlabel('Time Step');
ylabel('Number of Cells');

legend('Healthy Trees','Burning Trees','Burnt Trees');

grid on;
hold off;

% Save the results graph using the experiment name
saveas(gcf, sprintf('%s_results_plot.png', experiment_name));

% -------------------------------------------------------------------------
% 8. PRINT SUMMARY STATISTICS
% -------------------------------------------------------------------------

fprintf('\n---- Final statistics ----\n');

fprintf('Experiment:         %s\n', experiment_name);
fprintf('Simulation ran for: %d steps\n', t);
fprintf('Healthy trees:      %d\n', sum(forest(:)==0));
fprintf('Burning trees:      %d\n', sum(forest(:)==1));
fprintf('Burnt cells:        %d\n', sum(forest(:)==2));
fprintf('Empty spaces:       %d\n', sum(forest(:)==3));

fprintf('Burnt fraction:     %.1f%% of the grid\n', ...
    100 * sum(forest(:)==2) / (rows*cols));
