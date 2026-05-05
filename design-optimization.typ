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
  us: "μs",
)

= Design Optimization

== Tail Current and Differential Pair Design Optimization <tail-current>
The optimization of this line driver required a delicate balance between minimizing the static power dissipation (ground current) and maintaining sufficient slew rate and DC loop gain.
The tail current ($I_"tail"$) serves as the primary lever for this trade-off, directly influencing both the transient response and the quiescent power of the folded-cascode first stage.

For the final design, the tail current source multiplier was set to $40$.
Given the reference current of $#qty[10][uA]$, this results in a tail current of $I_"tail" = #qty[400][uA]$.

The primary function of the tail current in the context of transient performance is setting the slew rate (SR) of the folded cascode stage.
To calculate the SR, the dominant capacitive components must be identified using the analytical methods discussed in @wyers2026lecture.
Using the maximum effective gate capacitances ($C_"ngatemax"$ and $C_"pgatemax"$) derived in @nmos-out and @pmos-out, the slew rates are governed by @eq:slew-rate-nmos and @eq:slew-rate-pmos and computed as follows:
$
  "SR"_"nmos" & = frac(I_"tail", C_"ngatemax") = frac(#qty[400][uA], #qty[2.31][pF]) = #qty[173.16][V/us] \
$ <eq:slew-rate-nmos>
$
  "SR"_"pmos" & = frac(I_"tail", C_"pgatemax") = frac(#qty[400][uA], #qty[3.35][pF]) = #qty[119.40][V/us]
$ <eq:slew-rate-pmos>

The above equations are simplified in that they assume only the driving device's effective gate capacitance is significant.
In reality, the class AB output stage is more complex, and the quiescent device also contributes some capacitance that must be charged/discharged.

To ensure these slew rates are adequate for a Gigabit Ethernet transmitter, the time required to charge and discharge these capacitances must be evaluated using the absolute gate voltage differences ($Delta V_"ngate"$ and $Delta V_"pgate"$) calculated in the appendices:
$
  Delta t_"nmos" & = frac(Delta V_"ngate", "SR"_"nmos") = frac(#qty[562][mV], #qty[173.16][V/us]) = #qty[3.25][ns] \
$
$
  Delta t_"pmos" & = frac(Delta V_"pgate", "SR"_"pmos") = frac(#qty[400][mV], #qty[119.40][V/us]) = #qty[3.35][ns]
$
The maximum transition time is therefore:
$
  Delta t_"max" = max{Delta t_"nmos", Delta t_"pmos"} = #qty[3.35][ns]
$
The Gigabit Ethernet symbol period is $#qty[8][ns]$, and the standard Template 1 test is modeled around a $0-95%$ rise/fall time of $#qty[5][ns]$.
Because the computed $Delta t_"max"$ of $#qty[3.35][ns]$ is comfortably beneath the $#qty[5][ns]$ template requirement, the $I_"tail"$ sizing is sufficient for this application.
During optimization of the amplifier, slew-rate limiting was a major challenge when reducing the ground current.
The final design sits on the brink of being slew-rate limited, and is very nearly as fast as it could possibly be given the MOSFET process used.

While a larger $I_"tail"$ would further improve the slew rate, it would severely penalize the ground current.
The total ground current is dominated by the output stage quiescent current ($I_Q$) and the folded cascode branch currents ($I_p$).
To ensure the cascode devices never enter a zero-current state (which would drastically slow down the circuit), the branch currents must be sized to handle the tail current steering plus an additional bias current ($I_x$). Thus, $I_p = I_"tail"\/2 + I_x$.
With $I_x = #qty[400][uA]$ and $I_"tail" = #qty[400][uA]$, $I_p$ is set to $#qty[600][uA]$.
Consequently, minimizing the total static ground current ($approx I_Q + 2I_p$) heavily relies on keeping $I_"tail"$ as small as possible.

However, reducing $I_"tail"$ negatively impacts the DC loop gain of the first stage. The DC gain is directly proportional to the transconductance ($g_"m1"$) of the PMOS differential pair, as defined in @eq:gm1:
$
  A_"v1" approx g_"m1" R_"out" \
$
$
  g_"m1" approx sqrt(2 k'_p (W_1/L_1) (I_"tail"/2))
$ <eq:gm1>
As shown in @eq:gm1, when $I_"tail"$ is decreased to save power, $g_"m1"$ inherently decreases, taking the DC gain down with it. To compensate for this loss in gain, the effective width of the differential pair ($W_1$) must be increased.

This introduces the final design trade-off: significantly increasing $W_1$ increases the parasitic gate capacitance ($C_"gs"$) of the differential pair. If this capacitance becomes too large, it pulls the non-dominant pole at the input to lower frequencies, degrading the phase margin (PM) and threatening the stability of the amplifier.

To resolve this multi-variable challenge, the differential pair was designed with a slightly longer-than-minimum channel length ($L_1 = #qty[0.35][um]$) to boost intrinsic gain, and an effective width of $#qty[50][um]$ (multiplier $m=5$ and $W = #qty[10][um]$). This specific geometry generated enough transconductance to hit the DC gain targets without creating too much parasitic capacitance, allowing $I_"tail"$ to be safely minimized to $#qty[400][uA]$ while maintaining excellent phase margin and meeting the $#qty[5][ns]$ slew rate constraint.

== DC Gain Consideration <dc-gain>
Achieving a sufficient DC loop gain is critical for this line driver, as it directly governs several key performance specifications.
A high DC gain ensures tight closed-loop feedback, which maintains a highly linear and constant transimpedance gain (minimizing variations between `cltigainmax` and `cltigainmin`).
This linearity is mandatory for passing the Gigabit Ethernet Template 1 output voltage accuracy test and achieving the target Total Harmonic Distortion (THD) of less than $0.5%$.
Furthermore, a high loop gain aggressively drives down the closed-loop output impedance, which is the primary mechanism for satisfying the Return Loss (RLoss) specification over the required bandwidth.

The open-loop DC gain ($A_"v,OL"$) of this two-stage topology can be approximated by @eq:open-loop-gain, which represents the product of the folded cascode first-stage gain and the class AB second-stage gain:
$
  A_"v,OL" approx (g_"m1" R_"out") dot (g_"m,AB" R_"load")
$ <eq:open-loop-gain>
In this expression, $R_"load" = #qty[100][ohm]$ represents the off-chip transmission line characteristic impedance.
The intrinsic output resistances ($r_"ds"$) of the class AB devices are omitted from this specific gain term because $R_"load"$ is a severe, low-impedance load.
When evaluating the parallel combination ($r_"ds" || R_"load"$), the heavily loaded $#qty[100][ohm]$ resistor strictly dominates the effective output resistance.

To hit the target open-loop gain (measured via `dcaolmin` as $955$ V/V), three primary design levers were optimized: $g_"m1"$, $R_"out"$, and $g_"m,AB"$.

- First Stage Transconductance ($g_"m1"$):
  As discussed previously, reducing $I_"tail"$ to minimize ground current directly reduces $g_"m1"$.
  To prevent the DC gain from collapsing, the effective width of the differential pair was increased ($W_1 = #qty[10][um], m=5$).
  This restored the necessary transconductance to drive the first-stage gain.

- First Stage Output Resistance ($R_"out"$):
  The output resistance of the folded cascode is governed by the $r_"ds"$ of the cascode current sources.
  Notably, minimizing $I_"tail"$ provides an indirect benefit here: lower bias currents naturally yield higher intrinsic device resistances ($r_"ds" prop 1/I_D$), which naturally boosts $R_"out"$.
  To push $R_"out"$ even higher, the channel lengths of the current sources could be increased.
  However, this introduces a harsh trade-off: longer channel lengths require wider devices to maintain the same saturation voltages, significantly increasing parasitic capacitances at the mirror and cascode nodes, which degrades the phase margin.
  A balanced compromise was struck by setting the base and cascode lengths to $L = #qty[0.50][um]$ (@design-parameters).
  This provided a substantial boost to $R_"out"$ over the $#qty[0.30][um]$ minimum length without severely loading the internal nodes.

- Class AB Gain ($g_"m,AB"$) and Return Loss (RLoss):
  The final gain contributor is the transconductance of the output devices.
  To minimize the static ground current, the quiescent current ($I_Q$) was strictly constrained to $#qty[1][mA]$.
  While this successfully limits power dissipation, reducing $I_Q$ decreases $g_"m,AB"$ (lowering the open-loop gain) and increases the $r_"ds"$ of the output devices.

This creates a significant challenge for the RLoss specification.
Return loss requires a very low closed-loop output impedance ($Z_"out,CL" approx Z_"out,OL" \/ (1 + "LG")$).
With $I_Q$ constrained, the open-loop output impedance ($Z_"out,OL"$) rises.
To prevent RLoss from failing, the first-stage DC gain ($g_"m1" R_"out"$) had to be pushed aggressively high.
By maximizing the folded cascode gain, the overall Loop Gain (LG) remained large enough to suppress the elevated output impedance via feedback.
This careful balancing act allowed the design to maintain a low $I_Q$ for power efficiency while relying on the high-gain first stage to comfortably pass the RLoss template.

== Bandwidth Considerations <bandwidth>
To guarantee signal integrity and meet the transient specifications of the IEEE 802.3 standard, the line driver must possess a sufficiently wide closed-loop bandwidth.

First, the numerical bandwidth targets must be defined.
The Gigabit Ethernet (1000BASE-T) protocol achieves a $#qty[1][Gbps]$ data rate, but it does not transmit at $#qty[1][GHz]$.
Instead, the data stream is distributed across four twisted-pair cables, with each pair carrying $#qty[250][Mbps]$.
By utilizing PAM-5 (Pulse Amplitude Modulation with 5 voltage levels) encoding, each symbol effectively represents two bits of data.
Consequently, the actual symbol rate transmitted over the wire is $#qty[125][MHz]$ @ieee8023ab.
Furthermore, the Return Loss (RLoss) specification strictly requires the closed-loop output impedance to remain sufficiently low across a frequency range extending up to $#qty[100][MHz]$.

The closed-loop bandwidth ($"BW"_"CL"$) of the amplifier is deeply tied to its open-loop dominant pole ($f_"p1"$) and DC loop gain ($A_"v,OL"$):
$
  "BW"_"CL" approx A_"v,OL" dot f_"p1" quad "where" quad f_"p1" approx frac(1, 2 pi R_"out" C_"dom")
$
In a standard Class A amplifier, the dominant pole is relatively static.
However, the Class AB output stage introduces significant complexity because the effective load capacitance and output device transconductance ($g_"m,AB"$) change depending on which transistor is actively driving the load.
When the PMOS is driving (skewed-positive), its massive parasitic capacitance dominates the mirror nodes. When the NMOS is driving (skewed-negative), the capacitive profile shifts.

To achieve the necessary bandwidth while maintaining stability, the compensation networks ($R_"1c"$-$C_"1c"$ and $R_"2c"$-$C_"2c"$) had to be heavily optimized.
Standard Miller compensation uses only a capacitor ($C_c$), which splits the poles but introduces a problematic Right-Half Plane (RHP) zero at $omega_z = g_"m,AB" \/ C_c$.
This RHP zero severely degrades the phase margin and artificially limits the maximum achievable bandwidth.

By introducing triode-mode devices acting as tuning resistors ($R_"1c"$ and $R_"2c"$) in series with the compensation capacitors, the problematic RHP zero was pushed into the Left-Half Plane (LHP), as modeled in @eq:lhp-zero:
$
  omega_"z,LHP" approx frac(1, C_c (1/g_"m,AB" - R_c))
$ <eq:lhp-zero>
By carefully tuning the triode resistors ($R_"1c" = #qty[2200][ohm]$, $R_"2c" = #qty[4400][ohm]$), this new LHP zero was positioned to directly cancel the first non-dominant pole of the amplifier ($f_"p2"$).
This pole-zero cancellation is incredibly powerful: it simultaneously rescued the phase margin and allowed the dominant pole to be pushed to a higher frequency, effectively extending the closed-loop bandwidth.

Because the PMOS and NMOS devices have fundamentally different mobilities and parasitic profiles, achieving perfectly symmetrical bandwidths across all operating modes is nearly impossible without over-compensating (and thus slowing down) one of the paths.
The compensation networks were tuned independently to balance this dynamic behavior.
Ultimately, the skewed-positive (PMOS driving) closed-loop bandwidth was optimized to $#qty[346][MHz]$, and the skewed-negative (NMOS driving) bandwidth achieved $#qty[555][MHz]$.
While there is variance between the two states, both paths comfortably exceed the minimum $#qty[125][MHz]$ requirement and provide excellent margin for the $#qty[100][MHz]$ RLoss constraint.

== Stability performance and compensation networks <stability-and-compensation>
Ensuring the amplifier remains stable under all operating conditions requires maintaining a phase margin (PM) of at least $45 degree$ across all states.
The primary threat to phase margin in a two-stage amplifier is the proximity of the first non-dominant pole ($f_"p2"$) to the unity-gain frequency.
Furthermore, higher-order non-dominant poles must be pushed safely beyond the unity-gain bandwidth to prevent additional phase degradation.

To achieve robust stability margins across the highly variable class AB operating modes, the two compensation networks ($R_"1c"$-$C_"1c"$ and $R_"2c"$-$C_"2c"$) were optimized.
The standard Miller capacitors ($C_"1c"$ and $C_"2c"$) provide pole splitting, which pushes the dominant pole lower and pulls the non-dominant pole higher.
However, pure Miller compensation introduces a right-half plane (RHP) zero that severely degrades phase margin.
By placing tuning resistors in series with the compensation capacitors, this zero is moved to the left-half plane (LHP) to directly cancel the first non-dominant pole ($f_"p2"$).
Because the NMOS and PMOS output devices exhibit different transconductances and parasitic profiles, their networks were tuned independently to make their phase margin contributions comparable.

The sizing process relied heavily on the LTSpice Testbench 4 Python script, utilizing the least-squares regression algorithm for the 1-zero, 2-poles model.
Initial estimates of $C_"1c"$ and $C_"2c"$ were chosen to establish a safe baseline phase margin.
The series resistances ($R_"1c"$ and $R_"2c"$) were then iteratively tuned using the script outputs to overlap the LHP zero with the estimated $f_"p2"$ frequency.
The final optimized compensation capacitors were selected as $C_"1c" = #qty[450][fF]$ for the NMOS side and $C_"2c" = #qty[150][fF]$ for the PMOS side.
The corresponding target nulling resistances were determined to be $R_"1c" = #qty[2200][ohm]$ and $R_"2c" = #qty[4400][ohm]$.

These tuning resistors were implemented on-chip using triode-mode devices.
While longer channel lengths (such as $#qty[0.50][um]$ or $#qty[1.00][um]$) are often recommended to mitigate resistance variation due to $lambda$ effects, minimum length devices ($L = #qty[0.30][um]$) were ultimately chosen to minimize the physical footprint and parasitic capacitance footprint at the compensation nodes.
To achieve the exact target resistances, the widths were tuned to $W_"nc" = #qty[0.62][um]$ and $W_"pc" = #qty[0.62][um]$.
To verify their functionality, the quiescent operating data from LTSpice Testbench 1 was extracted.
The simulated error log confirmed the triode resistances were $#qty[2212][ohm]$ for `M1c` and $#qty[4405][ohm]$ for `M2c`, matching the targets exceptionally well.

The compensation networks serve a large role in increasing the performance of the line driver.
In Testbench 4, the open-loop Loop Gain Phase Margins comfortably exceeded the $45 degree$ specification, achieving $72.72 degree$ in the balanced state, $64.87 degree$ while PMOS driving, and $76.30 degree$ while NMOS driving.
Furthermore, the time-domain step responses in Testbench 3 confirmed phase margins of approximately $75 degree$ across all transitions (`pmp1`, `pmn1`, `pmp2`, and `pmn2`).
Visual inspection of the step responses in Testbench 3, as well as the Gigabit Ethernet Template output (`vout`) in Testbench 8, revealed exceptionally clean waveforms.
No visible pathologies, ringing, or sustained oscillations were observed, confirming the amplifier is completely stable and well-behaved.

== Feedback filter design <feedback-filter>

The feedback network utilizes a single-pole low-pass filter comprised of a parallel resistor ($R_f$) and capacitor ($C_f$) to perform the transimpedance conversion and shape the output pulse.
The initial value for the feedback resistor was determined using Ohm's Law to map the maximum DAC current ($I_"DAC,max" = #qty[600][uA]$) to the desired maximum output voltage swing.
Incorporating the $beta = 20%$ overhead factor established during the output stage sizing, the maximum expected output voltage is $V_"out,max" = V_"pk" dot (1 + beta) = #qty[1.2][V]$.
This calculation ($R_"f,initial" = V_"out,max" / I_"DAC,max"$) yielded a starting resistance of $#qty[2.0][kohm]$.
Next, the feedback capacitor was sized to shape the transient step response to properly fit the Gigabit Ethernet Template 1 specification.
The template assumes a $0-95%$ rise time ($t_r$) of $#qty[5][ns]$, which correlates to a $3"dB"$ bandwidth of approximately $#qty[94][MHz]$ using the approximation $f_"3dB" = 0.47 / t_r$.
The frequency of the filter's pole is defined as $omega = 1 / (R_f C_f) = 2 pi f_"3dB"$.
Solving for capacitance ($C_f = 1 / (2 pi R_f f_"3dB")$) and substituting the initial $#qty[2.0][kohm]$ resistor yields a starting estimate of $C_"f,initial" approx #qty[847][fF]$.
With these baseline values established, the filter was fine-tuned in LTSpice Testbench 8 to center the output waveform within the Template 1 bounds.
Because the internal amplifier has finite bandwidth and parasitic capacitances, the initial filter values required minor adjustments to ensure the amplitude and rise time perfectly fit the template.
The final optimized feedback filter components utilized in the design are $R_f = #qty[1.80][kohm]$ and $C_f = #qty[800][fF]$.

== Ground current minimization <ground-current>

The ultimate objective of this project was to minimize the static ground current while strictly satisfying all high-speed performance specifications.
As established in @tail-current, the total quiescent power dissipation is overwhelmingly dominated by the sum of the output stage quiescent current ($I_Q$) and the folded cascode bias branches ($2 I_p$).
Because $I_p$ is directly proportional to $I_"tail"$, the minimization problem simplifies to aggressively scaling down both $I_Q$ and $I_"tail"$.
$I_Q$ was minimized to $#qty[1][mA]$, which was the absolute lowest bound before the class AB transconductance dropped too far, causing the open-loop output impedance to rise and fail the Return Loss (RLoss) specification.
Simultaneously, $I_"tail"$ was reduced to $#qty[400][uA]$, representing the exact tipping point where the folded cascode slew rate and DC transconductance could just barely meet the $#qty[5][ns]$ settling time and THD requirements.
By perfectly balancing these two competing extremes and relying heavily on the compensation networks to rescue stability, the static power dissipation was optimized to its absolute lower limit.
The final simulated ground current for this design in the balanced mode is $#qty[2.5246][mA]$.
Because any further reduction in either $I_Q$ or $I_"tail"$ violates the Template 1 transient response or the $#qty[100][MHz]$ RLoss bounds, this ground current cannot be reduced any further.
