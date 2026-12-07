# Changelog 39

- Bug fix: fetch could pair an instruction with the wrong PC if IMEM accepted a second request before the first returned; memory responses now carry their own address
- Feature: fetch can have multiple IMEM requests outstanding, as the single in-flight limit is no longer needed; responses must still return in order
- Feature: RAM now starts at `0x8000_0000`, so ROM and RAM no longer share the same addresses
- Bug fix: RAM accesses outside its range wrapped around onto valid data; they are now flagged and out-of-range stores are blocked
- Bug fix: reserved load, store, shift and register ALU encodings ran as other instructions, including M instructions running as base ALU operations; they are now marked illegal and have no effect until traps exist
- Cleanup: ROM indexing follows its configured size instead of fixed address bits
