.PHONY: sim exp wave schematic layout gds gls clean

sim:
	bash scripts/run_sim.sh

exp:
	bash scripts/run_experiments.sh

wave:
	@test -f sim/tb_soc.vcd || bash scripts/run_sim.sh
	gtkwave sim/p5_waves.gtkw &

schematic:
	mkdir -p sim
	yosys -p "read_verilog src/*.v; hierarchy -check -top risc8_soc_top; proc; opt; show -format svg -prefix sim/soc_schematic risc8_soc_top"
	(explorer.exe "$$(wslpath -w sim/soc_schematic.svg)" 2>/dev/null || xdg-open sim/soc_schematic.svg 2>/dev/null || code sim/soc_schematic.svg) &

layout:
	/home/longhnse204586/ll-venv/bin/librelane --dockerized config.json

gds:
	@LATEST_GDS=$$(ls -t runs/*/final/gds/risc8_soc_top.gds 2>/dev/null | head -n 1); \
	if [ -z "$$LATEST_GDS" ]; then echo "Chưa tìm thấy file .gds, hãy chạy 'make layout' trước."; exit 1; fi; \
	klayout "$$LATEST_GDS" &

gls:
	@LATEST_NL=$$(ls -t runs/*/final/nl/risc8_soc_top.nl.v 2>/dev/null | head -n 1); \
	if [ -z "$$LATEST_NL" ]; then echo "Chua thay netlist, hay chay make layout truoc."; exit 1; fi; \
	mkdir -p sim; \
	iverilog -g2005 -DGATE_LEVEL -DFUNCTIONAL -DUNIT_DELAY=#1 -o sim/gls_sim.out tb/tb_soc.v "$$LATEST_NL" /home/longhnse204586/.ciel/ciel/sky130/versions/8afc8346a57fe1ab7934ba5a6056ea8b43078e71/sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v /home/longhnse204586/.ciel/ciel/sky130/versions/8afc8346a57fe1ab7934ba5a6056ea8b43078e71/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v; \
	vvp -n sim/gls_sim.out

clean:
	rm -rf sim/*.out sim/*.vcd sim/*.dot sim/*.svg
