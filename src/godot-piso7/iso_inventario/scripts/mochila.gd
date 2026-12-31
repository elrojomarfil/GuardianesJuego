class_name InvMochila
extends RefCounted
## La cuadrícula: qué hay, dónde, dado vuelta o no. No sabe nada de la pantalla ni del capítulo.

var ancho := 8
var alto := 5
var cosas: Array[Dictionary] = [] ## {id, x, y, gira, n}
var fichas: Dictionary ## datos/objetos.json

static func lee_fichas() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://iso_inventario/datos/objetos.json"))
func _init(f: Dictionary, w := 8, h := 5) -> void: fichas = f; ancho = w; alto = h

func ocupa(c: Dictionary, gira: Variant = null) -> Vector2i: var f: Dictionary = fichas[c.id]; var g: bool = c.gira if gira == null else gira; return Vector2i(int(f.h), int(f.w)) if g else Vector2i(int(f.w), int(f.h))
func rect(c: Dictionary) -> Rect2i: return Rect2i(Vector2i(c.x, c.y), ocupa(c))
func en(p: Vector2i) -> Dictionary:
	for c in cosas: if rect(c).has_point(p): return c
	return {}
## Las que pisa ese lugar, sin contar una.
func pisa(r: Rect2i, menos := {}) -> Array: return cosas.filter(func(c): return not is_same(c, menos) and rect(c).intersects(r))
func adentro(r: Rect2i) -> bool: return Rect2i(0, 0, ancho, alto).encloses(r)
func entra(c: Dictionary, p: Vector2i, gira: bool) -> bool: var r := Rect2i(p, ocupa(c, gira)); return adentro(r) and pisa(r, c).is_empty()
## El primer lugar libre, de arriba a la izquierda para abajo; primero derecha y después dada vuelta. Vector3i(x, y, gira) o x -1.
func hueco(c: Dictionary) -> Vector3i:
	for g in [c.gira, not c.gira]: for y in alto: for x in ancho: if entra(c, Vector2i(x, y), g): return Vector3i(x, y, int(g))
	return Vector3i(-1, 0, 0)
func pone(c: Dictionary, p: Vector2i, gira: bool) -> bool:
	if not entra(c, p, gira): return false
	c.x = p.x; c.y = p.y; c.gira = gira; if not _esta(c): cosas.append(c)
	return true
func _esta(c: Dictionary) -> bool: return cosas.any(func(q): return is_same(q, c))
## Mueve una arriba de otra: si la otra entra en el lugar que quedó libre, se cambian.
func cambia(c: Dictionary, p: Vector2i, gira: bool) -> bool:
	if pone(c, p, gira): return true
	var r := Rect2i(p, ocupa(c, gira)); var l := pisa(r, c); if l.size() != 1 or not adentro(r) or not _esta(c): return false
	var o: Dictionary = l[0]; var antes := [c.x, c.y, c.gira, o.x, o.y, o.gira]; c.x = p.x; c.y = p.y; c.gira = gira
	for q: Vector2i in [Vector2i(antes[0], antes[1])]: for g: bool in [o.gira, not o.gira]: if entra(o, q, g): o.x = q.x; o.y = q.y; o.gira = g; return true
	c.x = antes[0]; c.y = antes[1]; c.gira = antes[2]; return false
func total(id: String) -> int:
	var n := 0; for c in cosas: if c.id == id: n += c.n
	return n
func pila(id: String) -> int: return int(fichas[id].get("pila", 1))
## Suma de a poco: primero completa las que ya hay, después abre lugares nuevos. Devuelve lo que no entró, y en tocadas quedan las que cambiaron.
func suma(id: String, n: int, tocadas: Array = []) -> int:
	for c in cosas: if n > 0 and c.id == id and c.n < pila(id): var k := mini(n, pila(id) - c.n); c.n += k; n -= k; tocadas.append(c)
	while n > 0:
		var c := {"id": id, "x": 0, "y": 0, "gira": false, "n": mini(n, pila(id))}; var h := hueco(c); if h.x < 0: return n
		pone(c, Vector2i(h.x, h.y), h.z == 1); n -= c.n; tocadas.append(c)
	return 0
## Saca de las que menos tienen.
func resta(id: String, n: int) -> void:
	var l := cosas.filter(func(c): return c.id == id); l.sort_custom(func(a, b): return a.n < b.n)
	for c in l: var k := mini(n, c.n); c.n -= k; n -= k; if c.n <= 0: saca(c)
func saca(c: Dictionary) -> void: for i in cosas.size(): if is_same(cosas[i], c): cosas.remove_at(i); return
## Junta dos montones de lo mismo.
func junta(c: Dictionary, con: Dictionary) -> bool:
	if c.id != con.id or con.n >= pila(c.id): return false
	var k := mini(c.n, pila(c.id) - con.n); con.n += k; c.n -= k; if c.n <= 0: saca(c)
	return true
## Acomoda todo de nuevo, de lo más grande a lo más chico. Si así no entra, lo deja como estaba.
func ordena(ademas := {}) -> bool:
	var antes := cosas.map(func(c): return [c, c.x, c.y, c.gira]); var l := cosas.duplicate(); if ademas: l.append(ademas)
	l.sort_custom(func(a, b): var p := ocupa(a, false); var q := ocupa(b, false); return p.x * p.y > q.x * q.y if p.x * p.y != q.x * q.y else String(a.id) < String(b.id)); cosas.clear()
	for c in l:
		c.gira = false; var h := hueco(c)
		if h.x < 0:
			cosas.clear(); for q in antes: q[0].x = q[1]; q[0].y = q[2]; q[0].gira = q[3]; cosas.append(q[0])
			return false
		pone(c, Vector2i(h.x, h.y), h.z == 1)
	return true
func a_dic() -> Dictionary: return {"alto": alto, "cosas": cosas.map(func(c): return c.duplicate())}
func de_dic(d: Dictionary) -> void:
	alto = int(d.get("alto", alto)); cosas.clear()
	for q in d.get("cosas", []): if fichas.has(q.id): var c := {"id": String(q.id), "x": int(q.x), "y": int(q.y), "gira": bool(q.gira), "n": int(q.n)}; pone(c, Vector2i(c.x, c.y), c.gira)
