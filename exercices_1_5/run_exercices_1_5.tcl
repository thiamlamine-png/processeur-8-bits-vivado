# Run from this directory with:
# vivado -mode batch -source run_exercices_1_5.tcl
set root_dir [file dirname [file normalize [info script]]]
set project_dir [file join $root_dir vivado_project]
set project_file [file join $project_dir tp_exercices_1_5.xpr]
set results_dir [file join $root_dir results]
set waves_dir [file join $root_dir waves]
set summary_file [file join $root_dir validation_exercices_1_5.txt]

file mkdir $results_dir
file mkdir $waves_dir
if {[file exists $summary_file]} { file delete -force $summary_file }

proc fail_run {message} {
    puts stderr "ECHEC_TP: $message"
    catch {close_sim -force}
    catch {close_project}
    exit 1
}

set vivado_root ""
if {[info exists ::env(XILINX_VIVADO)]} { set vivado_root $::env(XILINX_VIVADO) }
if {$vivado_root eq "" || ![file isdirectory [file join $vivado_root tps mingw]]} {
    set candidate [file dirname [file normalize [info nameofexecutable]]]
    while {$candidate ne [file dirname $candidate]} {
        if {[file isdirectory [file join $candidate tps mingw]]} {
            set vivado_root $candidate
            break
        }
        set candidate [file dirname $candidate]
    }
}
if {$vivado_root eq ""} { fail_run "Installation Vivado introuvable." }
set gcc_candidates [glob -nocomplain [file join $vivado_root tps mingw * win64.o nt bin]]
if {[llength $gcc_candidates] == 0} { fail_run "GCC XSim introuvable." }
set gcc_bin [lindex $gcc_candidates 0]
if {![file exists [file join $gcc_bin gcc.exe]]} { fail_run "gcc.exe introuvable dans $gcc_bin." }
set ::env(GCC_SIM_EXE_PATH) $gcc_bin

create_project -force tp_exercices_1_5 $project_dir -part xc7z010clg400-1
set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]
set_property source_mgmt_mode None [current_project]

set rtl_files [list \
    [file join $root_dir exercice1_mux rtl mux4x1.vhd] \
    [file join $root_dir exercice1_mux rtl mux8x1.vhd] \
    [file join $root_dir exercice2_adders rtl full_adder.vhd] \
    [file join $root_dir exercice2_adders rtl ripple_carry_adder4.vhd] \
    [file join $root_dir exercice3_counters rtl counter_mod16.vhd] \
    [file join $root_dir exercice3_counters rtl counter_mod10.vhd] \
    [file join $root_dir exercice4_ram rtl ram16x8.vhd] \
    [file join $root_dir exercice4_ram rtl ram32x16.vhd]]
set sim_files [list \
    [file join $root_dir exercice1_mux sim tb_mux.vhd] \
    [file join $root_dir exercice2_adders sim tb_adders.vhd] \
    [file join $root_dir exercice3_counters sim tb_counters.vhd] \
    [file join $root_dir exercice4_ram sim tb_ram.vhd]]

foreach source_file $rtl_files {
    if {![file exists $source_file]} { fail_run "Source introuvable : $source_file" }
    add_files -norecurse [list $source_file]
    set_property file_type {VHDL 2008} [get_files -quiet [list $source_file]]
}
foreach sim_file $sim_files {
    if {![file exists $sim_file]} { fail_run "Banc de test introuvable : $sim_file" }
    add_files -fileset sim_1 -norecurse [list $sim_file]
    set_property file_type {VHDL 2008} [get_files -quiet -of_objects [get_filesets sim_1] [list $sim_file]]
}
set_property top mux4x1 [get_filesets sources_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

set tests [list \
    [list tb_mux ex1_validation.txt ex1_mux] \
    [list tb_adders ex2_validation.txt ex2_adders] \
    [list tb_counters ex3_validation.txt ex3_counters] \
    [list tb_ram ex4_validation.txt ex4_ram]]
set run_dir [file join $project_dir tp_exercices_1_5.sim sim_1 behav xsim]

foreach test $tests {
    lassign $test tb result_name wave_name
    catch {close_sim -force}
    set_property top $tb [get_filesets sim_1]
    update_compile_order -fileset sim_1
    set result_file [file join $run_dir $result_name]
    if {[file exists $result_file]} { file delete -force $result_file }
    foreach old_wave [glob -nocomplain [file join $run_dir *.wdb]] { file delete -force $old_wave }

    set launch_rc [catch {launch_simulation -simset sim_1 -mode behavioral -gcc_install_path $gcc_bin} launch_result launch_options]
    if {$launch_rc} {
        set detail $launch_result
        if {[dict exists $launch_options -errorinfo]} { append detail "\n" [dict get $launch_options -errorinfo] }
        fail_run "Lancement de $tb impossible : $detail"
    }
    catch {close_sim -force}

    if {![file exists $result_file]} { fail_run "$tb n'a pas produit $result_name." }
    set f [open $result_file r]
    set text [read $f]
    close $f
    if {[regexp -nocase {ECHEC:|Failure:|ERROR:} $text] || [string first "SUCCES:" $text] < 0} {
        fail_run "$tb a echoue. Resultat: $text"
    }
    file copy -force $result_file [file join $results_dir $result_name]
    set wave_files [glob -nocomplain [file join $run_dir *.wdb]]
    if {[llength $wave_files] > 0} {
        file copy -force [lindex $wave_files 0] [file join $waves_dir ${wave_name}.wdb]
    }
    set f [open $summary_file a]
    puts $f "=== $tb ==="
    puts -nonewline $f $text
    puts $f ""
    close $f
    puts "SIMULATION_SUCCESS: $tb"
}

set f [open $summary_file a]
puts $f "SIMULATION_SUCCESS: exercices 1 a 4"
close $f
close_project
puts "SIMULATION_SUCCESS: exercices 1 a 4 valides."
