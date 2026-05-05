#counter(heading).update(0)
#set heading(numbering: "A", supplement: [Appendix])
#show heading: it => {
  set align(center)
  set text(12pt)
  block(sticky: true, [Appendix #(counter(heading).display()): #(it.body)])
}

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
  deg: sym.degree,
)

= CMOS process technology characterization results <process-characterization>
#figure(
  table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: left + horizon,
    table.header[*Parameter*][*Value*][*Notes*],

    $k'_n$, $#qty[133.522][uA/V^2]$, [],
    $V_(T 0 n)$, $#qty[787.749][mV]$, [],
    $2 Phi_(F n)$, $#qty[1.073][V]$, [],
    $gamma_n$, $#qty[1.043][V^1/2]$, [],
    $lambda_n$, $#qty[601.645][mV^-1]$, $l_n = #qty[0.30][um]$,
    $lambda_n$, $#qty[143.984][mV^-1]$, $l_n = #qty[0.50][um]$,
    $lambda_n$, $#qty[79.526][mV^-1]$, $l_n = #qty[0.70][um]$,
    $lambda_n$, $#qty[53.998][mV^-1]$, $l_n = #qty[1.00][um]$,
  ),
  caption: "NMOS Process Characterization Results",
) <nmos-process-characterization>

#figure(
  table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: left + horizon,
    table.header[*Parameter*][*Value*][*Notes*],

    $k'_p$, $#qty[25.856][uA/V^2]$, [],
    $V_(T 0 p)$, $#qty[-613.611][mV]$, [],
    $2 Phi_(F p)$, $#qty[1.035][V]$, [],
    $gamma_p$, $#qty[1.051][V^1/2]$, [],
    $lambda_p$, $#qty(per-mode: "power")[205.977][mV^-1]$, $l_p = #qty[0.30][um]$,
    $lambda_p$, $#qty(per-mode: "power")[66.683][mV^-1]$, $l_p = #qty[0.50][um]$,
    $lambda_p$, $#qty(per-mode: "power")[41.186][mV^-1]$, $l_p = #qty[0.70][um]$,
    $lambda_p$, $#qty(per-mode: "power")[26.079][mV^-1]$, $l_p = #qty[1.00][um]$,
  ),
  caption: "PMOS Process Characterization Results",
) <pmos-process-characterization>

The ratio of $k_n'/k_p'=5.16$, this is because the mobility of electrons, (the majority carrier in NMOS devices) is more mobile than holes, (the majority carrier in PMOS devices).

= Wide-swing cascode current mirror design <curr-mir>

To design the high-swing current mirrors shown in @current-mirrors, four different device dimensions must be tuned: $W$, $L$, $L_"cas"$, and $L_"x"$. To simplify the design space, the cascode length $L_"cas"$ is set equal to the base length $L$, and $L$ is restricted to four discrete values: #qty[0.30][um], #qty[0.50][um], #qty[0.70][um], and #qty[1.00][um].

The primary design objective is to find a width ($W$) and a triode device length ($L_"x"$) that produce the desired ON voltage ($V_"ON"$) and drain-to-source voltage ($V_"DS"$). The target absolute-valued $V_"ON"$ for both `MP1` and `MN1` was set to #qty[125][mV]. Incorporating a 15% overhead, the target $V_"DS"$ is defined as:
$ V_"DS" = (1+0.15) dot V_"ON" $
This results in a target $V_"DS"$ of #qty[144][mV] ($|V_"DS"| = #qty[144][mV]$ for PMOS).

Achieving these targets ensures the wide-swing cascode remains in saturation. The minimum voltage required across the structure is $V_"swing,min" = V_"ON" + V_"DS" = #qty[125][mV] + #qty[144][mV] = #qty[269][mV]$. Consequently, for the NMOS current source, the $V_"ngate"$ node can swing as low as #qty[269][mV] above ground. Conversely, for the PMOS current source, the $V_"pgate"$ node can swing as high as #qty[269][mV] below $V_"DD"$ (which is #qty[3.031][V]).

To systematically satisfy these targets, an optimization method using differential evolution was employed to iterate upon $W$ and $L_"x"$. The error landscapes from this evolutionary process are shown in @nmos-curr-mir-err for the NMOS devices and @pmos-curr-mir-err for the PMOS devices.

