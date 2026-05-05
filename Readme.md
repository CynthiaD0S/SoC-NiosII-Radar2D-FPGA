# SoC-based 2D Radar Mapping System

## Project Overview

This project implements a SoC on an Intel MAX 10 FPGA to create a 2D environment radar. The system uses an ultrasonic sensor (HC-SR04) mounted on a servomotor to detect and map obstacles across a 180° field of view.

The design integrates custom hardware accelerators (IPs) with an Altera Nios II soft-core processor using the Avalon Memory-Mapped (Avalon-MM) bus protocol.

## System Architecture

The architecture is modular, separating low-level hardware timing from high-level mapping logic:

- Hardware Layer (/hw)
  Nios II Processor: The central controller executing the scanning algorithm.

* Custom Avalon IPs:

* Ultrasonic Controller: Manages trigger pulses and echo timing to compute distance (0.3 cm resolution).

* Servo PWM Driver: Generates precise 50Hz PWM signals for motor positioning.

* Platform Designer (Qsys): Used for system integration and bus interconnect generation.

- Software Layer (/software)

* Scanning Logic: A C application that sweeps the servo and triggers measurements.

* Data Acquisition: Uses IORD macros to read hardware registers over the Avalon bus.

* Visualization: Streams coordinates (Angle, Distance) to the JTAG UART terminal.

## Key Technical Skills

HW/SW Co-design: Integration of custom VHDL peripherals into a processor-based system.

Bus Interfacing: Implementation of Avalon-MM slave interfaces in VHDL.

Embedded C: Driver development and application logic for Nios II.

RTL Verification: Unit testing via testbenches in ModelSim.

## Repository Structure

hw/: Quartus project files (Radar.qpf) and hardware definitions.

hw/rtl/: Custom VHDL IP source code.

hw/qsys/: Platform Designer system files.

software/tp_app/: C source code for the Nios II application.

software/tp_bsp/: Generated Board Support Package.

simu/: Testbenches for ModelSim validation (tb_telemetre, tb_servomoteur).

doc/: Technical reports and architecture diagrams.

## Simulation & Results

Individual modules were validated in ModelSim before hardware integration. The final system provides real-time distance feedback through the console and onboard 7-segment displays.
