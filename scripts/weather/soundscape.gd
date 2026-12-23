extends Node

const RATE := 16000
var clips := {}
var loop := AudioStreamPlayer.new()
var effects := AudioStreamPlayer.new()
var footsteps := AudioStreamPlayer.new()
var bell := AudioStreamPlayer3D.new()
var rng := RandomNumberGenerator.new()
var enabled := true
var inside := false
var drone := AudioStreamPlayer.new()
var source := AudioStreamPlayer3D.new()
var drops := AudioStreamPlayer3D.new()
var output := AudioServer.get_driver_name() != "Dummy"

func setup(world: Node, phone: Vector3):
	rng.seed = 113
	for pair in [["storm",6.0],["bell",1.45],["step",0.24],["click",0.105],["thunder",3.2],["gate",1.15],["pipe",2.4],["relay",0.82],["drip",0.69],["hum",5.0],["tile_step",0.45]]:
		clips[pair[0]] = synth(pair[0],pair[1])
	for node in [loop,effects,footsteps,drone]: add_child(node)
	for node in [source,drops]:
		world.add_child(node)
		node.max_distance = 23.0
		node.unit_size = 4.8
	drone.stream = clips.hum
	world.add_child(bell)
	bell.position = phone
	bell.stream = clips.bell
	bell.max_distance = 21.0
	bell.unit_size = 5.0
	loop.stream = clips.storm
	if output: loop.play()

func synth(kind: String, seconds: float) -> AudioStreamWAV:
	var count := int(RATE*seconds)
	var data := PackedByteArray()
	data.resize(count*2)
	var low := 0.0
	var wind := 0.0
	for i in count:
		var t := float(i)/RATE
		var n := rng.randf_range(-1,1)
		low = lerpf(low,n,0.26)
		wind = lerpf(wind,low,0.024)
		var v := 0.0
		match kind:
			"storm":
				v = (low*0.16+n*0.041+wind*0.52)*(0.84+sin(TAU*t/seconds)*0.16)
				v += (sin(t*TAU*49)+sin(t*TAU*49.5))*0.009
			"hum": v = (sin(TAU*58*t)+sin(TAU*58.6*t))*0.023+sin(TAU*116*t)*0.011+wind*0.059
			"tile_step": v = (sin(t*585)*0.23+low*0.53+wind*1.7)*exp(-t*29)+sin(t*905)*0.048*exp(-t*9)
			"pipe": v = (sin(t*1013)+sin(t*987)+sin(t*319))*0.065*exp(-t*1.76)+low*0.49*exp(-t*18)
			"relay": v = (low*0.67+sin(t*633)*0.22)*exp(-fmod(t,0.21)*35)*exp(-t*2.45)
			"drip": v = sin(t*4560+atan(t*27)*58)*0.148*exp(-t*10)+low*0.17*exp(-t*33)
			"step": v = (wind*3.9+low*0.33+sin(t*365)*0.17)*exp(-t*24)
			"click": v = (low+0.3*sin(6100*t))*exp(-t*63)
			"thunder": v = (wind*2.8+low*0.13+sin(195*t)*0.12)*exp(-1.18*t)*(0.78+sin(t*18)*0.21)
			"bell": v = (sin(5121*t)+sin(6762*t))*exp(-5*fmod(t,0.33))*0.088*(1-t/seconds)
			"gate": v = (sin(930*t+sin(t*43))*0.12+low*0.31+wind*1.3)*exp(-2.9*t)
		data.encode_s16(i*2,int(clampf(v,-1,1)*32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if kind in ["storm","hum"]:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav

func interior(value: bool):
	inside = value
	if value and output: drone.play()
	else: drone.stop()
	source.stop()
	drops.stop()
	bell.stop()

func at(id: String, pos: Vector3):
	if not enabled or not output: return
	var speaker := drops if id=="drip" else source
	speaker.global_position = pos
	speaker.stream = clips[id]
	speaker.play()

func mix(amount: float):
	drone.volume_db = -1 if enabled else -80
	if inside: amount *= 0.11
	loop.volume_db = linear_to_db(maxf(0.0001,amount*0.86)) if enabled else -80
	if not enabled:
		bell.stop()
		source.stop()
		drops.stop()
		effects.stop()
		footsteps.stop()

func play(id: String):
	if not enabled or not output: return
	if id=="bell":
		bell.play()
		return
	effects.stream = clips[id]
	effects.play()

func step(running: bool):
	if not enabled or not output: return
	footsteps.stream = clips.tile_step if inside else clips.step
	footsteps.pitch_scale = rng.randf_range(0.85,1.13)
	footsteps.volume_db = -3 if running else -6
	footsteps.play()

func stop_all():
	drone.stop()
	drops.stop()
	source.stop()
	loop.stop()
	footsteps.stop()
	effects.stop()
	if is_instance_valid(bell): bell.stop()
