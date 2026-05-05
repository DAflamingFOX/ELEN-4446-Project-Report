= Project Overview

The primary goal of this project is to design, simulate, and optimize a CMOS class AB transimpedance line driver for a Gigabit Ethernet (IEEE 802.3) PHY (physical interface) transceiver @ieee8023ab @babanezhad1999100mhz @pan2014full.
Within the PHY, the portion of the device responsible for interfacing outside of the IC, a digital-to-analog (DAC) converter translates outgoing digital bitstreams into high-speed analog currents.
The designed line driver, shown in @ethernet-driver, acts as a transimpedance amplifier (TIA), taking the DAC current and converting it into a proportional output voltage.
Unlike a general-purpose amplifier designed for high-impedance internal nodes, a line driver must push signals across heavily loaded, low-impedance off-chip transmission lines without severe attenuation or distortion.
To drive these loads efficiently, the design employs a class AB output stage.
By biasing the transistors to conduct for slightly more than half the cycle, class AB eliminates the severe crossover distortion of highly efficient class B amplifiers while vastly outperforming the poor power efficiency of a typical class A design @poduval2016class @hogervorst1994compact @opteynde1990cmos.
Optimizing this power dissipation is a critical focus; a transceiver that maintains gigabit speeds at a fraction of the power offers a massive market advantage by reducing thermal management requirements and lowering operational costs in large-scale networking environments.

To achieve these goals, the core transmitter architecture utilizes a type B folded cascode amplifier.
A folded cascode is classified by the polarity of its differential pair and the folding direction; a Type A configuration utilizes an NMOS differential pair folded up into PMOS cascodes, wheras a type B configuration uses a PMOS differential pair folded down into NMOS cascodes @gupta2004analysis.
As shown in @amplifier, this design employs the type B topology.
For this project, the signal processing is divided between two single-ended amplifiers, see @ethernet-driver. While a fully-differential line driver could be implemented, it would necessitate the addition of a complex common-mode feedback (CMFB) loop.