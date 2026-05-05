#import "@preview/fancy-units:0.1.1": *

#fancy-units-configure(
  per-mode: "slash",
)

#add-macros(
  um: "μm",
  uA: "μA",
  ohm: "Ω",
  kohm: "kΩ",
  Mohm: "MΩ",
  mho: "℧",
  mmho: "m℧",
  deg: sym.degree,
)

= Simulation Data - Analysis and Discussion

== Testbench 1 - Quiescent Characterization
Testbench 1 establishes the baseline performance of the line driver under balanced (quiescent) conditions. The primary metric of interest is the ground current, representing the total static power dissipation of the amplifier. For this design, the simulated ground current is $#qty[2.5246][mA]$.

Other critical quiescent parameters are summarized below in @tb1-results. The simulated offset current (`ioffset`) was measured at $#qty[1.9461][uA]$ and the inverting input voltage (`vinneg`) was measured at $#qty[1.6501][V]$.

#figure(
  caption: [Testbench 1 Results of Interest],
  table(
    columns: (auto, auto),
    align: center + horizon,
    table.header[*Parameter*][*Value*],
    [Ground Current], $#qty[2.5246][mA]$,
    [Output Voltage ($V_"out"$)], $#qty[1.6500][V]$,
    [NMOS Output Quiescent Current ($i_"qn"$)], $#qty[1.2778][mA]$,
    [PMOS Output Quiescent Current ($i_"qp"$)], $#qty[1.2797][mA]$,
    [`M1c` $g_"ds"$], [$#qty[45.2][mmho]$],
    [`M2c` $g_"ds"$], [$#qty[22.7][mmho]$],
    [`M1c` $r_"ds"$], [$#qty[2212][ohm]$ \ ($#qty[2200][ohm]$)],
    [`M2c` $r_"ds"$], [$#qty[4405][ohm]$ \ ($#qty[4400][ohm]$)],
  ),
) <tb1-results>

The values for $i_"qn"$ and $i_"qp"$ deviate slightly from the target $I_Q$ of $#qty[1.00][mA]$ due to the finite output resistance of the folded cascode stage and the precise biasing achieved by the Monticelli cell. Specifically, the Monticelli cell (FCM) devices, `M3fcm` and `M4fcm`, were sized to have matching transconductances ($g_m$) of $#qty[130][uA/V]$. Matching these $g_m$ values ensures the AC signal from the first stage transfers symmetrically to both output gates.

Under quiescent conditions, all transistors intended to be in the saturation region remain saturated. However, as the amplifier transitions into driving modes, the FCM devices behave as dynamic current-steering mechanisms. When PMOS is driving, `Mnfcm` absorbs the $#qty[400][uA]$ bias current, forcing `Mpfcm` into cut-off. Conversely, when NMOS is driving, `Mpfcm` absorbs the current, forcing `Mnfcm` into cut-off.

Furthermore, the triode-mode devices used as tuning resistors in the compensation networks match their design targets. The simulated resistance for `M1c` was $#qty[2212][ohm]$ (target $#qty[2200][ohm]$) and for `M2c` was $#qty[4405][ohm]$ (target $#qty[4400][ohm]$).

== Testbench 2 - DC Loop Gain and Linearity
Testbench 2 evaluates the linearity of the transimpedance gain and the robustness of the open-loop DC gain ($A_"v,OL"$).

The output voltage boundaries were measured as $V_"out,max"=#qty[1.08][V]$ and $V_"out,min"=#qty[-1.08][V]$. As shown in @tb2-plot1, the class AB output devices functioned as expected, with maximum and minimum current draws measured at `iv2max` $= #qty[12.03][mA]$, `iv2min` $=#qty[814.50][uA]$ for the PMOS, and `iv3max` $=#qty[12.28][mA]$, `iv3min` $=#qty[629.08][uA]$ for the NMOS. This confirms that while one device handles the heavy load, the other tapers off to a near-zero minimum without fully entering cut-off, effectively preventing crossover distortion.

#figure(
  caption: [NMOS and PMOS Output Device Current vs $I_"DAC"$],
  image("assets/testbench02_plot1.png"),
) <tb2-plot1>

#figure(
  caption: [Closed-Loop Transimpedance Gain vs $I_"DAC"$],
  image("assets/testbench02_plot2.png"),
) <tb2-plot2>


The plot of `d(V(vampout))` in @tb2-plot2 illustrates the closed-loop transimpedance gain of the amplifier. The minimum open-loop DC gain, `dcaolmin`, was measured at $#qty[955.97][V/V]$. This aligns closely with the minimum DC loop gain extracted from Testbench 4 (`dclgmin`), which was measured at $#qty[1177][V/V]$. This high DC gain is the primary mechanism for maintaining a constant closed-loop transimpedance gain, confirmed by the minimal variation between `cltigainmax` ($#qty[1799.82][ohm]$) and `cltigainmin` ($#qty[1798.12][ohm]$) relative to the feedback resistor `rf` ($#qty[1.80][kohm]$).

#figure(
  caption: [Output Device Transconductance ($g_m$) vs $I_"DAC"$],
  image("assets/testbench02_plot3.png"),
) <tb2-plot3>

