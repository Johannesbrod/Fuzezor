extends CanvasLayer


func fade_in():
	$FadeAnimation.play("fade_in")
	$FadeTextAnimation.play("text_fade_out")


func fade_out():
	if Globals.current_level == 8:
		$LevelText.text = "No more levels :( \n thanks for playing!"
	else:
		$LevelText.text = "Level " + str(Globals.current_level)
	
	$InfoText.visible = false
	$FadeAnimation.play("fade_out")
	await($FadeAnimation.animation_finished)
	
	$FadeTextAnimation.play("text_fade_in")
	await($FadeTextAnimation.animation_finished)


func show_info():
	$InfoText.visible = true
