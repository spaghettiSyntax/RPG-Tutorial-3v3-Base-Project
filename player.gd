extends CharacterBody2D

@export var move_speed : float = 100.0
@export var ground_layer : TileMapLayer
@export var encounter_rate : float = 0.1 #10% chance to battle a monster
@export var monsters : Array[EnemyData]
@export var party_members : Array[CharacterData]

var distance_traveled : float = 0.0
var party_status : Array = []

const ENCOUNTER_THRESHOLD : float = 50.0 # Check every 50 pixels

func _ready():
	# Loop through the starter cards and build our active party
	for member in party_members:
		# Create a dictionary to track real-time stats
		var status = {
			"data": member,
			"max_health": member.max_health,
			"current_health": member.max_health
		}
		
		party_status.append(status)

func _physics_process(delta: float) -> void:
	# We use the custom actions we just defined!
	var input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_direction * move_speed
	
	move_and_slide()
	
	# 1. Track distance
	if velocity.length() > 0:
		distance_traveled += velocity.length() * delta
		
		if distance_traveled > ENCOUNTER_THRESHOLD:
			distance_traveled = 0.0
			check_for_encounter()
			
func check_for_encounter():
	# 2. Get the tile we are standing on
	var map_pos = ground_layer.local_to_map(global_position)
	var tile_data = ground_layer.get_cell_tile_data(map_pos)
	
	# 3. Check our 'invisible paint'
	# Add "tile_data and" to make sure a tile actually exists
	if tile_data and tile_data.get_custom_data("is_encounter_zone"):
		print("Stepped on Monster Stones!")
		
		# 4. Roll The Dice!
		if randf() < encounter_rate:
			print("BATTLE STARTED!")
			# Pick a random monster
			var random_monster = monsters.pick_random()
			print("A wild " + random_monster.name + " appears!")
			SignalBus.encounter_started.emit(random_monster)