Maintaining this high loop gain minimizes transimpedance variance, which is required for passing the Gigabit Ethernet Template 1 accuracy test and achieving low Total Harmonic Distortion (@tb7-thd). Furthermore, as depicted in @tb2-plot3, the transconductances of the output stage devices reached maximums of `gmpmax` $= #qty[39.61][mA/V]$ and `gmnmax` $= #qty[26.43][mA/V]$, which is consistent with the output device characterization.

== Testbench 3 - Large-Signal Step Response <tb3-step>
Testbench 3 utilizes a step response simulation to assess the amplifier's stability and transient behavior in the time domain. The phase margins derived from these transitions provide a large-signal verification of the system's stability.

#figure(
  caption: [Testbench 3 Results of Interest],
  table(
    columns: (auto, auto),
    align: center + horizon,
    table.header[*Parameter*][*Value*],
    [pmp1 PM], $#qty[75.69][deg]$,
    [pmn1 PM], $#qty[74.89][deg]$,
    [pmp2 PM], $#qty[75.63][deg]$,
    [pmn2 PM], $#qty[74.86][deg]$,
  ),
) <tb3-results>

The phase margins are highly comparable across all transitions, indicating that the independent tuning of the NMOS and PMOS compensation networks successfully balanced the dynamic response. Visual inspection of the output waveforms (@tb3-plt1 and @tb3-plt2) reveals clean transitions. No visible pathologies, ringing, or sustained oscillations were observed, confirming the amplifier is completely stable and well-behaved.

#figure(
  caption: [Testbench 3 transient step response],
  image("assets/testbench03_plot1.png"),
) <tb3-plt1>

#figure(
  caption: [Testbench 3 transient step response relative to $V_"cm"$],
  image("assets/testbench03_plot2.png"),
) <tb3-plt2>

A critical observation in this testbench is the slew-rate behavior. The final design was optimized to the very edge of being slew-rate limited to minimize ground current. As calculated in @tail-current, the maximum transition time $Delta t_"max"=#qty[3.35][ns]$ remains below the $#qty[5][ns]$ requirement for the Gigabit Ethernet standard.

#figure(
  caption: [Current flows in folded cascode branches showing transient behavior],
  image("assets/testbench03_plot3.png"),
) <tb3-slewrate>

To verify whether the amplifier is slew-rate limited, the current flows in the ammeters `V5`, `V8`, `V11`, and `V12` were plotted (@tb3-slewrate). These ammeters measure the transient currents in the folded cascode branches. During the large-signal step, the currents peak and naturally round off rather than flatlining. If the amplifier were heavily slew-rate limited, these branch currents would hit a hard limit and clip horizontally as the tail current completely steered to one side. The absence of severe clipping indicates the amplifier remains primarily in its linear region during the transition. This proves the $#qty[400][uA]$ tail current is optimally sized: any smaller, and the amplifier would hard-limit, potentially violating the 5 ns rise time.

#figure(
  caption: [Transient current flows in the Class AB output devices],
  image("assets/testbench03_plot4.png"),
) <tb3-outputcurrents>

Furthermore, the currents through ammeters `V2`, `V3`, `V9`, and `V10` are plotted in @tb3-outputcurrents. These ammeters measure the drain currents of the Class AB output devices across both single-ended amplifiers driving the differential load. During the transition, one amplifier must source current while the other sinks it. The plot clearly illustrates this Class AB operation: two of the devices (e.g., one PMOS and one NMOS) ramp up to approximately $#qty[12][mA]$ to drive the load, while their complementary devices drop to a minimal state without entirely shutting off, thereby preserving speed and preventing crossover distortion.

== Testbench 4 - Open-Loop Gain and Stability

