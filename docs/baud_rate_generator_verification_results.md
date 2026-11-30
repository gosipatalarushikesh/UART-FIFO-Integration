\# Baud Rate Generator Verification Results



\## 1. Overview



The baud rate generator was verified using a Verilog testbench and Icarus Verilog simulation.



\### Configuration

\- System clock: 50 MHz

\- Target UART baud rate: 9600 baud

\- TX clock divider: 5208

\- RX clock divider: 325

\- RX oversampling: 16×



\## 2. Verification Results



| Parameter | Expected | Measured |

|---|---:|---:|

| TX baud rate | 9600 baud | 9600.61 baud |

| TX counter terminal value | 5207 | 5207 |

| RX counter terminal value | 324 | 324 |

| TX pulse interval | 5208 cycles | 5208 cycles |

| RX pulse interval | 325 cycles | 325 cycles |



\## 3. Simulation Summary



\- Total clock cycles: 39,998

\- TX pulses observed: 7

\- Measured TX baud rate: 9600.61 baud

\- Target TX baud rate: 9600 baud

\- Reported error: -0.0064%



\## 4. Conclusion



The baud rate generator successfully produced TX and RX enable pulses at the configured intervals.



The measured TX baud rate was approximately 9600.61 baud, which is very close to the target of 9600 baud.



The RX enable signal provides approximately 16× oversampling for the UART receiver.



The simulation completed successfully.

