quit -sim
vlib work
vlog enabled_FF.v top_module.v DSP48A1_tb.v
vsim -voptargs=+acc work.DSP48A1_tb

onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider Clock
add wave -noupdate -radix binary /DSP48A1_tb/CLK
add wave -noupdate -divider {Reset Signals}
add wave -noupdate -radix binary /DSP48A1_tb/RSTA
add wave -noupdate -radix binary /DSP48A1_tb/RSTB
add wave -noupdate -radix binary /DSP48A1_tb/RSTC
add wave -noupdate -radix binary /DSP48A1_tb/RSTD
add wave -noupdate -radix binary /DSP48A1_tb/RSTM
add wave -noupdate -radix binary /DSP48A1_tb/RSTP
add wave -noupdate -radix binary /DSP48A1_tb/RSTCARRYIN
add wave -noupdate -radix binary /DSP48A1_tb/RSTOPMODE
add wave -noupdate -divider {Clock Control}
add wave -noupdate -radix binary /DSP48A1_tb/CEA
add wave -noupdate -radix binary /DSP48A1_tb/CEB
add wave -noupdate -radix binary /DSP48A1_tb/CEC
add wave -noupdate -radix binary /DSP48A1_tb/CED
add wave -noupdate -radix binary /DSP48A1_tb/CEM
add wave -noupdate -radix binary /DSP48A1_tb/CEP
add wave -noupdate -radix binary /DSP48A1_tb/CECARRYIN
add wave -noupdate -radix binary /DSP48A1_tb/CEOPMODE
add wave -noupdate -divider {Operation Mode}
add wave -noupdate -radix binary /DSP48A1_tb/OPMODE
add wave -noupdate -divider Input
add wave -noupdate -radix decimal /DSP48A1_tb/A
add wave -noupdate -radix decimal /DSP48A1_tb/B
add wave -noupdate -radix decimal /DSP48A1_tb/D
add wave -noupdate -radix decimal /DSP48A1_tb/C
add wave -noupdate -radix binary /DSP48A1_tb/CARRYIN
add wave -noupdate /DSP48A1_tb/BCIN
add wave -noupdate /DSP48A1_tb/PCIN
add wave -noupdate -divider {Output Comparison}
add wave -noupdate /DSP48A1_tb/P
add wave -noupdate /DSP48A1_tb/P_expected
add wave -noupdate /DSP48A1_tb/M
add wave -noupdate /DSP48A1_tb/M_expected
add wave -noupdate /DSP48A1_tb/BCOUT
add wave -noupdate /DSP48A1_tb/BCOUT_expected
add wave -noupdate -radix binary /DSP48A1_tb/CARRYOUT
add wave -noupdate -radix binary /DSP48A1_tb/CARRYOUT_expected
add wave -noupdate -radix binary /DSP48A1_tb/CARRYOUTF
add wave -noupdate -radix binary /DSP48A1_tb/CARRYOUTF_expected
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {155 ns}

run -all
