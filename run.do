vlib work
vlog SPI.v SPIWrapper.v ram.v SPIWrapper_tb.v
vsim -voptargs=+acc work.wrapper_tb
add wave *
run -all
#quit -sim