<div align="center">

<h1>iptimer</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="layer" src="https://img.shields.io/badge/layer-L4-2E3440?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Tick · Capture · Guard — Timers, RTC, WDT, PWM, QEI, TDC, ADC, DAC, and ACMP. (12 packages).</sub>

</div>

<hr>

<h3>Packages</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small><small>Package</small></small></th><th align="center" valign="middle"><small><small>Maturity</small></small></th><th align="center" valign="middle"><small><small>Summary</small></small></th></tr>
<tr><td align="center" valign="middle"><small><small><code>acmp</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Window/hysteresis analog comparator controller with 6-bit reference tap, glitch blanking filter, and trip latch.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>adc</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Multi-channel 12-bit SAR ADC with sample timer, analog watchdog thresholds, and optional temperature sensor.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>dac</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>1st/2nd-order Sigma-Delta PDM DAC with programmable channels and optional 24-bit DDS waveform generator.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>hrpwm</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Motor/digital-power HRPWM with programmable dead-band, zero-cycle trip-zone fault shutdown, and TechDelayLineIfc fine edge control.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>pattgen</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>OpenTitan pattgen-inspired programmable serial clock and data pattern generator in Bluespec Haskell.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>pwm</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Superclass PWM with minimal default silicon and optional deadtime, polarity, phase shift, fault brake, capture, one-shot, SDM dither, and IRQ.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>qei</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Industrial quadrature encoder (X1/X2/X4) with illegal-transition detection, Z-index, velocity timer and glitch filter.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>rtc</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Real-time clock with configurable alarms, software IRQ injection and ID registers.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>sinc3</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Multi-channel 3rd-order SINC3 decimation filter (OSR 8..256, 25-bit overflow-free modulo arithmetic) with window trip comparator.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>tdc</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Multi-channel OHWR-style TDC with 32-bit coarse timestamp, thermometer-to-binary TDL decoder, and overflow IRQ.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>timer</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Several channels with compare, capture, software IRQ injection and ID registers.</small></small></td></tr>
<tr><td align="center" valign="middle"><small><small><code>wdt</code></small></small></td><td align="center" valign="middle"><small><small><code>formal</code></small></small></td><td align="center" valign="middle"><small><small>Windowed watchdog with key-protected feed, write lock, software IRQ injection and ID registers.</small></small></td></tr>
</table>
</div>

<h3>Verify</h3>

```console
$ ran lint <package>
$ ran test <package>
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
