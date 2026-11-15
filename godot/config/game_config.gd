class_name GameConfig
extends Resource
## Every number that needs tuning lives here (NF-03).
## Edit the values in game_config.tres through the Inspector; the numbers
## below are the defaults, carried over from the browser proof of concept.

@export_group("Driving")
## Forward acceleration at full throttle from a standstill, in m/s^2.
@export var engine_accel := 4.2
## Speed where the engine runs out of pull, in m/s (23 is about 51 mph).
@export var top_speed := 23.0
## How quickly the throttle follows the pedal. Higher is snappier.
@export var throttle_response := 2.2
## Braking, in m/s^2.
@export var brake_decel := 9.0
## Reverse acceleration, in m/s^2.
@export var reverse_accel := 2.6
## Fastest reverse speed, in m/s.
@export var reverse_top_speed := 5.0
## Pull when accelerating forward while still rolling backwards, in m/s^2.
@export var reverse_recover_accel := 7.0
## Constant slowing when coasting, in m/s^2.
@export var rolling_resistance := 0.35
## Slowing that grows with speed, per second.
@export var drag := 0.035
## Braking applied when the controls are locked (cut-scenes, free camera).
@export var locked_brake_decel := 6.0
## How quickly speed is lost while scraping a wall.
@export var hit_damping := 5.0

@export_group("Steering")
## Distance between front and rear axles, in metres.
@export var wheelbase := 2.9
## Front wheel angle at full lock when stopped, in radians.
@export var max_steer := 0.6
## How much the lock shrinks with speed. Higher is calmer at speed.
@export var steer_speed_falloff := 0.12
## How quickly the wheels follow the stick or keys.
@export var steer_response := 4.5

@export_group("Chase camera")
@export var chase_distance := 7.5
@export var chase_height := 3.0
## Height above the road the camera aims at.
@export var chase_look_height := 1.2
## How far ahead of the cab the camera aims.
@export var chase_look_ahead := 4.0
## Higher follows the cab more tightly.
@export var chase_smoothing := 5.0
@export var chase_fov := 65.0

@export_group("Free camera")
@export var free_speed := 12.0
@export var free_fast_multiplier := 4.0
## Radians per pixel of mouse movement.
@export var free_mouse_sensitivity := 0.0025
## Radians per second at full right stick.
@export var free_stick_speed := 2.2

@export_group("Clock")
## Minutes after midnight when the shift starts (22 * 60 is 10pm).
@export var clock_start_min := 1320
## Game minutes per real second (one real minute is 20 game minutes).
@export var game_min_per_sec := 0.3333
## One metre driven counts as this many metres on the meter and fuel gauge.
@export var dist_scale := 20.0

@export_group("Fare")
@export var fare_flag := 2.00
@export var fare_per_mile := 3.00
@export var fare_per_min := 0.50
@export var fare_step := 0.20

@export_group("Fuel")
@export var tank_gal := 10.0
@export var start_gal := 5.0
@export var base_mpg := 25.0
@export var price_per_gal := 2.40
@export var idle_gal_per_sec := 0.001667

@export_group("Money")
@export var finance := 10000.0
