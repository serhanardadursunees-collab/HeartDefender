class_name BlockSound
extends Node

## A short, satisfying sound for every blocked arrow.
##
## Everything is synthesised at start-up, so the project needs no audio files:
## a glassy pluck (slightly inharmonic partials for the "tink") over a soft low
## thump that gives it weight. Each hit randomises pitch and volume a little so
## fast blocking never turns into a machine-gun repeat.

const SAMPLE_RATE := 44100
const DURATION := 0.30
const ATTACK := 0.0015
const PEAK := 0.85

# Glassy pluck.
const BASE_FREQ := 660.0
const PARTIALS := [1.0, 2.0, 3.01, 4.2]
const PARTIAL_GAINS := [1.0, 0.30, 0.12, 0.05]
const DECAY := 0.07
const BEND := 0.04

# Low body + attack tick.
const THUMP_FREQ := 150.0
const THUMP_GAIN := 0.38
const THUMP_DECAY := 0.035
const TICK_TIME := 0.004
const TICK_GAIN := 0.30

const VOLUME_DB := -7.0
const VOICES := 4

var _stream: AudioStreamWAV
var _players: Array[AudioStreamPlayer] = []
var _cursor := 0


func _ready() -> void:
	_stream = _build_stream()
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.stream = _stream
		player.volume_db = VOLUME_DB
		add_child(player)
		_players.append(player)


## Plays the block sound. `soft` is used when the fading ghost shield caught the
## arrow instead of the real one.
func play(soft := false) -> void:
	var player := _next_player()
	player.pitch_scale = randf_range(0.94, 1.06)
	player.volume_db = VOLUME_DB + randf_range(-1.0, 0.5) - (4.0 if soft else 0.0)
	player.play()


func _next_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	var player := _players[_cursor]
	_cursor = (_cursor + 1) % _players.size()
	return player


func _build_stream() -> AudioStreamWAV:
	var count := int(DURATION * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261202
	var peak := 0.0

	for i in count:
		var t := float(i) / SAMPLE_RATE
		var value := _sample(t, rng)
		samples[i] = value
		peak = maxf(peak, absf(value))

	var data := PackedByteArray()
	data.resize(count * 2)
	var gain := PEAK / maxf(peak, 0.0001)
	for i in count:
		var value := clampf(samples[i] * gain, -1.0, 1.0)
		data.encode_s16(i * 2, int(value * 32767.0))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _sample(t: float, rng: RandomNumberGenerator) -> float:
	var attack := minf(t / ATTACK, 1.0)
	var env := attack * exp(-t / DECAY)

	# The pitch starts a touch high and settles, which reads as a pluck.
	var freq := BASE_FREQ * (1.0 + BEND * exp(-t * 50.0))
	var tone := 0.0
	for k in PARTIALS.size():
		tone += PARTIAL_GAINS[k] * sin(TAU * freq * PARTIALS[k] * t)

	var thump := THUMP_GAIN * sin(TAU * THUMP_FREQ * t) * exp(-t / THUMP_DECAY)
	thump *= minf(t / 0.002, 1.0)

	var tick := 0.0
	if t < TICK_TIME:
		tick = (rng.randf() * 2.0 - 1.0) * (1.0 - t / TICK_TIME) * TICK_GAIN

	return tone * env + thump + tick