#figure(
  grid(
    columns: 2,
    gutter: 5pt,
    image("assets/error_landscape_NMOS_L0.30um.png", width: 90%),
    image("assets/error_landscape_NMOS_L0.50um.png", width: 90%),

    image("assets/error_landscape_NMOS_L0.70um.png", width: 90%),
    image("assets/error_landscape_NMOS_L1.00um.png", width: 90%),
  ),
  caption: "NMOS current mirror optimization landscape",
) <nmos-curr-mir-err>

#figure(
  grid(
    columns: 2,
    gutter: 5pt,
    image("assets/error_landscape_PMOS_L0.30um.png", width: 90%),
    image("assets/error_landscape_PMOS_L0.50um.png", width: 90%),

    image("assets/error_landscape_PMOS_L0.70um.png", width: 90%),
    image("assets/error_landscape_PMOS_L1.00um.png", width: 90%),
  ),
  caption: "PMOS current mirror optimization landscape",
) <pmos-curr-mir-err>

The final optimized design parameters, along with their simulated output resistances ($R_"out"$) at a base multiplier of $m=1$, are summarized in @nmos-curr-mir-results and @pmos-curr-mir-results.

#align(
  center,
  grid(
    columns: 2,
    gutter: 20pt,
    [
      #figure(
        caption: "NMOS current mirror results",
        table(
          columns: (auto, auto, auto, auto),
          align: left + horizon,
          table.header[*$L_n$/$L_(c a s n)$*][*$W_n$*][*$L_(n x)$*][*$R_"out"$*],
          $#qty[0.30][um]$, $#qty[1.61][um]$, $#qty[0.70][um]$, $#qty[4.05][Mohm]$,
          $#qty[0.50][um]$, $#qty[3.04][um]$, $#qty[3.25][um]$, $#qty[21.36][Mohm]$,
          $#qty[0.70][um]$, $#qty[4.38][um]$, $#qty[4.73][um]$, $#qty[49.29][Mohm]$,
          $#qty[1.00][um]$, $#qty[6.39][um]$, $#qty[6.41][um]$, $#qty[76.64][Mohm]$,
        ),
      )<nmos-curr-mir-results>
    ],
    [
      #figure(
        caption: "PMOS current mirror results",
        table(
          columns: (auto, auto, auto, auto),
          align: left + horizon,
          table.header[*$L_p$/$L_(c a s p)$*][*$W_p$*][*$L_(p x)$*][*$R_"out"$*],
          $#qty[0.30][um]$, $#qty[8.47][um]$, $#qty[1.08][um]$, $#qty[14.22][Mohm]$,
          $#qty[0.50][um]$, $#qty[15.35][um]$, $#qty[2.60][um]$, $#qty[61.62][Mohm]$,
          $#qty[0.70][um]$, $#qty[21.71][um]$, $#qty[3.74][um]$, $#qty[102.38][Mohm]$,
          $#qty[1.00][um]$, $#qty[31.60][um]$, $#qty[5.43][um]$, $#qty[158.19][Mohm]$,
        ),
      )<pmos-curr-mir-results>
    ],
  ),
)

It is important to note that the output resistance of the current mirror is inversely proportional to the drain current ($r_(d s) prop 1/I_D$). Because the total current scales by a factor of the device multiplier $m$ ($I_"total"=m dot 10 mu"A"$), the effective output resistance of the scaled current source decreases by that same factor. Therefore, for a device with multiplier $m$, the expected output resistance is approximately $R_"out,base"\/m$.

= NMOS output stage device sizing and characterization <nmos-out>

The NMOS output stage device, labeled as `Mnout` in @amplifier, operates as the low-side driver for the class AB output stage. To size this device, the primary consideration is its ability to handle the maximum current flow when the output is skewed-negative, while ensuring it remains in saturation during this event.

To begin, two overhead factors, $beta$ and $rho$, are chosen to be $20%$. The maximum expected current draw must then be calculated as:
$ I_"max" = I_"Q" + I_"load,max" + I_"DAC,max" $
The quiescent current, $I_"Q"$, is chosen to be $#qty[1][mA]$. The maximum current drawn by the transmission line load, $I_"load,max"$, is calculated as $V_"pk" dot (1 + beta) / R_"load"$, which equals $#qty[12][mA]$. Lastly, the maximum current pushed/drawn by the DAC, $I_"DAC,max"$, is specified as $#qty[600][uA]$. Thus, the maximum current the device will pass is no more than $#qty[13.6][mA]$.

