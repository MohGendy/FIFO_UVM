vlib work
vlog -f src_files.list +cover -covercells
vsim -voptargs=+acc work.top -cover -classdebug -uvmcontrol=all +UVM_VERBOSITY=UVM_LOW -l sim.log
run 0
# custom waveform format
do waves.tcl
coverage save -du FIFO FIFO.ucdb -onexit
# exclude the sva file (branch and statment only)
coverage exclude -src FIFO_sva.sv -code b
coverage exclude -src FIFO_sva.sv -code s
run -all

# quit -sim
# vcover report FIFO.ucdb -details -annotate -all -output FIFO.txt