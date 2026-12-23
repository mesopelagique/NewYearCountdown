/*
NewYearCountdown — a countdown to midnight and its fireworks, driven by Hero (cs.hero).

Above ten seconds it is a clock. Then each digit pops in (font size, easeOutBack) and
fades into the night before the next one. At zero: the year, and fireworks.

A burst is a rocket (easeOutQuad) then a ring of sparks: out on easeOutCubic, and down on
easeInQuad — gravity — while their colour goes back to the sky's, as there is no opacity
in 4D forms.

Store the instance in Form.countdown, the callbacks read it from there.
*/

property transition : cs.hero.ElementTransition
property year : Integer
property isCelebrating : Boolean:=False
property showDuration : Integer:=15000  // of the fireworks, in ms
property colours : Collection:=[0x00FFD166; 0x00FF5D73; 0x0064DFDF; 0x00B388FF; 0x0080ED99; 0x00FFFFFF]

property _night : Integer
property _stageW : Real
property _stageH : Real
property _middle : Real  // y the digits are centred on
property _deadline : Real
property _showEnd : Real
property _rockets : Integer:=0
property _sparks : Integer:=0  // per rocket

Class constructor($transition : cs.hero.ElementTransition)

	This.transition:=$transition

	var $stage:=cs.hero.ElementState.new("stage")
	This._night:=$stage.backgroundColor
	This._stageW:=$stage.width
	This._stageH:=$stage.height

	var $digit:=cs.hero.ElementState.new("digit")
	This._middle:=($digit.top+$digit.bottom)/2

	While (OBJECT Get type(*; "rocket_"+String(This._rockets+1))#Object type unknown)

		This._rockets:=This._rockets+1

	End while

	While (OBJECT Get type(*; "spark_1_"+String(This._sparks+1))#Object type unknown)

		This._sparks:=This._sparks+1

	End while

	// MARK:- [Public]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Count down to the next 1st of January, on this computer's clock
Function startNewYear()

	var $today : Date:=Current date
	var $midnight : Date:=Add to date(!00-00-00!; Year of($today)+1; 1; 1)

	This.start((($midnight-$today)*86400)-(Current time+0))

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Count down from a number of seconds
Function start($seconds : Real)

	This.year:=Year of(Current date)+1
	This.isCelebrating:=False
	This._deadline:=Milliseconds+($seconds*1000)

	OBJECT SET VISIBLE(*; "digit"; False)
	OBJECT SET VISIBLE(*; "wish"; False)
	OBJECT SET VISIBLE(*; "clock"; False)

	This._tick()

	// MARK:- [Countdown]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _tick()

	var $left : Integer:=Round((This._deadline-Milliseconds)/1000; 0)

	OBJECT SET VISIBLE(*; "clock"; $left>10)

	Case of

			//______________________________________________________
		: ($left<=0)

			This._celebrate()

			return

			//______________________________________________________
		: ($left>10)

			var $days : Integer:=$left\86400
			OBJECT SET TITLE(*; "clock"; (($days>0) ? (String($days)+" d  ") : "")+String(Time($left%86400); HH MM SS))

			//______________________________________________________
		Else

			This._pop(String($left); 200; This.colours[$left%This.colours.length])

			//______________________________________________________
	End case

	// Aim at the next whole second, so that late frames do not add up
	var $ms : Real:=(This._deadline-(($left-1)*1000))-Milliseconds
	This.transition.animate("metronome").duration(($ms>1) ? $ms : 1).then(Formula(Form.countdown._tick())).start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// A digit arrives…
Function _pop($text : Text; $size : Integer; $colour : Integer)

	OBJECT SET TITLE(*; "digit"; $text)

	var $animation:=This.transition.animate("digit")\
		.from(This._digit(40; This._night))\
		.to(This._digit($size; $colour))\
		.duration(320)\
		.easing("easeOutBack")

	If (Not(This.isCelebrating))

		$animation.then(Formula(Form.countdown._fade($1)))

	End if

	$animation.start()
	OBJECT SET VISIBLE(*; "digit"; True)

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// …and goes back into the night
Function _fade($animation : cs.hero.ElementAnimation)

	This.transition.animate("digit")\
		.from($animation.toState)\
		.to(This._digit(130; This._night))\
		.duration(560)\
		.easing("easeInQuad")\
		.start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Text hangs from the top of its box: move the box to keep the digit centred as it grows
Function _digit($size : Integer; $colour : Integer) : Object

	return {top: This._middle-($size*0.6); height: $size*1.3; fontSize: $size; foregroundColor: $colour}

	// MARK:- [Fireworks]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _celebrate()

	This.isCelebrating:=True
	This._showEnd:=Milliseconds+This.showDuration

	This._pop(String(This.year); 150; 0x00FFD166)

	OBJECT SET VISIBLE(*; "wish"; True)
	This.transition.animate("wish")\
		.from({foregroundColor: This._night})\
		.to({foregroundColor: 0x00FFFFFF})\
		.duration(900)\
		.start()

	var $i : Integer

	For ($i; 1; This._rockets)

		This._launch($i; ($i-1)*380)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _launch($i : Integer; $delay : Integer)

	var $name : Text:="rocket_"+String($i)
	var $x : Real:=60+(Random%(This._stageW-120))
	var $y : Real:=50+(Random%(This._stageH*0.45))

	OBJECT SET COORDINATES(*; $name; $x-2; This._stageH; $x+2; This._stageH+10)
	OBJECT SET VISIBLE(*; $name; True)

	This.transition.animate($name)\
		.to({left: $x-2; top: $y})\
		.delay($delay)\
		.duration(750+(Random%300))\
		.easing("easeOutQuad")\
		.then(Formula(Form.countdown._burst($1.target)))\
		.start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _burst($rocket : Text)

	var $state:=cs.hero.ElementState.new($rocket)
	var $x : Real:=($state.left+$state.right)/2
	var $y : Real:=$state.top
	var $colour : Integer:=This.colours[Random%This.colours.length]
	var $radius : Real:=65+(Random%60)
	var $prefix : Text:="spark_"+Substring($rocket; 8)+"_"
	var $k : Integer

	OBJECT SET VISIBLE(*; $rocket; False)

	For ($k; 1; This._sparks)

		var $angle : Real:=(($k*2)*3.14159265)/This._sparks
		var $reach : Real:=(($k%2)=0) ? $radius : ($radius*0.62)  // two rings
		var $name : Text:=$prefix+String($k)

		This.transition.animate($name)\
			.from({left: $x-3; top: $y-3; width: 6; height: 6; foregroundColor: $colour; backgroundColor: $colour})\
			.to({left: ($x-2)+($reach*Cos($angle)); top: ($y-2)+($reach*Sin($angle)); width: 5; height: 5; foregroundColor: $colour; backgroundColor: $colour})\
			.duration(520)\
			.easing("easeOutCubic")\
			.then(Formula(Form.countdown._fall($1)))\
			.start()

		OBJECT SET VISIBLE(*; $name; True)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _fall($animation : cs.hero.ElementAnimation)

	var $to:=$animation.toState.copy()
	$to.top:=$to.top+34
	$to.bottom:=$to.top+2
	$to.right:=$to.left+2
	$to.foregroundColor:=This._night
	$to.backgroundColor:=This._night

	This.transition.animate($animation.target)\
		.from($animation.toState)\
		.to($to)\
		.duration(750)\
		.easing("easeInQuad")\
		.then(Formula(Form.countdown._out($1.target)))\
		.start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// The first spark of a burst sends the next rocket
Function _out($spark : Text)

	OBJECT SET VISIBLE(*; $spark; False)

	var $parts : Collection:=Split string($spark; "_")

	If (($parts[2]="1") && This.isCelebrating && (Milliseconds<This._showEnd))

		This._launch(Num($parts[1]); Random%500)

	End if
