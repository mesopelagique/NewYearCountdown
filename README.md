# NewYearCountdown

**A countdown to midnight, with fireworks, for 4D forms.** Built on [Hero](https://github.com/mesopelagique/Hero) (`cs.hero`).

<p align="center"><img src="Documentation/newyearcountdown.gif" width="600" alt="The NewYearCountdown demo — the last seconds, the year and fireworks" /></p>

## Run it

Open the project — `On Startup` opens the demo on the real countdown to 1 January. Can't wait? Click **10 seconds**.

## The digits

Above ten seconds it is a clock. Then each digit pops in on `easeOutBack` (font size) and fades into the night before the next one. Every tick aims at the next whole second of the deadline, so late frames do not add up.

## The fireworks

A rocket rises on `easeOutQuad`. Its sixteen sparks fly out on `easeOutCubic`, then fall on `easeInQuad`, which is gravity. 4D form objects have no opacity, so sparks fade by turning to the colour of the sky.

## `cs.NewYearCountdown`

```4d
Form.countdown:=cs.NewYearCountdown.new(Form.transition)
Form.countdown.startNewYear()
```

| Member | |
|:-|:-|
| `.startNewYear()` | Count down to the next 1 January, on this computer's clock. |
| `.start($seconds)` | Count down from a number of seconds. |
| `.showDuration` | Length of the fireworks, in ms. 15000 by default. |

The instance must be stored in `Form.countdown`. The form provides `stage`, `digit`, `clock`, `wish`, the hidden `metronome`, and the pools `rocket_1…n` and `spark_1_1…n_n`.
