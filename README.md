# WheelWireWay

**Autonomous Vehicle with PID Control — Ackermann Four-Wheel Steering System (4WS)**

**[🚀 Launch Live Simulation](https://ackermann4ws.alessandroferrante.net/)**

Four-Wheel Steering (4WS) vehicle simulation, trajectory tracking, and PID control system developed in **Godot 4** as the final project for the *Robotic Systems* university course.

## Overview

This project models and controls a 3D autonomous vehicle equipped with **Four-Wheel Steering (4WS)** kinematics and dynamics. It integrates **trajectory tracking (path following)** and **curvature-based velocity planning** with counter-phase (low-speed agility) and in-phase (high-speed stability) rear-wheel steering strategies alongside closed-loop **PID** longitudinal and lateral controllers.

## Project Components

- **[3D Vehicle Modeling (Blender)](./mustang/)** — 1969 Mustang 3D mesh adaptation (`Mustang.blend`) and glTF binary export (`Mustang2.glb`).
- **[Godot 4 Simulation](./godot/)** — Trajectory tracking, curvature-based velocity planning, 3D vehicle dynamics, four-wheel steering (4WS) kinematics, and cascading PID control loops.
- **[Technical Report](./report/report.pdf)** ([HTML Version](./report/report.html)) — Mathematical modeling, trajectory tracking, curvature-based velocity planning, 4WS steering strategies, PID tuning, and telemetry analysis.
- **Web Interface & Browser Simulation** — Interactive landing page and WebAssembly build *(planned)*.
