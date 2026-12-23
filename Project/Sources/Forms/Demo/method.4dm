// NewYearCountdown — animated by cs.hero

Case of

		//______________________________________________________
	: (Form event code=On Load)

		Form.transition:=cs.hero.ElementTransition.new()
		Form.countdown:=cs.NewYearCountdown.new(Form.transition)
		Form.countdown.startNewYear()

		//______________________________________________________
	: (Form event code=On Timer)

		Form.transition.onTimer()

		//______________________________________________________
	: (Form event code=On Clicked)

		Case of 

			: (FORM Event.objectName="btn_ten")

				Form.countdown.start(10)

			: (FORM Event.objectName="btn_real")

				Form.countdown.startNewYear()

		End case

		//______________________________________________________
	: (Form event code=On Unload)

		SET TIMER(0)

		//______________________________________________________
End case
