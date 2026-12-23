class_name Puente
extends Node
## Une el piso 7 con el resto del juego. En el juego publicado, index.html abre esta versión en un marco encima suyo y le habla
## con window.piso7Entra(json); cuando Josefa baja al 6, de acá sale window.parent.piso7Sale(json). El otro lado es piso7-godot.js.
## Si se abre sola, no hace nada.

signal entra(estado: Dictionary)
signal musica(si: bool)
signal pausa

const GUARDA_CADA := 2.0 ## segundos entre avisos de cómo va, por si el navegador corta los gráficos

var unido := false ## adentro del juego publicado
var _js: JavaScriptObject
var _llamadas: Array[JavaScriptObject] = [] # si no quedan guardadas, Godot las borra

func _ready() -> void:
	if not OS.has_feature("web"):
		return
	unido = bool(JavaScriptBridge.eval("(() => { try { return window.parent !== window && typeof window.parent.piso7Sale === 'function'; } catch (e) { return false; } })()"))
	if not unido:
		return
	_js = JavaScriptBridge.get_interface("window")
	_js.piso7Entra = _llamada(func(a: Array) -> void:
		var d: Variant = JSON.parse_string(str(a[0]))
		if d is Dictionary:
			dormir(false)
			entra.emit(d))
	_js.piso7Musica = _llamada(func(a: Array) -> void: musica.emit(bool(a[0])))
	_js.piso7Pausa = _llamada(func(_a: Array) -> void: pausa.emit())
	dormir(true)

## Avisa que ya se puede entrar. Si el juego estaba esperando, contesta en el acto con piso7Entra: por eso se llama recién cuando
## las señales de arriba están conectadas (si no, esa entrada se pierde y queda el departamento vacío, sin linterna).
func listo() -> void:
	if unido:
		_js.parent.piso7Listo()

func _llamada(f: Callable) -> JavaScriptObject:
	_llamadas.append(JavaScriptBridge.create_callback(f))
	return _llamadas[-1]

func guarda(estado: Dictionary) -> void:
	_js.parent.piso7Guarda(JSON.stringify(estado))

func sale(estado: Dictionary) -> void:
	_js.parent.piso7Sale(JSON.stringify(estado))
	dormir(true)

## Mientras se juega en otro piso, esto no gasta batería.
func dormir(si: bool) -> void:
	get_tree().paused = si
	RenderingServer.render_loop_enabled = not si
	_js.piso7Audio(not si)
	Engine.max_fps = 4 if si else 0
