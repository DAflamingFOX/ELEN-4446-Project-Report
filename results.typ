// #import "@preview/unify:0.7.1": *

#import "@preview/fancy-units:0.1.1": *

#fancy-units-configure(
  per-mode: "slash",
)

#add-macros(
  um: "μm",
  uA: "μA",
  ohm: "Ω",
  kohm: "kΩ",
  deg: sym.degree,
)

#align(center)[
  Project Report: A CMOS Class AB Transimpedance Line Driver for Gigabit Ethernet\
  ELEN 4446 - Electronics II - Wyers - Spring 2026
]

*Jeffrey Morris - 001080969*

Model file: *model_file_11.txt*

Differential pair: *PMOS*

LTSpice version: *26.0.1* (via wine on Fedora Linux 43)

Ground Current: *$#qty[2.5246][mA]$*

Design meets or exceeds all performance specifications: *Yes*

Designed two compensation networks that improved performance: *Yes*

#show figure: set block(breakable: true)
#figure(
  caption: "Optimized design parameters",
  table(
    columns: (1fr, 1fr),
    align: horizon + center,
    table.header[*Design Parameter*][*Value*],
    table.cell(colspan: 2, text(red)[*Amplifier*]),
    [hdifval], $#qty[0.25][um]$,
    [W1_op], $#qty[10.00][um]$,
    [L1_op], $#qty[0.35][um]$,
    [M1_op], $5$,
    [M3_op], $40$,
    [Itail], $#qty[400][uA]$,
    [Mx_op], $40$,
    [Ix], $#qty[400][uA]$,
    [M45_op], $60$,
    [Ip], $#qty[600][uA]$,
    [Wnout_op], $#qty[1.42][um]$,
    [Lnout_op], $#qty[0.30][um]$,
    [Mnout_op], $100$,
    [MnoutR_op], $1$,
    [Wpout_op], $#qty[8.08][um]$,
    [Lpout_op], $#qty[0.30][um]$,
    [Mpout_op], $100$,
    [MpoutR_op], $1$,
    [Iq], $#qty[1.00][mA]$,
    [Wnfcm_op], $#qty[1.74][um]$,
    [Lnfcm_op], $#qty[0.30][um]$,
    [Mnfcm_op], $20$,
    [MnfcmR_op], $1$,
    [Wpfcm_op], $#qty[6.57][um]$,
    [Lpfcm_op], $#qty[0.30][um]$,
    [Mpfcm_op], $20$,
    [MpfcmR_op], $1$,
    [Mb1_op], $1$,
    [Mb2_op], $1$,
    [SW1_a, b, c, d switches], [X position],
    [C1c_op], $#qty[450][fF]$,
    [R1c_op], $#qty[2200][ohm]$,
    [Wnc_op], $#qty[0.62][um]$,
    [Lnc_op], $#qty[0.30][um]$,
    [Mnc_op], $1$,
    [SW2_a, b, c, d switches], [X position],
    [C2c_op], $#qty[150][fF]$,
    [R2c_op], $#qty[4400][ohm]$,
    [Wpc_op], $#qty[0.62][um]$,
    [Lpc_op], $#qty[0.30][um]$,
    [Mpc_op], $1$,
    [Wp_op], $#qty[15.35][um]$,
    [Lp_op], $#qty[0.50][um]$,
    [Lcasp_op], $#qty[0.50][um]$,
    [Lpx_op], $#qty[2.60][um]$,
    [Wn_op], $#qty[3.04][um]$,
    [Ln_op], $#qty[0.50][um]$,
    [Lcasn_op], $#qty[0.50][um]$,
    [Lnx_op], $#qty[3.25][um]$,
    table.cell(colspan: 2, text(red)[*Feedback Filter*]),
    [Cfb_op], $#qty[800][fF]$,
    [Rfb_op], $#qty[1.80][kohm]$,
    table.cell(colspan: 2, text(red)[*Miscellaneous*]),
    [Supply voltage], $#qty[3.3][V]$,
    [Reference current], $#qty[10][uA]$,
    [Maximum DAC current], $#qty[600][uA]$,
    [Common-mode voltage], $#qty[1.65][V]$,
    [Off-chip load resistance], $#qty[100][ohm]$,
    [Off-chip parasitic capacitance], $#qty[10][pF]$,
    [ctestval], $#qty[20][fF]$,
    [td], $#qty[2][ns]$,
    [fp], $#qty[2][MHz]$,
    [Minimum allowed device channel length], $#qty[0.30][um]$,
    [Maximum allowed device channel length], $#qty[10.00][um]$,
    [Minimum allowed device channel width], $#qty[0.30][um]$,
    [Maximum allowed device channel width], $#qty[100.00][um]$,
    [All device multipliers must be integers greater than or equal to 1, and some may be further constrained], [Yes],
  ),
) <design-parameters>

