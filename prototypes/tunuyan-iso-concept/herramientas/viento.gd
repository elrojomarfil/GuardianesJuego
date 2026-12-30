# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Filma el viento: godot --path . --fixed-fps 30 --write-movie x.avi -s herramientas/viento.gd
func _init() -> void:
	seed(3); var j = load("res://juego.tscn").instantiate(); root.add_child(j)
	for i in 4: await process_frame
	j.titulo = 0.0; j._negro = 0.0; j._hechos.tuBaja = true; j._hechos.llego = true; j._guarda.va = 0; j.historia.acomoda(0); j.hud.visible = false
	j.tomero.pos = Vector2(16, 24); j.foco = Vector3(16, 0.8, 24); j.mundo._siembra(j.tomero.pos, 60); j.poseidos.map(func(z): z.pos = Vector2(-55, 55))
	for i in 150: await process_frame
	quit()
