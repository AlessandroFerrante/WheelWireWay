<p align="center">
  <img src="./assets/images/A4WS.png" alt="WheelWireWay — Ackermann 4WS Logo" width="140">
</p>

<h1 align="center">WheelWireWay</h1>

<p align="center">
  <strong>Autonomous Vehicle with PID Control</strong><br>
  <em>Ackermann Four-Wheel Steering System (4WS)</em><br><br>
  <a href="https://ackermann4ws.alessandroferrante.net/"><strong>🚀 Launch Live Simulation</strong></a>
</p>

Four-Wheel Steering (4WS) vehicle simulation, trajectory tracking, and PID control system developed in **Godot 4** as the final project for the *Robotic Systems* university course.

## Overview

This project models and controls a 3D autonomous vehicle equipped with **Four-Wheel Steering (4WS)** kinematics and dynamics. It integrates **trajectory tracking (path following)** and **curvature-based velocity planning** with counter-phase (low-speed agility) and in-phase (high-speed stability) rear-wheel steering strategies alongside closed-loop **PID** longitudinal and lateral controllers.

## Project Components

- **[3D Vehicle Modeling (Blender)](./mustang/)** — 1969 Mustang 3D mesh adaptation (`Mustang.blend`) and glTF binary export (`Mustang2.glb`).
- **[Godot 4 Simulation](./godot/)** — Trajectory tracking, curvature-based velocity planning, 3D vehicle dynamics, four-wheel steering (4WS) kinematics, and cascading PID control loops.
- **[Technical Report](./report/report.pdf)** ([HTML Version](./report/report.html)) — Mathematical modeling, trajectory tracking, curvature-based velocity planning, 4WS steering strategies, PID tuning, and telemetry analysis.
- **[Web Interface](./index.html)** & **[Browser Simulation](./web-simulation/)** — Interactive landing page and WebAssembly export ([Live Demo](https://ackermann4ws.alessandroferrante.net/)).

## Simulation Preview & Telemetry

| 3D Vehicle Model (Godot 4) | Control & Telemetry Plots |
| :---: | :---: |
| ![4WS Vehicle Simulation](./assets/images/mustang.png) | ![Simulation Telemetry Plots](./assets/images/simulation_plots.png) |
## Repository Structure

- `mustang/`: 3D vehicle source model (`Mustang.blend`) and glTF binary export (`Mustang2.glb`).
- `godot/`: complete **Godot 4** source project (`assets/`, `scenes/`, `project.godot`).
- `report/`: technical report available in both [PDF](./report/report.pdf) and [HTML](./report/report.html) formats.
- `web-simulation/`: WebAssembly / HTML5 export of the Godot 4 simulator.
- `index.html` & `assets/`: project showcase web page, stylesheets, scripts, and PWA resources.

## License

This project is distributed under the **MIT** License. See the `LICENSE` file for more details.

## Author

**Alessandro Ferrante**
- Contact: github@alessandroferrante.net