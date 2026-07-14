# 🔧 Hobbyist Projects: R&D Embedding & Prototyping

Welcome to my central repository documenting the development, firmware architecture, and design files for my custom PCB projects. These engineering prototypes were developed across **2024 and 2025**, representing a rigorous integration of mechanical hardware constraints, firmware control loops, and hardware-software co-design.

Every system hosted in this workspace is approached with a comprehensive systemic view—bridging the gap between a foundational background in Mechatronics and specialized Embedded Systems to deploy complete, publication-ready R&D pipelines.

---

## 📂 Repository Architecture

This repository is modularly structured into independent engineering directories separating physical hardware layers, source code, and analytical validation profiles:

* **[📁 EVSE-Iteration_1](./EVSE-Iteration_1)** — Complete hardware layout, Bill of Materials (BOM), firmware, and verification profiles for the first functional, Arduino-driven Level 2 AC EV Charger bench prototype. (Engineered in October 2024).
* **[📁 HAS-IR_Module](./HAS-IR_Module)** — Hardware design assets and firmware for an ESP32-powered home automation node featuring integrated 38kHz IR carrier decoding, tactile button interrupts, state-saving preferences, and a 4-stage interlocking fan relay control matrix.

---

## 🚀 Active R&D Additions & Updates

### 🔌 EVSE Validation
The core control pilot loop logic has been mathematically validated via script-driven simulations. The predictive waveforms map the exact diode-attenuated signaling voltages ($12\text{V} \rightarrow 9\text{V} \rightarrow 6\text{V}$) across variable vehicle impedances to guarantee standard compliance before moving to my proprietary **Iteration 2** PCB design.

### 🏠 Home Automation System (HAS) Expansion
The newest layout addition introduces the **HAS-III Grid**. Controlled by an ESP32 microdevice running concurrent background task handlers, it supports local physical mechanical button overrides and direct cloud provisioning frameworks over BLE utilizing the Espressif RainMaker IoT architecture. It features a critical hardware timing interlock loop to eliminate severe transformer line phase overlap during multi-capacitor fan speed regulation.

---

### 🙌 Thank You!
Thank you for taking the time to explore my engineering repository. Stay tuned for further documentation updates and upcoming hardware releases!