Testbench 4 utilizes small-signal, open-loop frequency sweeps to assess the Loop Gain (LG) characteristics of the amplifier. Accurate simulation of the highly variable class AB output stage required utilizing `.ic` (initial condition) directives extracted from Testbench 1. Without these directives, the solver may fail to converge or converge on an inaccurate bias point, which artificially inflates or collapses the open-loop DC gain and misrepresents the true stability margins.

#figure(
  caption: [Loop Gain Response (Balanced Conditions)],
  image("assets/testbench04_data0_plot1.png", width: 65%),
) <tb4-lg-quiescent>
#figure(
  caption: [Loop Gain Response (Skewed-Positive Conditions)],
  image("assets/testbench04_data1_plot1.png", width: 65%),
) <tb4-lg-positive>
#figure(
  caption: [Loop Gain Response (Skewed-Negative Conditions)],
  image("assets/testbench04_data2_plot1.png", width: 65%),
) <tb4-lg-negative>

Across the three operating modes, the loop-gain simulations yielded the stability metrics shown in @tb4-balanced-results, @tb4-positive-results, and @tb4-negative-results.

#figure(
  caption: [Testbench 4 Results of Interest (Balanced Conditions)],
  table(
    columns: (auto, auto),
    align: center + horizon,
    table.header[*Parameter*][*Value*],
    [DC Loop-Gain], $#qty[61.42][dB]$,
    [Unity Gain Bandwidth], $#qty[117.54][MHz]$,
    [Phase Margin], $#qty[72.72][deg]$,
    [Gain Margin], $#qty[30.75][dB]$,
    [Diff-Pair Gate Capacitance ($C_"x"$)], $#qty[78.76][fF]$,
    [Script $f_"z"$], $#qty[2.48][PHz]$,
    [Script $f_"p1"$], [$#qty[395.49][kHz]$],
    [Script $f_"p2"$], [$#qty[551.30][MHz]$],
    [DC Output Resistance (`dcrout`)], $#qty[2672.57][ohm]$,
    [DC Res. at $V_"ngate"$ (`dcrngate`)], $#qty[270.71][kohm]$,
    [DC Res. at $V_"pgate"$ (`dcrpgate`)], $#qty[275.33][kohm]$,
    [DC Gain from $V_"pgate"$ to $V_"ngate"$], $#qty[0.98][V/V]$,
    [DC Gain from $V_"ngate"$ to $V_"pgate"$], $#qty[1.01][V/V]$,
  ),
) <tb4-balanced-results>

#figure(
  caption: [Testbench 4 Results of Interest (Skewed-Positive)],
  table(
    columns: (auto, auto),
    align: center + horizon,
    table.header[*Parameter*][*Value*],
    [DC Loop-Gain], $#qty[80.41][dB]$,
    [Unity Gain Bandwidth], $#qty[177.66][MHz]$,
    [Phase Margin], $#qty[64.87][deg]$,
    [Gain Margin], $#qty[17.22][dB]$,
    [Diff-Pair Gate Capacitance ($C_"x"$)], $#qty[78.76][fF]$,
    [Script $f_"z"$], $#qty[4.54][PHz]$,
    [Script $f_"p1"$], [$#qty[36.47][kHz]$],
    [Script $f_"p2"$], [$#qty[147.29][MHz]$],
    [DC Output Resistance (`dcrout`)], $#qty[368.54][ohm]$,
    [DC Res. at $V_"ngate"$ (`dcrngate`)], $#qty[56.16][kohm]$,
    [DC Res. at $V_"pgate"$ (`dcrpgate`)], $#qty[1.94][Mohm]$,
    [DC Gain from $V_"pgate"$ to $V_"ngate"$], $#qty[0.02][V/V]$,
    [DC Gain from $V_"ngate"$ to $V_"pgate"$], $#qty[34.67][V/V]$,
  ),
) <tb4-positive-results>

#figure(
  caption: [Testbench 4 Results of Interest (Skewed-Negative)],
  table(
    columns: (auto, auto),
    align: center + horizon,
    table.header[*Parameter*][*Value*],
    [DC Loop-Gain], $#qty[63.16][dB]$,
    [Unity Gain Bandwidth], $#qty[253.27][MHz]$,
    [Phase Margin], $#qty[76.30][deg]$,
    [Gain Margin], $#qty[18.65][dB]$,
    [Diff-Pair Gate Capacitance ($C_"x"$)], $#qty[78.76][fF]$,
    [Script $f_"z"$], $#qty[1.26][PHz]$,
    [Script $f_"p1"$], [$#qty[478.81][kHz]$],
    [Script $f_"p2"$], [$#qty[172.26][MHz]$],
    [DC Output Resistance (`dcrout`)], $#qty[319.52][ohm]$,
    [DC Res. at $V_"ngate"$ (`dcrngate`)], $#qty[425.33][kohm]$,
    [DC Res. at $V_"pgate"$ (`dcrpgate`)], $#qty[4.40][kohm]$,
    [DC Gain from $V_"pgate"$ to $V_"ngate"$], $#qty[100.83][V/V]$,
    [DC Gain from $V_"ngate"$ to $V_"pgate"$], $#qty[0.01][V/V]$,
  ),
) <tb4-negative-results>

The parasitic capacitance at the gate of the differential pair ($C_"x"$) remained constant at $#qty[78.76][fF]$ across all modes. Because this capacitance was constrained by limiting the differential pair width, the associated non-dominant pole remains at a sufficiently high frequency to prevent phase margin degradation within the unity-gain bandwidth.

A Python script estimated the locations of the dominant pole ($f_"p1"$) and first non-dominant pole ($f_"p2"$). To verify the efficacy of the compensation networks, the $f_"p2"$ locations were compared with and without the compensation components present. Without compensation, the skewed-positive $f_"p2"$ was measured at #qty[303.40][kHz] and the skewed-negative $f_"p2"$ was measured at #qty[527.60][kHz]. By implementing the triode-mode tuning resistors, an LHP zero was created that effectively canceled the original non-dominant poles. With compensation applied, the effective $f_"p2"$ frequencies shifted significantly higher to $#qty[147.29][MHz]$ and $#qty[172.26][MHz]$, respectively. This successful pole cancellation directly validates the robust phase margins ($> 60 degree$) achieved across all operating states.

The DC gains between the FCM output nodes ($V_"pgate"$ and $V_"ngate"$) provide insight into the Monticelli cell's behavior. In the quiescent state, the DC Gain from $V_"pgate"$ to $V_"ngate"$ ($#qty[0.98][V/V]$) and $V_"ngate"$ to $V_"pgate"$ ($#qty[1.01][V/V]$) are nearly unity. This confirms that the FCM devices (`Mpfcm` and `Mnfcm`) were correctly matched in their transconductances to symmetrically hand off the AC signal. However, in the driving states, this symmetry breaks. When PMOS is driving, `Mnfcm` absorbs the tail current while `Mpfcm` enters cut-off, collapsing the gain from $V_"pgate"$ to $V_"ngate"$ to $#qty[0.02][V/V]$. The inverse occurs when NMOS is driving.

Finally, it is important to distinguish how phase margin is estimated between Testbench 3 and Testbench 4. Testbench 3 performs a large-signal, time-domain transient simulation. Its advantage lies in exposing large-signal nonlinearities, such as variations in the triode-mode compensation resistors due to large voltage swings. However, if an instability does not trigger a massive overshoot, the time-domain estimation might mathematically overstate the phase margin. Testbench 4 relies on small-signal, open-loop frequency sweeps. This approach provides a highly accurate mathematical calculation of the phase margin at a specific DC bias point, but it remains blind to large-signal, dynamic slewing effects. Utilizing both testbenches provides a comprehensive verification of stability.


== Testbench 5 - Closed-Loop Bandwidth and Quality Factor

Testbench 5 evaluates the closed-loop frequency response of the line driver.

#figure(
  caption: [Closed-Loop Response For All Operating Modes],
  image("assets/testbench05_plot1.png"),
)

#figure(
  caption: [Testbench 5 Results of Interest],
  table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    table.header[*Operating Mode*][*DC Gain*][*Closed Loop BW*][*Quality Factor ($Q$)*],
    [Balanced], $#qty[0.99][V/V]$, $#qty[185.44][MHz]$, $1.00$,
    [Skewed-Positive], $#qty[0.99][V/V]$, $#qty[346.36][MHz]$, $1.01$,
    [Skewed-Negative], $#qty[0.99][V/V]$, $#qty[555.49][MHz]$, $1.00$,
  ),
) <tb5-results>

