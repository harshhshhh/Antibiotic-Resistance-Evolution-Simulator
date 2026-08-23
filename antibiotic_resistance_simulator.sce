//
// =========================================================================
// ANTIBIOTIC RESISTANCE EVOLUTION SIMULATOR
// A Scilab GUI application.
// Simulates a bacterial poplation under antibiotic pressure.
// Susceptible bacteria (blue) die at high rate when dosed; resistant
// mutnts (red) survive and reproduce, taking over the population --
// a live visual demo of natural selection driving antibiotic resistance.
//
// Controls:
//   - Dosage slider        : antibiotic cocentration (0-100%)
//   - Dosing frequency     : how often the antibiotic is applied
//   - Run                  : start/continue the simulation
//   - Reset                : reinitialize the population
// =========================================================================

clear;
clc;

// -------------------------------------------------------------------
// GLOBAL STATE
// -------------------------------------------------------------------
global positions;      // Nx2 matrix of (x,y) positions in the dish
global resistant;      // Nx1 vector: 0 = susceptible, 1 = resistant
global generation;     // current generation counter
global history_pct;    // vector tracking % resistant over time
global isRunning;      // flag to allow Stop to break the run loop
global N_MAX;          // carrying capacity of the dish
global mutation_rate;  // tunable via slider
global alerted;        // has the 90%-resistant alert already fired this run
global switch_gens;    // generations at which the drug was switched
global fig_plots;      // handle to the plots-only window
global fig_controls;   // handle to the controls-only window

N_MAX = 150;
DISH_SIZE = 10;
INITIAL_RESISTANT_FRAC = 0.02;   // 2% start out resistant
mutation_rate = 0.01;            // chance a susceptible offspring mutates (tunable)
alerted = %f;
switch_gens = [];

