# Changelog 37

- Refactor: branch and jump resolution moved into a dedicated branch unit, so every target comes from one adder and JAL/JALR no longer use the ALU
- Refactor: next-PC selection moved into a PC generator that owns redirects and sequential advance, replacing the plain PC register
- Refactor: RAM writes each enabled byte independently, so any byte-enable pattern is handled rather than a fixed list
- Cleanup: unused request IDs removed from the memory interface, and the fetch epoch reduced to the single bit it needs
- Cleanup: branch operations given a common prefix to match the other operation types, and hard-coded widths replaced where XLEN applies
- Build fix: Verilator build still pointed at the old flat RTL paths; it now reads the shared source list
- Cleanup: RISCOF make target and testbench signature options removed
- Cleanup: Questa outputs, backup scripts and stale program images removed from the repo, with simulator outputs now ignored