Across all operating modes, the DC closed-loop gain measured $#qty[0.99][V/V]$. While the open-loop DC gain is large ($A_"v,OL" approx #qty[955][V/V]$), the closed-loop architecture operates as a transimpedance amplifier driven by a current source ($I_"DAC"$).

Through small-signal analysis, applying a feedback resistor ($R_f$) from the output to the inverting input of an ideal op-amp yields a voltage-to-voltage transfer function of exactly $#qty[1][V/V]$ from the non-inverting terminal. In the AC small-signal model, the independent input DC current source acts as an open circuit ($I_"in" = 0$). Assuming an ideal op-amp, the infinite open-loop gain enforces a virtual short between the inputs ($V^- = V^+$). Applying Kirchhoff's Current Law at the inverting node yields:

$ frac(V^- - V_"out", R_f) = 0 $

Solving this equation dictates that $V^- = V_"out"$. By substituting the virtual short relationship, $V^+ = V_"out"$. Therefore, the transfer function $V_"out" \/ V^+$ evaluates to exactly $1$, confirming that the simulated closed-loop gains of $#qty[0.99][V/V]$ align with theoretical expectations.

The closed-loop bandwidths directly dictate the driver's ability to maintain signal integrity at high data rates. The bandwidth results in @tb5-results all comfortably surpass the $#qty[125][MHz]$ symbol rate of Gigabit Ethernet.

