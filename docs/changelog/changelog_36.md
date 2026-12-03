# Changelog 36

- Refactor: RTL organised into per-stage directories with the memories separated out, and a shared source list so tools no longer track individual paths
- Bug fix: ROM/RAM used a synchronous reset while the rest of the design was asynchronous, so the memory response could start undefined
- Bug fix: misaligned stores could silently corrupt or drop memory writes; misaligned loads and stores are now detected, stores are blocked and simulation reports both until traps exist
- Bug fix: a flush could be lost if a stage was stalled while a branch redirected, letting wrong-path instructions execute once a stalling instruction exists; flushes now take priority without discarding the branch itself
- Bug fix: load-use stalls fired on bubbles and on instructions that do not read registers; the stall now only triggers when the instruction actually reads the loaded register
- Refactor: load data is no longer forwarded from MEM, since the load-use stall already meant it was never used, removing the memory-to-ALU timing path
- Refactor: non-load results are resolved once in EX, so later stages carry a single result instead of separate ALU, immediate and PC values
- Refactor: the register writeback value is chosen once in MEM, shrinking the MEM/WB register and reducing WB to wiring
- Refactor: load and store formatting moved alongside the memory interface definitions
- Cleanup: MEM forwarding signals renamed so they read as forwarding rather than instruction validity
