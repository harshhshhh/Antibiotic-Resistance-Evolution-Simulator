# Antibiotic Resistance Evolution Simulator

## Project Description

The Antibiotic Resistance Evolution Simulator is an interactive Scilab GUI application that models how a bacterial population evolves under antibiotic pressure. It simulates a fixed-capacity population of susceptible (blue) and resistant (red) bacteria in a virtual petri dish, applying antibiotic doses generation by generation. Susceptible bacteria die at a high rate when dosed, while resistant bacteria are only mildly affected and reproduce to refill the population — with a small, user-tunable chance that susceptible offspring mutate into resistant individuals. The result is a live, visual demonstration of natural selection driving the emergence of antibiotic-resistant bacteria, along with a real-time trend chart of the percentage of the population that is resistant.

The application is designed as an educational tool for exploring how dosage, dosing frequency, and mutation rate affect the speed and inevitability of resistance evolution, and for illustrating why strategies such as switching antibiotics provide only temporary relief unless resistance is managed responsibly.

## Software Requirements

- **Scilab** version 6.x or later (developed and tested with the standard Scilab desktop distribution)
- A desktop operating system capable of running Scilab's graphical windows: Windows, macOS, or Linux
- A display capable of showing two separate GUI windows simultaneously (plots window and controls window)
- No internet connection or external data files are required

## Toolboxes Used

No additional Scilab toolboxes (e.g., ATOMS modules) are required. The application relies solely on Scilab's built-in core functionality:

- **Graphics module** — `figure`, `subplot`, `plot`, `gca`, `drawlater`/`drawnow`, `legend` for rendering the petri dish scatter plot and resistance trend chart
- **GUI module** — `uicontrol` for sliders, buttons, and text displays; `findobj` for locating and updating controls by tag
- **Random number generation** — `rand`, `grand` for stochastic population initialization, death, reproduction, and mutation
- **Export utilities** — `xs2png` for saving the results graph as an image

## Steps to Run the Application

1. Install Scilab (if not already installed) from the official Scilab website and launch the Scilab console.
2. Open the file `antibiotic_resistance_simulator.sce` in the Scilab editor (SciNotes), or navigate to its containing folder using the Scilab console's `cd` command.
3. Execute the script by clicking **Execute > Load into Scilab** in SciNotes, or by running `exec('antibiotic_resistance_simulator.sce', -1);` from the Scilab console.
4. Two windows will open automatically:
   - A **Plots** window showing the petri dish scatter plot and the resistance trend chart
   - A **Controls** window containing the sliders, buttons, and readouts
5. Adjust the sliders as desired (see GUI features below), then click **Run** to start the simulation.
6. Use **Stop**, **Reset**, **Switch Drug**, and **Export Graph** as needed while the simulation runs or after it completes.

## Brief Explanation of the GUI and Its Features

The application opens two coordinated windows:

**Plots window** — displays two live panels:
- *Left panel (Petri dish view):* a scatter plot of all bacteria in the population, colored blue for susceptible and red for resistant, with the current generation number shown in the title.
- *Right panel (Resistance trend):* a line chart tracking the percentage of the population that is resistant over successive generations, with dashed vertical lines marking any point at which the drug was switched.

**Controls window** — contains all interactive elements:
- **Antibiotic Dosage slider (0–100%):** sets the concentration of antibiotic applied on a dosing generation; higher dosage increases the death probability for both susceptible and resistant bacteria (susceptible bacteria are affected far more severely).
- **Dose Every N Generations slider (1–5):** sets how frequently the antibiotic is applied, allowing users to explore continuous versus intermittent dosing strategies.
- **Mutation Rate slider (0–10%):** sets the probability that a susceptible offspring mutates into a resistant individual during reproduction.
- **Simulation Speed slider:** controls how quickly generations advance on screen, from slow step-by-step viewing to a fast continuous run.
- **Run button:** starts (or resumes) the simulation loop, advancing the population generation by generation according to the current slider settings.
- **Stop button:** halts the simulation loop at the current generation without resetting the population.
- **Reset button:** reinitializes the population from scratch (2% resistant, generation 0) and clears the trend history.
- **Switch Drug button:** simulates changing to a new antibiotic — resets acquired resistance to a small fresh fraction and marks the switch point on the trend chart, illustrating that switching drugs restarts the selection process rather than solving it permanently.
- **Export Graph button:** saves the current plots window as a PNG image (`resistance_simulation_result.png`) to the working directory for reporting or later reference.
- **Live stats readout:** displays the current total population, susceptible count, resistant count, and resistant percentage.
- **Alert banner:** automatically displays a warning message once the resistant population crosses 90%, indicating the antibiotic has effectively stopped working, and displays a confirmation message whenever the drug is switched.

## References

- World Health Organization (WHO) — [Antimicrobial Resistance](https://www.who.int/news-room/fact-sheets/detail/antimicrobial-resistance)
- Scilab Documentation — [https://help.scilab.org](https://help.scilab.org) (reference for `uicontrol`, `figure`, `subplot`, and graphics/GUI functions used in this application)
- Centers for Disease Control and Prevention (CDC) — [Antibiotic Resistance Threats](https://www.cdc.gov/drugresistance/index.html)
