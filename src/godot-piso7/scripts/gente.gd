class_name Gente
extends SpriteMundo
## Alguien del Cap. 5 que no pelea: los voluntarios, los médicos, los enfermos en los catres y los tapados con una sábana.
## Está quieto, camina hasta donde se le diga o hace algo; si el diálogo es suyo, habla. Lo mueve su lugar (cap5.gd).

var j: Juego
var quien := "" ## cómo empiezan sus cuadros en la hoja cap5
var voz := "" ## con qué nombre habla en los diálogos
var x := 0.0
var cara := 1
var zona := "piso"
var de_hoja := "cap5" ## en qué hoja están sus dibujos
var haciendo := "quieto" ## "": un dibujo solo, sin animación propia
var pie := 2.0 ## cuánto baja el dibujo desde la línea del piso
var alto := 0.0
var _t := randf() * 3.0
var _una := false
var _cuadro := -1.0 ## si alguien más le dice por dónde va el dibujo, de 0 a 1
var _al_terminar := Callable()
var _meta := INF
var _vel := 44.0
var _al_llegar := Callable()
var _hondo := 0.0
var anda := "camina" ## cómo va cuando no corre: con una caja, por ejemplo

func nacer(juego: Juego, como: String, donde: float, mira: int, lejos := 0.0, su_voz := "") -> void:
	j = juego
	quien = como
	voz = su_voz
	x = donde
	cara = mira
	hondo = lejos
	_hondo = lejos
	preparar(de_hoja, load("res://arte/%s.png" % de_hoja), load("res://arte/%s-n.png" % de_hoja), Color(0, 1, 0), j.vp_sil)

## Cambia lo que hace. una_vez: se queda en el último cuadro y después sigue con al_terminar.
func hace(que: String, una_vez := false, al_terminar := Callable()) -> void:
	if haciendo == que and not una_vez:
		return
	haciendo = que
	_cuadro = -1.0
	_una = una_vez
	_al_terminar = al_terminar
	_t = 0.0

## Va caminando o corriendo hasta donde, y al llegar hace lo que sigue. lejos: también se mete hacia el fondo.
func va(donde: float, corre := false, al_llegar := Callable(), lejos := hondo) -> void:
	_meta = donde
	_vel = 92.0 if corre else 44.0
	_al_llegar = al_llegar
	_hondo = lejos
	hace("corre" if corre else anda)

func yendo() -> bool:
	return _meta != INF

## Lo deja quieto ahí.
func planta_en(donde: float, mira: int) -> void:
	_meta = INF
	x = donde
	cara = mira
	hace("quieto")

func paso(dt: float) -> void:
	if not visible:
		return
	_t += dt
	hondo = move_toward(hondo, _hondo, dt * 70.0)
	if _meta != INF:
		var falta := _meta - x
		if absf(falta) > 0.5:
			cara = 1 if falta > 0.0 else -1
			x = move_toward(x, _meta, _vel * dt)
		elif absf(hondo - _hondo) < 0.5:
			_meta = INF
			hace("quieto")
			if _al_llegar.is_valid():
				var f := _al_llegar
				_al_llegar = Callable()
				f.call()
	elif voz != "" and haciendo in ["quieto", "habla"]:
		hace("habla" if j.hud.habla() == voz else "quieto")
	dibuja()

func dibuja() -> void:
	var k := quien + ("_" + haciendo if haciendo != "" else "")
	if Datos.cuadros.anims.has(k):
		var a: Array = Datos.cuadros.anims[k]
		var i := int(_t * a[1]) if _cuadro < 0.0 else int(_cuadro * int(a[0]))
		if _una and i >= int(a[0]):
			_una = false
			i = int(a[0]) - 1
			_t = float(i) / a[1]
			var f := _al_terminar
			_al_terminar = Callable()
			if f.is_valid():
				f.call()
				if not visible:
					return
		k += "_%d" % (i % int(a[0]))
	var c := medida(k)
	if c.size() > 4: # recortado: cuánto se corrió el medio y cuánto aire tenía abajo
		poner(k, x - c[2] / 2.0 + c[4] * cara, Datos.PISO + pie - c[3] - alto - c[5], cara < 0)
		return
	poner(k, x - c[2] / 2.0, Datos.PISO + pie - c[3] - alto, cara < 0)
