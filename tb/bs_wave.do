onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /bs_tb/CLOCK_PERIOD
add wave -noupdate /bs_tb/clk
add wave -noupdate /bs_tb/start
add wave -noupdate /bs_tb/reset
add wave -noupdate /bs_tb/num
add wave -noupdate /bs_tb/done
add wave -noupdate /bs_tb/found
add wave -noupdate /bs_tb/location
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1468 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 40
configure wave -valuecolwidth 40
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 50
configure wave -gridperiod 100
configure wave -griddelta 2
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {5156 ps}