#figure(
  caption: "Optimized design performance summary",
  table(
    columns: (1fr, .5fr, .5fr),
    align: horizon + center,
    table.header[*Performance Metric*][*Value*][*Meets Specification?*],
    table.cell(colspan: 3, text(red)[*Testbench 1*]),
    [Ground Current], $#qty[2.5246][mA]$, [N/A],
    [All devices that should be saturated, are in saturation for all 3 idacval settings], [-], [Yes],
    [ |Id|, |Vds|, and |Vdsat| for M3 device (_idacval = 0_)],
    [ |Id| = $#qty[426][uA]$ \ |Vds| = $#qty[743][mV]$ \ |Vdsat| = $#qty[125][mV]$],
    [Yes],
    [vout (_idacval = 0_)], $#qty[1.6500][V]$, [Yes],
    [iqn (_idacval = 0_)], $#qty[1.2778][mA]$, [N/A],
    [iqp (_idacval = 0_)], $#qty[1.2797][mA]$, [N/A],
    [M1c rds], [$#qty[2212][ohm]$ \ ($#qty[2200][ohm]$)], [N/A \ _Matches reasonably well_],
    [M2c rds], [$#qty[4405][ohm]$ \ ($#qty[4400][ohm]$)], [N/A \ _Matches reasonably well_],
    table.cell(colspan: 3, text(red)[*Testbench 3*]),
    [pmp1 PM], $#qty[75.69][deg]$, [Yes],
    [pmn1 PM], $#qty[74.89][deg]$, [Yes],
    [pmp2 PM], $#qty[75.63][deg]$, [Yes],
    [pmn2 PM], $#qty[74.86][deg]$, [Yes],
    [vampoutp and vampoutn have no visible pathologies and are otherwise well-behaved], [-], [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 4*]),
    [LG PM, balanced], $#qty[72.72][deg]$, [Yes],
    [LG PM, skewed-positive], $#qty[64.87][deg]$, [Yes],
    [LG PM, skewed-negative], $#qty[76.30][deg]$, [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 5*]),
    [Skewed-positive and skewed-negative CL BW values are comparable],
    [skewed-positive $#qty[346][MHz]$ \ skewed-negative $#qty[555][MHz]$],
    [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 6*]),
    [Return loss template (_balanced_)], [-], [Yes],
    [Return loss template (_driving_)], [-], [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 7*]),
    [Total harmonic distortion (THD) @ 1MHz, full-scale output], [$0.0853%$ \ $#qty[61.3822][dB]$], [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 8*]),
    [Output satisfies the Gigabit Ethernet Template 1 test], [-], [Yes],
    [vout has no visible pathologies and is otherwise well-behaved], [Vout max $#qty[997][mV]$], [Yes],
    table.cell(colspan: 3, text(red)[*Testbench 2 vs 4 Performance Comparison*]),
    [dclgval, balanced], $#qty[1177][V/V]$, [N/A],
    [dclgval, PMOS driving], $#qty[10491][V/V]$, [N/A],
    [dclgval, NMOS driving], $#qty[1440][V/V]$, [N/A],
    [dclgmin], $#qty[1177][V/V]$, [N/A],
    [dcaolmin], $#qty[955][V/V]$, [N/A],
    [dclgmin is comparable to dcaolmin], [-], [Yes],
    table.cell(colspan: 3, text(red)[*Miscellaneous*]),
    [Designed 2 compensation networks, both of which improve the performance in a substantial way], [-], [Yes],
  ),
) <design-results>

#figure(
  image(width: 60%, "assets/Ethernet Driver.svg"),
  caption: [Top-level Gigabit Ethernet transmitter block-diagram.]
) <ethernet-driver>

#figure(
  image(width: 90%, "assets/Two Stage Amplifier.svg"),
  caption: [Two-stage amplifier circuit with a folded cascode first stage and a class AB second stage.]
) <amplifier>

#figure(
  image(width: 60%, "assets/Current Mirrors.svg"),
  caption: [PMOS (left) & NMOS (right) wide-swing cascode current mirrors.]
) <current-mirrors>