Next, the desired $V_"DS"$ is set to the expected minimum voltage: $V_"cm" - (V_"pk" dot (1 + beta))$. This indicates $V_"DS"$ will drop as low as $#qty[450][mV]$. The target ON voltage, $V_"ON"$, is then chosen such that $V_"ON" = V_"DS" / (1 + rho)$, resulting in a target of $#qty[375][mV]$. Using these parameters, the device must be sized to produce this $V_"ON"$ when subjected to its lowest $V_"DS"$ and passing the worst-case $I_"max"$.

The channel length is set to the process minimum, $#qty[0.30][um]$, to minimize parasitic capacitances. Therefore, only the width of the device is adjusted until the target $V_"ON"$ is achieved under the aforementioned worst-case conditions. The final optimized NMOS output device utilizes a width of $#qty[1.42][um]$, a length of $#qty[0.30][um]$, and $100$ parallel devices.

#figure(
  caption: [NMOS output device properties],
  table(
    columns: (auto, auto, auto),
    inset: 10pt,
    table.header[*Parameter*][*Skewed-Negative*][*Quiescent*],
    $g_m$, $#qty[28.38][mA/V]$, $#qty[11.81][mA/V]$,
    $g_(d s)$, $#qty[7.19][mA/V]$, $#qty[0.22][mA/V]$,
    $r_(d s)$, $#qty[139][ohm]$, $#qty[4500][ohm]$,
    $g_m r_(d s)$, $3.94$, $53.18$,
    $g_m R_"load"$, $2.838$, $1.181$,
    $f_T$, $#qty[20.98][GHz]$, $#qty[9.80][GHz]$,
    $C_(g d)$, $#qty[118][fF]$, $#qty[50][fF]$,
    $C_(g s)$, $#qty[130][fF]$, $#qty[148][fF]$,
    $C_(d s)$, $#qty[198][fF]$, $#qty[56][fF]$,
    $V_"gate"$, $#qty[1.468][V]$, $#qty[906][mV]$,
    $C_"gate"$, $#qty[2.31][pF]$, $#qty[1.238][pF]$,
  ),
) <nmos-out-props>

With the physical sizing established, the high-frequency characteristics can be analyzed. The effective capacitance at the gate of the NMOS output device ($C_"ngate"$) is heavily influenced by the Miller effect. Because the compensation capacitor ($C_(1c)=#qty[450][fF]$) and the parasitic gate-to-drain capacitance ($C_(g d)$) bridge the input and output of the gain stage, their effective capacitance seen at the gate is multiplied by the voltage gain across the device ($1+g_m R_"load"$). Thus, $C_"ngate"$ is calculated as:
$
  C_"ngate" = C_(g s) + [(1+g_m R_"load") dot (C_(g d) + C_c)]
$
The calculated values for both the quiescent and skewed-negative states are shown in @nmos-out-props.

To ensure the device is fast enough to drive the target application, the unity current-gain frequency ($f_T$) must be evaluated. The Gigabit Ethernet symbol rate is $#qty[125][MHz]$. Because $f_T$ for this device is in the $10\-20#unit[GHz]$ range ($f_T approx g_m \/ (2pi(C_"gs" + C_"gd"))$), it is orders of magnitude higher than the $#qty[125][MHz]$ symbol rate. Therefore, the device bandwidth is more than sufficient for this application.

Finally, to facilitate the slew rate (SR) performance characterization in the main report, the maximum effective capacitance at the gate of the NMOS output stage device is computed as:
$
  C_"ngatemax" = "max"{C_"ngate,quiescent", C_"ngate,driving"} = #qty[2.31][pF]
$
Additionally, the absolute gate voltage difference required to transition the device between these states is:
$
  Delta V_"ngate" = |V_"ngate,quiescent" - V_"ngate,driving"| = |#qty[906][mV] - #qty[1.468][V]| = #qty[562][mV]
$

= PMOS output stage device sizing and characterization <pmos-out>

The PMOS output stage device, labeled as `Mpout` in @amplifier, operates as the high-side driver for the class AB output stage. Because the PMOS and NMOS devices are intended to match very closely on opposing sides of the output, the sizing methodology is nearly identical to that of the NMOS device, with adjustments made for high-side voltage constraints.

To begin, two overhead factors, $beta$ and $rho$, are chosen to be $20%$. The maximum expected current draw must then be calculated as:
$ I_"max" = I_"Q" + I_"load,max" + I_"DAC,max" $
The quiescent current, $I_"Q"$, is chosen to be $#qty[1][mA]$. The maximum current drawn by the transmission line load, $I_"load,max"$, is calculated as $V_"pk" dot (1 + beta) / R_"load"$, which equals $#qty[12][mA]$. Lastly, the maximum current pushed/drawn by the DAC, $I_"DAC,max"$, is specified as $#qty[600][uA]$. Thus, the maximum current the device will pass is no more than $#qty[13.6][mA]$.

Because the PMOS is a high-side device, the maximum output voltage must be considered:
$ V_"out,max" = V_"cm" + (V_"pk" dot (1 + beta)) = #qty[2.85][V] $
The desired source-to-drain voltage ($V_"SD"$) is then defined as $V_"DD" - V_"out,max"$, which is $#qty[450][mV]$. The target ON voltage, $V_"ON"$, is chosen such that $V_"ON" = V_"SD" / (1 + rho)$, resulting in a target of $#qty[375][mV]$. Using these parameters, the device must be sized to produce this $V_"ON"$ when subjected to its lowest $V_"SD"$ and passing the worst-case $I_"max"$.

The channel length is set to the process minimum, $#qty[0.30][um]$, to minimize parasitic capacitances. Therefore, only the width of the device is adjusted until the target $V_"ON"$ is achieved under the worst-case conditions. The final optimized PMOS output device utilizes a width of $#qty[8.08][um]$, a length of $#qty[0.30][um]$, and $100$ parallel devices.

#figure(
  caption: [PMOS output device properties],
  table(
    columns: (auto, auto, auto),
    inset: 10pt,
    table.header[*Parameter*][*Skewed-Negative*][*Quiescent*],
    $g_m$, $#qty[45.70][mA/V]$, $#qty[14.09][mA/V]$,
    $g_(d s)$, $#qty[5.01][mA/V]$, $#qty[92.74][uA/V]$,
    $r_(d s)$, $#qty[199][ohm]$, $#qty[10783][ohm]$,
    $g_m r_(d s)$, $9.12$, $151.98$,
    $g_m R_"load"$, $4.570$, $1.409$,
    $f_T$, $#qty[5.92][GHz]$, $#qty[1.89][GHz]$,
    $C_(g d)$, $#qty[274][fF]$, $#qty[267][fF]$,
    $C_(g s)$, $#qty[984][fF]$, $#qty[947][fF]$,
    $C_(d s)$, $#qty[405][fF]$, $#qty[304][fF]$,
    $V_"gate"$, $#qty[2.16][V]$, $#qty[2.56][V]$,
    $C_"gate"$, $#qty[3.35][pF]$, $#qty[1.95][pF]$,
  ),
) <pmos-out-props>

