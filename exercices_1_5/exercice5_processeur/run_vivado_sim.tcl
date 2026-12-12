# Run with: vivado -mode batch -source run_vivado_sim.tcl
set root_dir [file dirname [file normalize [info script]]]
set project_dir [file join $root_dir vivado_project]
set project_file [file join $project_dir processeur_8bits.xpr]
set diagnostic_file [file join $root_dir results vivado_sim_diagnostics.txt]
set transcript_file [file join $root_dir results validation_transcript.txt]
file mkdir [file join $root_dir results]

proc fail_simulation {message} {
    puts stderr "ECHEC_SIMULATION: $message"
    catch {close_sim -force}
    catch {close_project}
    exit 1
}

if {[llength [get_projects -quiet]] == 0} {
    if {[file exists $project_file]} {
        open_project $project_file
    } else {
        create_project processeur_8bits $project_dir -part xc7z010clg400-1
    }
} else {
    set active_project [current_project]
    set active_project_dir [file normalize [get_property DIRECTORY $active_project]]
    if {$active_project_dir ne [file normalize $project_dir]} {
        fail_simulation "Un autre projet Vivado est déjà ouvert : $active_project_dir"
    }
}

set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]
set_property source_mgmt_mode None [current_project]

set rtl_sources [list \
    [file join $project_dir rtl cpu8_pkg.vhd] \
    [file join $project_dir rtl pc4.vhd] \
    [file join $project_dir rtl rom16x7.vhd] \
    [file join $project_dir rtl ir7.vhd] \
    [file join $project_dir rtl accumulator8.vhd] \
    [file join $project_dir rtl data_ram16x8.vhd] \
    [file join $project_dir rtl alu8.vhd] \
    [file join $project_dir rtl control_unit.vhd] \
    [file join $project_dir rtl cpu8.vhd]]
foreach source_file $rtl_sources {
    if {![file exists $source_file]} {
        fail_simulation "Source VHDL introuvable : $source_file"
    }
    if {[llength [get_files -quiet [list $source_file]]] == 0} {
        add_files -norecurse [list $source_file]
    }
    set_property file_type {VHDL 2008} [get_files -quiet [list $source_file]]
}

set sim_file [file join $project_dir sim tb_cpu8.vhd]
if {![file exists $sim_file]} {
    fail_simulation "Banc de test introuvable : $sim_file"
}
if {[llength [get_files -quiet -of_objects [get_filesets sim_1] [list $sim_file]]]==0} {
    add_files -fileset sim_1 -norecurse [list $sim_file]
}
set_property file_type {VHDL 2008} [get_files -quiet -of_objects [get_filesets sim_1] [list $sim_file]]
set_property top cpu8 [get_filesets sources_1]
set_property top tb_cpu8 [get_filesets sim_1]
reorder_files -fileset sources_1 -front $rtl_sources
reorder_files -fileset sim_1 -front [list $sim_file]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Use the GCC shipped with this Vivado installation for XSim's generated C.
set vivado_root ""
if {[info exists ::env(XILINX_VIVADO)]} {
    set vivado_root $::env(XILINX_VIVADO)
}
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
if {$vivado_root eq ""} {
    fail_simulation "Impossible de localiser le dossier d'installation Vivado pour GCC."
}
set gcc_candidates [glob -nocomplain [file join $vivado_root tps mingw * win64.o nt bin]]
if {[llength $gcc_candidates] == 0} {
    fail_simulation "GCC XSim introuvable sous [file join $vivado_root tps mingw]."
}
set gcc_bin [lindex $gcc_candidates 0]
if {![file exists [file join $gcc_bin gcc.exe]]} {
    fail_simulation "gcc.exe introuvable dans $gcc_bin."
}
set ::env(GCC_SIM_EXE_PATH) $gcc_bin

set f [open $diagnostic_file w]
puts $f "Vivado=[version -short]"
puts $f "Project=$project_file"
puts $f "Simulator=XSim"
puts $f "GCC=$gcc_bin"
puts $f "Testbench=$sim_file"
close $f

set run_dir [file join $project_dir processeur_8bits.sim sim_1 behav xsim]
set result_file [file join $run_dir cpu8_validation.txt]
if {[file exists $result_file]} { file delete -force $result_file }
set launch_rc [catch {launch_simulation -simset sim_1 -mode behavioral -gcc_install_path $gcc_bin} launch_result launch_options]
set f [open $diagnostic_file a]
puts $f "launch_rc=$launch_rc"
puts $f "launch_result=$launch_result"
if {$launch_rc && [dict exists $launch_options -errorinfo]} {
    puts $f "launch_errorinfo=[dict get $launch_options -errorinfo]"
}
close $f
if {$launch_rc} {
    fail_simulation "Vivado/XSim n'a pas pu lancer le banc de test. Consulte le journal de diagnostic."
}

set run_dir [file join $project_dir processeur_8bits.sim sim_1 behav xsim]
set result_file [file join $run_dir cpu8_validation.txt]
if {![file exists $result_file]} {
    fail_simulation "XSim n'a pas produit cpu8_validation.txt; la simulation n'a pas atteint ses vérifications."
}
set f [open $result_file r]
set result_text [read $f]
close $f
if {[regexp -nocase {ECHEC:|Failure:|ERROR:} $result_text]} {
    fail_simulation "Le banc de test a signalé un échec. Consulte cpu8_validation.txt."
}
set expected_markers [list \
    "PASS LOAD 3" \
    "PASS UAL ADD 4" "PASS ADD 4" \
    "PASS UAL SUB 5" "PASS SUB 5" \
    "PASS UAL AND 6" "PASS AND 6" \
    "PASS UAL OR 7" "PASS OR 7" \
    "PASS STORE 8" \
    "SUCCES: HALT atteint"]
foreach marker $expected_markers {
    if {[string first $marker $result_text] < 0} {
        fail_simulation "Vérification attendue absente : $marker"
    }
}
set f [open $transcript_file w]
fconfigure $f -encoding utf-8
puts -nonewline $f $result_text
close $f
set f [open $diagnostic_file a]
puts $f "simulation_result=PASS"
puts $f "simulation_transcript=$transcript_file"
close $f

puts "SIMULATION_SUCCESS: toutes les instructions et HALT ont été validés."
catch {close_sim -force}
close_project