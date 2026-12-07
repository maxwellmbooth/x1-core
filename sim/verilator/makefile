RTL_DIR = ../../rtl
TB_DIR  = ../../tb
OBJ_DIR = obj_dir

SRCS := $(addprefix $(RTL_DIR)/,$(filter %.sv,$(shell cat $(RTL_DIR)/files.f)))

VFLAGS = --cc --exe --build --sv --trace --public-flat-rw --top-module top -Wno-fatal

# build simulation executable
all: $(OBJ_DIR)/Vtop

# main build rule
$(OBJ_DIR)/Vtop: $(SRCS) $(RTL_DIR)/files.f $(TB_DIR)/top_tb.cpp
	verilator $(VFLAGS) -F $(RTL_DIR)/files.f $(TB_DIR)/top_tb.cpp

# run the simulation
run: $(OBJ_DIR)/Vtop
	$(OBJ_DIR)/Vtop

# open waveform
wave:
	GDK_DPI_SCALE=1.5 gtkwave dump.vcd &

# delete build artifacts
clean:
	rm -rf $(OBJ_DIR) dump.vcd

.PHONY: all run wave clean