With the physical sizing established, the high-frequency characteristics can be analyzed. The effective capacitance at the gate of the PMOS output device ($C_"pgate"$) is heavily influenced by the Miller effect. Because the compensation capacitor ($C_(2c)=#qty[150][fF]$) and the parasitic gate-to-drain capacitance ($C_(g d)$) bridge the input and output of the gain stage, their effective capacitance seen at the gate is multiplied by the voltage gain across the device ($1+g_m R_"load"$). Thus, $C_"pgate"$ is calculated as:
$
  C_"pgate" = C_(g s) + [(1+g_m R_"load") dot (C_(g d) + C_c)]
$
The calculated values for both the quiescent and skewed-negative states are shown in @pmos-out-props.

To ensure the device is fast enough to drive the target application, the unity current-gain frequency ($f_T$) must be evaluated. The Gigabit Ethernet symbol rate is $#qty[125][MHz]$. Because $f_T$ for this device is in the $1\-5#unit[GHz]$ range ($f_T approx g_m \/ (2pi(C_"gs" + C_"gd"))$), it is orders of magnitude higher than the $#qty[125][MHz]$ symbol rate. Therefore, the device bandwidth is more than sufficient for this application.

Finally, to facilitate the slew rate (SR) performance characterization in the main report, the maximum effective capacitance at the gate of the PMOS output stage device is computed as:
$
  C_"pgatemax" = "max"{C_"pgate,quiescent", C_"pgate,driving"} = #qty[3.35][pF]
$
Additionally, the absolute gate voltage difference required to transition the device between these states is:
$
  Delta V_"pgate" = |V_"pgate,quiescent" - V_"pgate,driving"| = |#qty[2.56][V] - #qty[2.16][V]| = #qty[400][mV]
$

= Floating current mirror (FCM) device sizing and characterization <fcm-sizing>

The Floating Current Mirror (FCM) devices, labeled as `Mpfcm` and `Mnfcm` in @amplifier, form the core of the Monticelli class AB control circuit.
To ensure proper biasing and signal transfer, a standalone FCM bias circuit (operating at $I_"bias" = I_"ref" = #qty[10][uA]$ with a multiplier of $m=1$) is utilized to generate the required bias voltages, $V_"pfcm"$ and $V_"nfcm"$.

When sizing the FCM devices, the primary constraint is ensuring their transconductance ($g_m$) characteristics are as identical as possible.
This is necessitated by the required balance between the skewed-positive and skewed-negative outputs.

The initial size of the FCM devices was chosen to match the current mirror devices designed in Appendix B.
Because PMOS and NMOS devices have different mobilities, their initial $g_m$ values were not equal.
An iterative approach was used to bring the $g_m$ values together.
The geometric mean of the two $g_m$ values was taken to be the new target:
$
  g_"m,target" = sqrt(g_"m,nmos" dot g_"m,pmos")
$
Then, a new width was determined for each device using the scaling ratio:
$
  W_"new" = W_"old" dot (g_"m,target" / g_"m,old")
$
This process was repeated until the two $g_m$ values converged.
The final designed geometries and their matched $g_m$ values (simulated at $m=1$) are shown in @fcm-results.

#figure(
  caption: [Floating current mirror results],
  table(
    columns: (auto, auto, auto, auto),
    inset: 10pt,
    table.header[*NMOS Parameter*][*Value*][*PMOS Parameter*][*Value*],
    $L_n$, $#qty[0.30][um]$, $L_p$, $#qty[0.30][um]$,
    $W_n$, $#qty[1.74][um]$, $W_p$, $#qty[6.57][um]$,
    $g_"m,n"$, $#qty[130][uA/V]$, $g_"m,p"$, $#qty[130][uA/V]$,
  ),
) <fcm-results>

Looking at the structure as a common-gate amplifier, the input signal is applied to the source of the FCM device, and the output is taken at the drain.
The gain of this common-gate configuration is approximately $A_v approx g_"m,fcm" dot R_"out"$.
Because `Mpfcm` and `Mnfcm` are explicitly sized to have matching $g_m$ values, the voltage gain from the top of the cell ($V_"pgate"$) to the bottom ($V_"ngate"$) is tightly controlled.
This allows the cell to smoothly transfer the AC signal from the folded cascode stage to both output devices simultaneously without severe attenuation.

In the balanced (quiescent) mode, the main job of the FCM (Monticelli cell) is to provide a constant potential difference between the gates of the two output transistors (`Mpout` and `Mnout`).

A constant bias current ($I_x$) flows down from the folded cascode stage and passes through the FCM devices.
Because of how the FCM devices are sized and connected, this current creates a very specific, stable voltage drop between the top node ($V_"pgate"$) and the bottom node ($V_"ngate"$).

This constant voltage separation pushes the gates of both output transistors apart just enough so that they are both slightly "on" at the same time.
This ensures that the target quiescent current ($I_Q$) of $#qty[1][mA]$ flows continuously through the output stage while the amplifier is resting.
By keeping both devices conducting a small amount of current, the circuit is always "warmed up" and ready to push or pull current into the load, completely avoiding the crossover distortion that occurs if the transistors had to turn on from a fully off state.

During large-signal transient events, the Monticelli cell @monticelli1986quad as a dynamic current-steering mechanism to control the class AB stage:
- PMOS Driving (Skewed-Positive):
  When the output is driven high, the $V_"pgate"$ node drops to turn on `Mpout` heavily, pushing massive current into the load.
  During this state, the NMOS FCM device (`Mnfcm`) absorbs the entire $#qty[400][uA]$ bias current coming from the folded cascode stage.
  Consequently, the PMOS FCM device (`Mpfcm`) is completely starved of current and enters the cut-off region ($I_d approx #qty[0][A]$).
  Because `Mpfcm` shuts off, the voltage at $V_"ngate"$ drops, effectively ensuring the low-side `Mnout` device is completely shut off and does not fight the PMOS driver.
- NMOS Driving (Skewed-Negative):
  Conversely, when the output is driven low, the $V_"ngate"$ node rises to turn on `Mnout` heavily.
  Here the exact opposite current steering occurs: `Mpfcm` now absorbs the full $#qty[400][uA]$ bias current.
  This starves `Mnfcm`, forcing it into cut-off ($I_d approx #qty[0][A]$).
  With `Mnfcm` turned off, the voltage at $V_"pgate"$ is allowed to rise, cleanly shutting off the high-side `Mpout` device.