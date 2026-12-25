extends Area3D

func interact(player: Node) -> void:
	if not player.has_method("add_item"):
		return
	var coins := int(player.inventory.get("Монеты", 0))
	if coins >= 3:
		player.inventory["Монеты"] = coins - 3
		player.add_item("Сухой паёк", 1)