// -------------------------------------------------------------------
// INITIALIZE POPULATION
// -------------------------------------------------------------------
function init_population()
    global positions resistant generation history_pct N_MAX alerted switch_gens;
    positions = rand(N_MAX, 2) * DISH_SIZE;
    resistant = zeros(N_MAX, 1);
    n_resistant_start = max(1, round(N_MAX * INITIAL_RESISTANT_FRAC));
    idx = grand(1, "prm", (1:N_MAX)');   // random permutation
    resistant(idx(1:n_resistant_start)) = 1;
    generation = 0;
    history_pct = [100 * sum(resistant) / N_MAX];
    alerted = %f;
    switch_gens = [];
endfunction

// -------------------------------------------------------------------
// DRAW CURRENT STATE (petri dish scatter + resistance trend line)
// -------------------------------------------------------------------
function draw_state()
    global positions resistant generation history_pct N_MAX alerted switch_gens fig_plots;

    scf(fig_plots);
    drawlater();
    clf();   // safe here -- this window has no uicontrols in it

    // --- Left panel: petri dish scatter plot ---
    subplot(1, 2, 1);
    susceptible_idx = find(resistant == 0);
    resistant_idx   = find(resistant == 1);

    if length(susceptible_idx) > 0 then
        plot(positions(susceptible_idx, 1), positions(susceptible_idx, 2), "b.");
    end
    if length(resistant_idx) > 0 then
        plot(positions(resistant_idx, 1), positions(resistant_idx, 2), "r.");
    end

    a = gca();
    a.data_bounds = [0, 0; 10, 10];
    a.axes_visible = ["off","off","off"];
    a.title.text = "Generation " + string(generation) + ...
                   "   (Blue = Susceptible, Red = Resistant)";
    a.title.font_size = 3;
    if length(susceptible_idx) > 0 & length(resistant_idx) > 0 then
        legend(["Susceptible", "Resistant"], 4);
    end

    // --- Right panel: % resistant over time ---
    subplot(1, 2, 2);
    plot(0:(length(history_pct)-1), history_pct, "r-o");
    a2 = gca();
    a2.data_bounds = [0, 0; max(20, generation+1), 100];
    n_total = size(resistant, 1);
    n_res   = sum(resistant);
    n_sus   = n_total - n_res;
    pct_now = history_pct($);
    a2.title.text = "Resistant Population Over Time";
    a2.x_label.text = "Generation";
    a2.y_label.text = "% Resistant";

    // Mark each drug-switch point with a dashed vertical line
    for k = 1:length(switch_gens)
        sg = switch_gens(k);
        plot([sg, sg], [0, 100], "k--");
    end

    // Live stats readout under the trend chart (lives in the controls window)
    stats_str = "Population: " + string(n_total) + ...
                "   Susceptible: " + string(n_sus) + ...
                "   Resistant: " + string(n_res) + ...
                "   (" + string(round(pct_now)) + "%)";
    h_stats = findobj("tag", "stats_text");
    if h_stats <> [] then
        h_stats.string = stats_str;
    end

    // Alert once population crosses 90% resistant
    if pct_now >= 90 & ~alerted then
        alerted = %t;
        h_alert = findobj("tag", "alert_text");
        if h_alert <> [] then
            h_alert.string = "Population is now antibiotic-resistant (>90%). The drug has stopped working -- try Switch Drug.";
            h_alert.foregroundcolor = [0.8, 0, 0];
        end
    end

    drawnow();
endfunction

// -------------------------------------------------------------------
// ONE GENERATION STEP: dose (maybe), kill, reproduce, mutate
// -------------------------------------------------------------------
function step_generation(dosage_pct, dose_this_gen)
    global positions resistant generation history_pct N_MAX mutation_rate;

    generation = generation + 1;

    // Re-scatter positions each generation (simple visual churn)
    positions = rand(size(resistant, 1), 2) * DISH_SIZE;

    if dose_this_gen then
        dosage = dosage_pct / 100;
        // Death probabilities scale with dosage.
        // Susceptible bacteria are hit hard; resistant barely affected.
        p_die_susceptible = 0.9 * dosage;
        p_die_resistant   = 0.05 * dosage;

        n = size(resistant, 1);
        r = rand(n, 1);
        die_mask = ((resistant == 0) & (r < p_die_susceptible)) | ...
                   ((resistant == 1) & (r < p_die_resistant));

        survive_idx = find(~die_mask);
        positions = positions(survive_idx, :);
        resistant = resistant(survive_idx);
    end

    // Reproduction: refill back up toward carrying capacity.
    n_survivors = size(resistant, 1);
    if n_survivors == 0 then
        // Population wiped out -- reseed a tiny remnant so the sim continues
        init_population();
        return;
    end

    n_needed = N_MAX - n_survivors;
    if n_needed > 0 then
        parent_idx = ceil(rand(n_needed, 1) * n_survivors);
        offspring_resistant = resistant(parent_idx);

        // Mutation: susceptible offspring can flip to resistant
        mut_roll = rand(n_needed, 1);
        flip_mask = (offspring_resistant == 0) & (mut_roll < mutation_rate);
        offspring_resistant(flip_mask) = 1;

        offspring_positions = rand(n_needed, 2) * DISH_SIZE;

        positions = [positions; offspring_positions];
        resistant = [resistant; offspring_resistant];
    end

    pct_resistant = 100 * sum(resistant) / size(resistant, 1);
    history_pct = [history_pct, pct_resistant];
endfunction

// -------------------------------------------------------------------
// CALLBACKS
// -------------------------------------------------------------------
function run_callback()
    global isRunning mutation_rate;
    isRunning = %t;

    h_dosage = findobj("tag", "dosage_slider");
    h_freq   = findobj("tag", "freq_slider");
    h_speed  = findobj("tag", "speed_slider");
    h_mut    = findobj("tag", "mutation_slider");

    for g = 1:80
        if ~isRunning then break; end

        dosage_pct = h_dosage.value;
        freq_gens  = round(h_freq.value);     // dose every `freq_gens` generations
        mutation_rate = h_mut.value / 100;    // slider is 0-10 (%), convert to fraction
        pause_us   = round((1.1 - h_speed.value/100) * 300000); // faster slider -> shorter pause

        global generation;
        dose_this_gen = (modulo(generation, freq_gens) == 0);

        step_generation(dosage_pct, dose_this_gen);
        draw_state();
        xpause(pause_us);
    end

    isRunning = %f;
endfunction

function stop_callback()
    global isRunning;
    isRunning = %f;
endfunction

function reset_callback()
    global isRunning;
    isRunning = %f;
    init_population();
    draw_state();
endfunction

function switch_drug_callback()
    // Switching to a new antibiotic means the old resistance mechanism
    // no longer confers an advantage -- most resistant bacteria lose their
    // edge, only a small fresh fraction carries resistance to the new drug.
    global resistant generation alerted switch_gens;

    n = size(resistant, 1);
    resistant = zeros(n, 1);
    n_resistant_start = max(1, round(n * INITIAL_RESISTANT_FRAC));
    idx = grand(1, "prm", (1:n)');
    resistant(idx(1:n_resistant_start)) = 1;

    switch_gens = [switch_gens, generation];
    alerted = %f;

    h_alert = findobj("tag", "alert_text");
    if h_alert <> [] then
        h_alert.string = "Drug switched at generation " + string(generation) + ...
                          " -- resistant strain reset, new selection pressure begins.";
        h_alert.foregroundcolor = [0, 0.4, 0.8];
    end

    draw_state();
endfunction

function export_callback()
    global fig_plots;
    fname = "resistance_simulation_result.png";
    xs2png(fig_plots, fname);
    h_alert = findobj("tag", "alert_text");
    if h_alert <> [] then
        h_alert.string = "Graph exported as " + fname + " (saved in current working directory).";
        h_alert.foregroundcolor = [0, 0.5, 0];
    end
endfunction

// -------------------------------------------------------------------
// GUI BUILD
// -------------------------------------------------------------------
function build_gui()
    global fig_plots fig_controls;

    // Window 1: plots only. Nothing but the two subplot axes ever lives
    // here, so draw_state() can safely clf() and redraw it every frame.
    fig_plots = figure("figure_name", "Antibiotic Resistance Simulator - Plots", ...
               "position", [80, 40, 1000, 500]);

    // Window 2: controls only, positioned just below the plots window.
    // This window is never cleared, so the sliders/buttons persist.
    fig_controls = figure("figure_name", "Antibiotic Resistance Simulator - Controls", ...
               "position", [80, 570, 1000, 240]);
    f = fig_controls;

    // Dosage slider
    uicontrol(f, "style", "text", "string", "Antibiotic Dosage (%)", ...
              "position", [20, 85, 160, 20], "horizontalalignment", "left");
    uicontrol(f, "style", "slider", "tag", "dosage_slider", ...
              "min", 0, "max", 100, "value", 60, ...
              "position", [20, 110, 200, 20]);

    // Frequency slider (dose every N generations)
    uicontrol(f, "style", "text", "string", "Dose Every N Generations", ...
              "position", [250, 85, 180, 20], "horizontalalignment", "left");
    uicontrol(f, "style", "slider", "tag", "freq_slider", ...
              "min", 1, "max", 5, "value", 1, ...
              "position", [250, 110, 200, 20]);

    // Mutation rate slider (0-10%)
    uicontrol(f, "style", "text", "string", "Mutation Rate (%)", ...
              "position", [480, 85, 160, 20], "horizontalalignment", "left");
    uicontrol(f, "style", "slider", "tag", "mutation_slider", ...
              "min", 0, "max", 10, "value", 1, ...
              "position", [480, 110, 200, 20]);

    // Speed slider (0-100, higher = faster)
    uicontrol(f, "style", "text", "string", "Simulation Speed", ...
              "position", [710, 85, 160, 20], "horizontalalignment", "left");
    uicontrol(f, "style", "slider", "tag", "speed_slider", ...
              "min", 1, "max", 100, "value", 60, ...
              "position", [710, 110, 200, 20]);

    // Run / Stop / Reset buttons
    uicontrol(f, "style", "pushbutton", "string", "Run", ...
              "position", [20, 45, 80, 30], ...
              "callback", "run_callback()");
    uicontrol(f, "style", "pushbutton", "string", "Stop", ...
              "position", [110, 45, 80, 30], ...
              "callback", "stop_callback()");
    uicontrol(f, "style", "pushbutton", "string", "Reset", ...
              "position", [200, 45, 80, 30], ...
              "callback", "reset_callback()");
    uicontrol(f, "style", "pushbutton", "string", "Switch Drug", ...
              "position", [290, 45, 100, 30], ...
              "callback", "switch_drug_callback()");
    uicontrol(f, "style", "pushbutton", "string", "Export Graph", ...
              "position", [400, 45, 100, 30], ...
              "callback", "export_callback()");

    // Live stats readout
    uicontrol(f, "style", "text", "tag", "stats_text", ...
              "string", "Population: -   Susceptible: -   Resistant: -", ...
              "position", [510, 45, 470, 25], "horizontalalignment", "left", ...
              "fontsize", 11);

    // Alert banner (fires when resistance crosses 90%)
    uicontrol(f, "style", "text", "tag", "alert_text", "string", "", ...
              "position", [20, 15, 960, 25], "horizontalalignment", "left", ...
              "fontsize", 12, "fontweight", "bold");
endfunction

// -------------------------------------------------------------------
// LAUNCH
// -------------------------------------------------------------------
build_gui();
init_population();
draw_state();
