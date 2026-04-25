# Drive Guardian — Embedded Vehicle Safety Alert System

> **Academic Project** — Master-level embedded systems & IoT coursework  
> **Platform:** PIC16F877A + ADXL345 (I²C) | **IDE:** MikroC Pro for PIC v7.6 | **Simulation:** Proteus Design Suite

---

## 1. Description

**Drive Guardian** is a compact, real-time embedded system designed to improve driver and passenger safety by detecting hazardous driving events. It continuously monitors 3-axis acceleration via the **ADXL345** digital accelerometer and triggers audible and visual alerts when it detects:

* **Brutal shocks / collisions** — sudden delta on the X-axis (`SEUIL_BRUTAL = 300`)
* **Dangerous tilts / rollovers** — excessive inclination on the Y-axis (`SEUIL_INCLINAISON = 200`)

The project was developed as part of a **Master’s degree in Engineering** curriculum to demonstrate end-to-end embedded product design: sensor interfacing, firmware development in **C**, PCB layout, and hardware-in-the-loop simulation.

### Key Technologies & Tools
| Layer | Technology |
|-------|------------|
| **MCU** | Microchip PIC16F877A @ 20 MHz |
| **Language** | C (MikroC Pro for PIC v7.6) |
| **Sensor** | ADXL345 3-axis accelerometer (I²C @ 100 kHz) |
| **Simulation** | Proteus Design Suite (schematic + PCB + 3D) |
| **Outputs** | LED + Buzzer on PORTB |

---

## 2. Project Structure

```text
projetCMCP/
├── DriveGuardian.c              # Main firmware: initialization, loop, alert logic
├── DriveGuardian.h              # Header: register maps, pin mappings, thresholds
├── Drive Guardian.pdsprj        # Proteus project (schematic + PCB + 3D view)
├── 3D.png                       # 3D render of the PCB enclosure
├── PCB.png                      # PCB copper & silkscreen layout
├── Schema.png                   # Electrical schematic capture
├── driveGuarian.hex             # Compiled Intel-HEX ready for programming
├── driveGuarian.asm             # Generated assembly listing
├── driveGuarian.lst             # Compilation & linking report
├── driveGuarian_callertable.txt # Call-graph / memory usage summary
├── Project Backups/             # Auto-saved Proteus revisions
└── README.md                    # This file
```

### File Roles
| File | Purpose |
|------|---------|
| `DriveGuardian.c` | Core application: I²C driver for ADXL345, shock/tilt detection algorithm, alert manager |
| `DriveGuardian.h` | Hardware abstraction macros (I²C addresses, PORTB pins, configurable thresholds) |
| `*.pdsprj` | Proteus workspace containing the full schematic, netlist, PCB routing, and 3D model |
| `driveGuarian.hex` | Pre-built firmware image; can be flashed directly to the PIC16F877A |
| `*.png` | Documentation assets for reports, presentations, or manufacturing notes |

---

## 3. Installation & Prerequisites