The quality factor ($Q$) provides further insight into the closed-loop pole locations. A simulated $Q > 1$ indicates that the closed-loop poles form complex-conjugate pairs, meaning the system is underdamped. This visually manifests as gain peaking in the magnitude response. Analyzing the simulation data, the operating modes are all highly stable. Ranking the responses by quality factor, the Skewed-Positive mode exhibits the highest (albeit marginal) peaking at $Q=1.01$, followed by a tie between the Balanced and Skewed-Negative modes at $Q=1.00$.

While there is a visible disparity between the PMOS and NMOS driving bandwidths ($#qty[346.36][MHz]$ vs $#qty[555.49][MHz]$), perfectly matching them would require compromising the phase margin of the NMOS path. The compensation network design prioritized phase margin performance over bandwidth matching. Because the slower PMOS bandwidth still surpasses the minimum requirement, this trade-off heavily favors the overall reliability and stability of the transmitter.

== Testbench 6 - Return Loss <tb6-rloss>

Testbench 6 evaluates the return loss (RLoss) of the transmitter, which measures how well the amplifier's closed-loop output impedance matches the $#qty[100][ohm]$ characteristic impedance of the off-chip transmission line.
The Gigabit Ethernet standard strictly requires the return loss to remain within a specific numerical template across a frequency range extending from $#qty[1][MHz]$ up to $#qty[100][MHz]$.
Specifically, the minimum required return loss is $#qty[15][dB]$ for frequencies up to $#qty[20][MHz]$.
From $#qty[20][MHz]$ to $#qty[100][MHz]$, the requirement logarithmically relaxes according to the formula $15-10 log_10 (f\/#qty[20][MHz]) "dB"$.

Fundamentally, achieving a passing RLoss requires maintaining a very low closed-loop output impedance ($Z_"out,CL"$).
This value is heavily dependent on the open-loop output impedance ($Z_"out,OL"$) and the loop gain (LG), defined by the relationship: $Z_"out,CL"approx Z_"out,OL"\/(1+"LG")$.

During this optimization phase, minimizing the ground current presented a severe challenge for this specification.
By constraining the quiescent current ($I_"Q"$) to $#qty[1][mA]$ to save power, the intrinsic output resistance ($r_"ds"$) of the class AB output devices inherently increased, thereby raising the open-loop output impedance.
To increase the RLoss performance and prevent signal reflection, the first-stage DC gain was pushed aggressively high.
This high loop gain effectively suppressed the elevated $Z_"out,OL"$ via feedback, allowing the design to pass the specification while still operating at a minimal ground current.

The Python script verifies the RLoss performance against the template for both operating states.
As shown in @tb6-balanced and @tb6-biased, the output impedance remains sufficiently low across the required bandwidth.
Both modes pass the Gigabit Ethernet return loss constraints without requiring any further compromise to the static power dissipation.

#figure(
  caption: "Return Loss Performance, Balanced.",
  image("assets/testbench06_data0_plot2.png"),
) <tb6-balanced>

#figure(
  caption: "Return Loss Performance, Biased.",
  image("assets/testbench06_data1_plot2.png"),
) <tb6-biased>

== Testbench 7 - Total Harmonic Distortion <tb7-thd>

