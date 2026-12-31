class_name InvLlevaNave
extends InvLleva
## Josefa adentro de la nave: despertó sin nada. El traje y el arma que encuentra.
func titulo_mochila() -> String: return "LO QUE LLEVA JOSEFA"
func columnas() -> int: return 8
func puestos() -> Array: return ["traje"] if j.tomero == j.jos else []
func de_arranque() -> Dictionary: return {}
func con_boton() -> bool: return j.tomero == j.jos and super()
func cuanto() -> Dictionary: return {"plasma": int(j.guarda.has("arma") or j._parte > 1)}
func carga_de(_id: String, _n: int) -> void: pass
func puede(_id: String) -> String: return ""
func detalle(id: String) -> String: return "TRABADA: HAY QUE ESPERAR" if j.jos.trabada > 0.0 else "CALOR: %d %%" % roundi(j.jos.calor * 100.0) if id == "plasma" else ""
