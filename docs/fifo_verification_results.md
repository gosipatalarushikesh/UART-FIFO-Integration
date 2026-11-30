

\# FIFO Buffer Verification Report



\## Overview

The FIFO buffer was upgraded to support all 16 memory locations using a 5-bit pointer architecture.



\## Design Specifications

\- Data Width: 8 bits

\- FIFO Depth: 16 entries

\- Total Capacity: 128 bits

\- Address Width: 4 bits

\- Pointer Width: 5 bits

\- Reset: Active-low asynchronous

\- Simulation Tool: Icarus Verilog



\## Verification Results



| No. | Test Case | Result |

|---|---|---|

| 1 | Reset Operation | PASS |

| 2 | Write All 16 Entries | PASS |

| 3 | Full Flag Detection | PASS |

| 4 | Overflow Protection | PASS |

| 5 | Read All 16 Entries | PASS |

| 6 | Empty Flag Detection | PASS |

| 7 | Underflow Protection | PASS |

| 8 | Pointer Wrap-Around | PASS |

| 9 | Simultaneous Read and Write | PASS |



\## Data Integrity

\- First sequence: 00 to 0F written and read correctly.

\- Second sequence: A0 to AF written and read correctly.

\- Simultaneous operation: A1 read while D4 was written; remaining data read in correct order.



\## Simulation Commands



Compilation:

```cmd

iverilog -o fifo\_test rtl/fifo\_buffer.v tb/fifo\_buffer\_tb.v

```



Execution:

```cmd

vvp fifo\_test

```



\## Conclusion

All nine FIFO test cases passed in local Icarus Verilog simulation.



Verification Status: PASSED (9/9)