### 3.1 Software
1. **MikroC Pro for PIC** (v7.6 or compatible)  
   *Download:* [https://www.mikroe.com/mikroc-pic](https://www.mikroe.com/mikroc-pic)
2. **Proteus Design Suite** (8.x recommended)  
   *Required to open `.pdsprj` and run virtual hardware-in-the-loop tests.*
3. **PIC Programmer** (e.g., PICkit 3/4, ICD 3, or any ICSP tool) with accompanying software.

### 3.2 Hardware Bill of Materials (BOM)
| Qty | Component | Notes |
|-----|-----------|-------|
| 1 | PIC16F877A | 8-bit MCU, 20 MHz XTAL |
| 1 | ADXL345 | 3-axis accelerometer, I²C address `0x3A`/`0x3B` |
| 1 | 20 MHz Crystal | + 2× 22 pF capacitors |
| 1 | LED | Connected to `RB0` via current-limiting resistor |
| 1 | Buzzer | Connected to `RB1` |
| 2 | 4.7 kΩ resistors | I²C SDA / SCL pull-ups |
| 1 | 5 V Regulated PSU | Standard USB-to-barrel or bench supply |

### 3.3 Build from Source
1. Open `DriveGuardian.c` in **MikroC Pro for PIC**.
2. Select the device: `PIC16F877A`.
3. Set oscillator to **HS** (High Speed) for the 20 MHz crystal.
4. Build (`Ctrl + F9`). The IDE generates a new `.hex` file.

---

## 4. Usage

### 4.1 Flash the Firmware
1. Connect your **PICkit/ICSP** programmer to the ICSP header on the PCB.
2. Import the generated (or pre-built) `driveGuarian.hex` into your programming software.
3. Power the board and click **Write**.
4. Observe the **startup self-test**: the LED blinks twice (hardware-OK indicator).

### 4.2 Run a Simulation (No Hardware Required)
1. Open `Drive Guardian.pdsprj` in **Proteus**.
2. Double-click the PIC16F877A and point the *Program File* field to `driveGuarian.hex`.
3. Click the **Play** button (bottom-left).
4. Use the ADXL345 virtual instrument or stimulus pins to inject acceleration values:
   * Set `ax` delta > 300 → **LED + Buzzer ON** (shock alert)
   * Set `ay` absolute > 200 → **LED + Buzzer ON** (tilt alert)

### 4.3 Field Operation
* On power-up the LED blinks twice → system ready.
* The MCU polls the ADXL345 every **100 ms**.
* If the sensor returns all zeros (disconnected or Proteus test mode), the alert triggers for 500 ms as a diagnostic.
* In normal operation, exceeding a threshold activates the alert for **1500 ms** (`DUREE_ALERTE`).

---

## 5. Examples

### 5.1 Quick Test — Shock Detection
Simulate a frontal collision by forcing a large delta on the X-axis:

```c
// In Proteus, inject ax = 500, ax_prev = 0
// Expected: LED (RB0) = HIGH, Buzzer (RB1) = HIGH for 1.5 s
```

### 5.2 Quick Test — Tilt Detection
Simulate a rollover by setting a high Y-axis value:

```c
// In Proteus, inject ay = 250
// Expected: LED (RB0) = HIGH, Buzzer (RB1) = HIGH for 1.5 s
```

### 5.3 Adjusting Sensitivity
Edit `DriveGuardian.h` and rebuild:

```c
#define SEUIL_BRUTAL      300   // Shock threshold (raw LSB)
#define SEUIL_INCLINAISON 200   // Tilt threshold (raw LSB)
#define DUREE_ALERTE      1500  // Alert duration in milliseconds
```

> **Tip:** In Proteus, comment out the `if (ax == 0 && ay == 0 && az == 0)` block before real-world deployment to avoid false positives when the sensor is idle.

---

## 6. Troubleshooting

| Symptom | Likely Cause | Fix |
|---------|--------------|-----|
| LED never blinks at startup | Wrong `TRISB` config or no power | Check wiring; ensure `TRISB = 0x00` |
| LED blinks but no sensor reaction | I²C pull-ups missing or wrong address | Add 4.7 kΩ pull-ups on SDA/SCL; verify ADXL345 address |
| Constant alert (all zeros) | Proteus test block active or sensor disconnected | Comment out the zero-force block in production |
| Alert duration ignores parameter | Hard-coded `Delay_ms(1000)` in `Alerte()` | Replace with `Delay_ms(ms)` and rebuild |

---

## 7. Contributors & License

* **Author(s)** — Master’s Engineering Student(s), *Academic Year 2025–2026*
* **Supervisor** — [To be completed: Professor / Lab name]
* **Institution** — [To be completed: University / School name]

This project is released for **educational and academic purposes only**.  
If you reuse the firmware or PCB design, please provide appropriate attribution.

---

*Happy building — drive safe!* 🚗💡

