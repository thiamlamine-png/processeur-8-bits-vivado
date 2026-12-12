# In Vivado GUI mode, set TP_VIVADO_WDB to a generated .wdb before launch.
if {![info exists ::env(TP_VIVADO_WDB)]} {
    error "Set TP_VIVADO_WDB to a simulation waveform database."
}
set wave_database [file normalize $::env(TP_VIVADO_WDB)]
if {![file exists $wave_database]} {
    error "Waveform database not found: $wave_database"
}
open_wave_database $wave_database
add_wave /
