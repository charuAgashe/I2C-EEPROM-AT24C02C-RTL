# I2C-EEPROM-AT24C02C-RTL
RTL design and functional verification of AT24C02C I2C EEPROM using Verilog HDL and ModelSim.
# I2C-Based EEPROM RTL Design | AT24C02C

**RTL Design | Verilog HDL | I2C Protocol | Functional Verification | ModelSim**

## Overview

This project implements an I2C-based EEPROM system using Verilog HDL, based on the AT24C02C 2-Kbit serial EEPROM architecture.

The design consists of an I2C Master Controller and an EEPROM behavioral model. The master communicates with the EEPROM through the I2C serial communication protocol to perform memory read and write operations.

The controller uses a Finite State Machine (FSM) to manage communication sequences, including START, device addressing, memory addressing, data transfer, acknowledgment handling, and STOP conditions.

## Objectives

- Understand and implement the I2C communication protocol.
- Design an FSM-based I2C Master Controller using Verilog HDL.
- Implement EEPROM memory read and write operations.
- Develop a behavioral model of the AT24C02C EEPROM.
- Verify communication and data integrity through simulation.

## System Architecture

**Communication Flow:**

I2C Master Controller → I2C Serial Interface → AT24C02C EEPROM

The master initiates communication, sends the device address and memory address, and performs the required read or write operation.

## Design Implementation

### 1. I2C Master Controller

- Implemented using Verilog HDL.
- FSM-based control architecture.
- Generates I2C START and STOP conditions.
- Handles device addressing and memory addressing.
- Supports data transmission and reception.
- Manages acknowledgment handling.

### 2. AT24C02C EEPROM Model

- Developed a behavioral EEPROM model.
- Implements 256 × 8-bit memory organization.
- Supports memory read and write operations.
- Models I2C communication behavior for functional verification.

### 3. Finite State Machine (FSM)

The controller uses the following states:

- IDLE
- START
- SEND_ADDR
- ACK
- SEND_MEM_ADDR
- SEND_DATA
- STOP
- RESTART
- RECEIVE

These states coordinate the I2C communication sequence.

## Simulation and Verification

**Simulation Tool:** ModelSim Intel FPGA Standard Edition 18.1

The design was verified using a Verilog testbench with multiple memory read/write test cases.

| Memory Address | Write Data | Verification |
|---|---|---|
| 0x10 | 0x55 | PASS |
| 0x20 | 0xA5 | PASS |
| 0x35 | 0x3C | PASS |

All three read-back test cases passed successfully in simulation.

### Simulation Results

Waveform screenshots and simulation outputs are available in the `Simulation_Results` directory.

<!-- Add your waveform screenshot here after uploading it -->
<!-- ![Simulation Waveform](Simulation_Results/waveform.png) -->

## Repository Structure

```text
I2C-EEPROM-AT24C02C-RTL/
│
├── RTL/
│   ├── I2C_master.v
│   └── AT24C02C.v
│
├── Testbench/
│   └── tb_I2C_EEPROM.v
│
├── Simulation_Results/
│   ├── waveform.png
│   └── simulation_result.png
│
├── Project_Report.pdf
└── README.md
```

## Tools and Technologies

- **HDL:** Verilog
- **Simulation:** ModelSim Intel FPGA Standard Edition 18.1
- **Protocol:** I2C
- **Architecture:** Finite State Machine (FSM)
- **Verification:** RTL Simulation and Testbench

## Key Learning Outcomes

- Practical understanding of I2C serial communication.
- FSM-based RTL design methodology.
- Verilog modeling of memory interfaces.
- Testbench development and functional verification.
- Debugging and analysis of simulation waveforms.

## Future Improvements

- Extend verification with additional boundary and error-condition test cases.
- Implement clock stretching and more complete I2C timing support.
- Improve protocol-level verification and coverage.
- Explore FPGA hardware implementation.

## Author

**Charushila Agashe**

Electronics and Telecommunication Engineering

GitHub: [Add your GitHub profile link]

---

*This project was developed as part of
