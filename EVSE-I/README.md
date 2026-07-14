# ⚡ Smart EVSE (EV Charger) - Iteration 1

A functional Level 1 EVSE (Electric Vehicle Supply Equipment) prototype utilizing Arduino-based control logic and real-time relay switching. This project represents the first step from studying industrial white-labeled charging systems to developing a custom, proprietary charging control board.

---

## 📝 Project Overview & Genesis

While working with an organization transitioning into the EV charging sector, I was tasked with analyzing and **white-labeling commercial EV chargers**. This hands-on exposure sparked a deep dive into the underlying circuit methodologies, safety protocols, and standard control logic governing vehicle-to-charger communication. 

To bridge the gap between commercial architecture and custom hardware development, I supplemented my industry experience with advanced online courses and technical resources. 

> ### 🎓 Academic Acknowledgement
> A massive thank you to **Prof. Pedro Neves** for his exceptional breakdown of EVSE control logic and the core power electronics required to safely manage grid-to-vehicle power transfer. This initial iteration is heavily inspired by his framework, serving as the technical foundation before moving on to my proprietary **Iteration 2** design.

---

## 🧠 Control Logic & Methodology

This prototype mimics the standard SAE J1772 / IEC 62196 signaling states required to initiate charging safely. The Arduino acts as the central controller, monitoring the **Control Pilot (CP)** signal to detect vehicle connection and readiness.

### 🔄 State Machine Implementation
The system cycles through the standard EVSE states via an analog feedback loop:
1. **State A (Disconnected):** Steady +12V DC on the Pilot line.
2. **State B (Connected):** Vehicle drops voltage to +9V; EVSE begins PWM generation.
3. **State C (Charging):** Vehicle drops voltage to +6V; Arduino triggers the power relay to energize the vehicle inlet.

---

## 💻 Firmware Architecture & Implementation

The embedded application is built explicitly around an asynchronous, non-blocking state machine loop running on the ATmega328P architecture. 

* **High-Speed Comparator Tracking:** Hardware interrupts monitor the feedback pin connected to the `TLV1805QDBVRQ1` comparator rail to capture active edge-triggering changes in the vehicle-side signaling plane instantly.
* **Safer Fault Isolation:** The control code continuously evaluates real-time telemetry against predefined time bounds. If a state transition deviates from standard SAE J1772 tolerances, the firmware executes an immediate hardware trip sequence—de-energizing the mechanical drive transistors to isolate the vehicle connector loop cleanly.

---

## 📊 MATLAB Predictive Modeling & Simulation

To mathematically validate the physical control loops and signaling integrity prior to final hardware fabrication, a comprehensive script-driven simulation environment was engineered in **MATLAB**:

* **Control Pilot Waveform Integrity:** Simulated a $\pm12\text{V}$, 1 kHz PWM network to model signal attenuation, propagation delays, and exact impedance shifts ($12\text{V} \rightarrow 9\text{V} \rightarrow 6\text{V}$) across standard SAE J1772 equivalent vehicle networks (diode + variable resistor loads).
* **Analog Interface Verification:** Modeled input scaling thresholds across the `TLV1805QDBVRQ1` rail comparator to track switching hysteresis and transient response performance when shifting high-voltage charging states safely into a standard $0\text{V}$ to $5\text{V}$ digital logic envelope.
* **Transient Phase Analysis:** Evaluated the power delivery curve under simulated relay switching intervals, ensuring the Mean Well power stage and transistor buffers handle localized switching flyback anomalies seamlessly.

The analytical validation data scripts are fully included under the `/simulation` directory within this repository.

---

## 🛠️ Hardware Architecture & Specifications

### Core Components
* **Microcontroller:** Arduino Nano / Uno (Atmega328P)
* **Power Switching:** High-current electromechanical relay module
* **Signal Generation:** 1kHz PWM Circuit (+12V to -12V swing for Pilot Line calibration)
* **Safety Isolation:** Optocouplers for low-voltage logic isolation

### System Metrics
| Parameter | Specification |
| :--- | :--- |
| **Logic Voltage** | 5V DC |
| **Pilot Signal Frequency** | 1 kHz (Standard compliant) |
| **Switching Mechanism** | Relay Control Loop |
| **Target Charging Mode** | AC Level 2 Prototyping |

---

## 🔌 Components List (Iteration 1 Setup)

To build this bench prototype, I mapped out the following electronics for power isolation, low-voltage logic, and pilot line switching:

### 🧩 Core ICs & Microcontroller
* **U6:** `Arduino Uno` — The main brain running the EVSE state machine control loop.
* **U1:** `TLV1805QDBVRQ1` — High-voltage rail comparator used for tracking the Control Pilot feedback loop.

### ⚡ Power Supply & Switching Elements
* **PS1:** `IRM-05-12` — Mean Well encapsulated AC/DC power module (drops grid voltage to a safe 12V DC).
* **U4:** `NKE1215SC` — Isolated Murata DC/DC converter (steps up 12V to an isolated 15V rail for CP line calibration).
* **K1, K2:** `OJS-SS-105HEF` — Dual electromechanical relays configured to safely toggle the mains lines.
* **Q1, Q2:** `2N5551-TA` — Standard NPN transistors utilized as low-side switches to drive the relay coils.

### 📊 Passives & Signaling
* **R1, R2, R6, R14, R15:** `100k Ω` (RT1206FRD07100KL) Resistors
* **R3, R7, R8, R9, R10, R11, R12:** `1k Ω` (RT1206FRE071KL) Resistors
* **R5:** `220k Ω` (RT1206FRD07220KL) Resistor
* **R4:** `300k Ω` Resistor
* **R13:** `300 Ω` Resistor
* **C1, C2, C3, C5, C8:** `0.1uF` Ceramic Capacitors (Decoupling & noise suppression)
* **C6, C7:** `10uF` Capacitors
* **C4:** `100uF` Bulk Storage Capacitor
* **D1, D2, D3, D4:** `3mm Green Through-Hole LED (5600)` — Visual indicators for power rails and active charging states.

### 🔌 Terminals & Breakouts
* **U2, U3, U5:** `Phoenix-5.0-2P` — 2-pin heavy duty screw terminals for grid inputs and relay outputs.
* **U7:** `terminal_TH_2` — 2-pin through-hole header for auxiliary bench testing and quick sensor calibration.

---

## 🏁 Conclusion & Retrospective

> Coming from a background in Mechatronics, bridging the gap into specialized Embedded Systems and Power Electronics presented a steep but incredibly rewarding learning curve. Developing this prototype pushed me to explore everything from analog feedback isolation to IoT and cloud infrastructure. It completely re-shaped how I view systemic hardware integration.

* **Project Timeline Note:** Although this first iteration was engineered back in **October 2024**, I wanted to ensure the files, schematics, and code were properly structured and version-controlled before publishing them. Better late than never to officially document the journey on GitHub!

---

### 🙌 Thank You!
Thank you for taking the time to explore my project. Your interest means a lot—stay tuned for the **Iteration 2** repository release!