# 🏠 Smart Home Automation System (HAS) - IR & Fan Module

An integrated hardware and firmware platform detailing an ESP32-based Home Automation System (HAS)[cite: 1, 2]. This module handles physical appliance switching, multi-stage fan speed regulation via hardware mapping, climate monitoring, and local automated infrared (IR) overrides[cite: 1, 4].

The subsystem leverages the **ESP-RainMaker** cloud framework for automated remote provisioning, telemetry tracking, and dynamic IoT control loops.

---

## 🛠️ Hardware Specifications & BOM

The accompanying schematic (`HAS - III Schematics`) outlines a complete low-voltage control to line-voltage switching grid[cite: 1, 2]:

| Component Category | Description / Part Number | Quantity | Key Technical Purpose |
| :--- | :--- | :--- | :--- |
| **Microcontroller** | ESP32 DOIT DEVKIT V1[cite: 1, 2] | 1 | Master node managing WiFi provisioning, IR decoding, and hardware timing loops. |
| **Power Supply** | Hi-Link HLK-5M05[cite: 1, 2] | 1 | Isolated AC-DC step-down converter providing stable 5V DC logic rails[cite: 1]. |
| **Isolators / Drivers** | BC547B NPN Transistors[cite: 1, 2] | 9 | Low-current base drive buffers matching MCU GPIO states to inductive relay coils[cite: 1, 4]. |
| **Electromechanical** | Power Relay 833H-1C-S-5VDC[cite: 1, 2] | 9 | High-isolation load-switching array for individual line-voltage feeds[cite: 1]. |
| **Telemetry Sensing** | TSOP18138[cite: 1, 2] & DHT11 | 1 each | 38kHz IR carrier receiver paired with a capacitive relative humidity/temperature sensor[cite: 2, 4]. |
| **Protection Elements** | 1N4007 Diodes[cite: 1, 2] | 9 | Flyback commutation diodes shunting transient inductive spikes across relay coils[cite: 1]. |

---

## 📂 System Architecture & Firmware Logic

The system firmware utilizes structural task division to ensure concurrency between manual physical button configurations, local IR remote decoding, and cloud message brokers:

```text
               ┌───────────────────────────────────────┐
               │         ESP32 Master Control          │
               └───────────────────┬───────────────────┘
                                   │
         ┌─────────────────────────┼─────────────────────────┐
         ▼                         ▼                         ▼
┌──────────────────┐     ┌──────────────────┐      ┌──────────────────┐
│  ESP-RainMaker   │     │  TSOP18138 Node  │      │ AceButton Events │
│  Cloud Telemetry │     │  Local IR Remotes│      │ Tactile Switches │
└──────────────────┘     └──────────────────┘      └──────────────────┘