Testbench 7 evaluates the total harmonic distortion (THD) of the line driver. THD is a frequency-domain metric that quantifies the linearity of an amplifier by measuring the energy present in unwanted harmonic frequencies relative to the fundamental frequency when a pure sine wave is applied.

For a Gigabit Ethernet transmitter, high linearity is critical. If the amplifier compresses or distorts the signal, the distinct voltage levels of the PAM-5 encoding will blur together, severely degrading the performance of the receiver. To retain high signal integrity, the linearity specification requires that for a $#qty[1][MHz]$, full-scale output, the THD must be less than $0.5%$ evaluated up to the 40th harmonic.

#figure(
  caption: [Testbench 7 Sinusoidal Output Response],
  image("assets/testbench07_plot1.png"),
) <tb7-sinusoid>

#figure(
  caption: [Normalized Output Voltage FFT Magnitude Spectrum],
  image("assets/testbench07_plot2.png"),
) <tb7-fft>

Based on the sinusoidal output and FFT analysis shown in @tb7-sinusoid and @tb7-fft, the final optimized design comfortably passes this specification. The simulated THD up to the 40th harmonic was measured at $0.0853%$ ($#qty[61.38][dB]$). The time-domain data utilized for this FFT yielded a maximum interpolated output voltage of $#qty[1.07][V]$ and a minimum interpolated output voltage of $#qty[-1.07][V]$.

Achieving this degree of linearity while minimizing the ground current required careful optimization. Reducing the class AB quiescent current ($I_"Q"$) to $#qty[1][mA]$ inherently pushes the output devices closer to their non-linear cut-off regions, risking severe crossover distortion. Furthermore, reducing the tail current ($I_"tail"$) to $#qty[400][uA]$ lowered the differential pair's transconductance, threatening to collapse the open-loop DC gain.

Because closed-loop linearity relies heavily on high loop gain to suppress distortion via negative feedback, the effective width of the differential pair was increased to restore the first-stage gain. Coupled with the precise $g_m$ matching of the Monticelli cell (FCM) devices to smoothly hand off current between the PMOS and NMOS drivers, the design maintained enough corrective feedback to suppress harmonic distortion without burning excess static power.

== Testbench 8 - Gigabit Ethernet Template 1

Testbench 8 simulates the large-signal transient response of the line driver to verify compliance with the Gigabit Ethernet Template 1 specification. This template enforces strict upper and lower voltage bounds on the output pulse shape to guarantee that the transmitted signal can be reliably decoded by a receiver at the other end of the transmission line.

To conduct this test, the simulation drives the amplifier with a specific sequence that mimics the impulse response of a standard digital signal processing (DSP) finite impulse response (FIR) filter, mathematically represented as $0.75 + 0.25z^(-1)$. Physically, this is accomplished by first injecting the maximum DAC current ($#qty[600][uA]$) for the first symbol, immediately followed by one-third of that maximum current ($#qty[200][uA]$) for the second symbol.

#figure(
  caption: [Template 1 Transient Response],
  image("assets/testbench08_plot1.png"),
) <tb8-response>

As demonstrated in @tb8-response, the final design satisfies the Template 1 criteria. The output waveform is clean with minimal ringing. The waveform lasts for the required $#qty[30][ns]$ duration. The peak amplitude reached $#qty[997][mV]$, fitting comfortably within the required voltage bounds. To align the data with the template bounds, a minor time shift of $#qty[3.33][ns]$ was applied, ultimately confirming that the duration, peak, and overall pulse shaping are fully compliant.

Meeting this rigid transient specification while minimizing the static ground current was a significant design challenge. Because the tail current ($I_"tail"$) was aggressively reduced to $#qty[400][uA]$ to save power, the folded cascode stage was operating near its slew-rate limit. To shape the $#qty[5][ns]$ $0 \- 95%$ rise time required by the standard without violating the template boundaries, the feedback filter network had to be precisely tuned.

The initial feedback components were calculated mathematically: $R_"f,initial"=#qty[2.08][kohm]$ and $C_"f,initial"=#qty[813][fF]$. However, because the amplifier possesses finite bandwidth and its own parasitic capacitances, these ideal values caused the waveform to slightly deviate from the template center. Through iterative tuning, the resistance was lowered to limit the peak voltage, and the capacitance was adjusted to correct the settling time. The final optimized filter values, $R_"f"=#qty[1.80][kohm]$ and $C_"f"=#qty[800][fF]$, align the output pulse squarely within the Template 1 bounds.
