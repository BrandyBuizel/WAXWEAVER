extends Item
class_name ItemFood

@export var foodType :int = 0

@export var healingAmount :int = 1

#@export var hungerAmount :int = 0

## in seconds
@export var eatTime :float = 1.0

@export var particleColor :Color = Color.WHITE

@export var statusInflictors :Array[StatusInflictor] = []
