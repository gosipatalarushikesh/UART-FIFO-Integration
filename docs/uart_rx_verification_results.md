

\# UART Receiver Verification Results



\## 1. Overview



The UART receiver was verified using a self-checking Verilog testbench.



Configuration:

\- System clock: 50 MHz

\- Baud rate: 9600 bps

\- Oversampling: 16x

\- UART format: 8N1

\- Synchronizer: Two-stage flip-flop



\## 2. Verification Results



| Test Case | Expected Result | Status |

|---|---|---|

| Reset operation | Receiver initializes correctly | PASS |

| Receive 0xA5 | Correct data received | PASS |

| Receive 0xFF | Correct data received | PASS |

| Receive 0x00 | Correct data received | PASS |

| Receive 0x55 | Correct data received | PASS |

| Receive 0xAA | Correct data received | PASS |

| Invalid stop bit | Framing error detected | PASS |

| False start bit | False start rejected | PASS |



\## 3. Simulation Summary



\- Data reception tests: 5

\- Error detection tests: 2

\- Reset test: 1

\- Reported errors: 0



\## 4. Conclusion



The redesigned UART receiver successfully passed all implemented simulation tests.



The receiver supports 8-bit UART data reception with 16x oversampling, start-bit validation, stop-bit validation and framing-error detection.



Further verification is required for reset during reception, sustained back-to-back frames and baud-rate mismatch.



