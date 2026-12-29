class_name SkillTreeView
extends Control
## 스킬 트리: 격자 위에 촘촘히 이어진 노드들 (드래그로 이동, 휠로 확대).
## 핵심 스킬은 큰 마름모, 나머지는 작은 네모. 그림 아이콘은 코드로 그려요.

signal node_selected(id: String)

const CELL := 62.0
const NODE := 40.0
const KEY := 58.0

var game: Node
var selected: String = ""
var hovered: String = ""
var _pan: Vector2 = Vector2.ZERO
var _zoom: float = 1.0
var _dragging: bool = false
var _drag_moved: float = 0.0
var _anim: float = 0.0


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func rebuild() -> void:
	queue_redraw()


func refresh() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_anim += delta
		queue_redraw()


func state_of(id: String) -> int:
	# 0 = 잠김, 1 = 배울 수 있음, 2 = 배움
	if game.skills_owned.has(id):
		return 2
	var s := Data.skill_by_id(id)
	for r in s["req"]:
		if game.skills_owned.has(r):
			return 1
	return 0


func _center() -> Vector2:
	return size * 0.5 + _pan


func _node_pos(s: Dictionary) -> Vector2:
	var p: Vector2 = s["pos"]
	return _center() + p * CELL * _zoom


func _is_key(s: Dictionary) -> bool:
	return s.get("key", false)


func _hit(p: Vector2) -> String:
	for s in Data.SKILLS:
		var half := (KEY if _is_key(s) else NODE) * 0.55 * _zoom
		if p.distance_to(_node_pos(s)) < half:
			return s["id"]
	return ""


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = 0.0
			else:
				_dragging = false
				if _drag_moved < 6.0:
					var id := _hit(mb.position)
					if id != "":
						selected = id
						game.sfx.play("click")
						node_selected.emit(id)
			accept_event()
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			var old := _zoom
			_zoom = clamp(_zoom * (1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1), 0.55, 1.5)
			# 마우스 위치를 기준으로 확대
			var c := _center()
			_pan += (mb.position - c) * (1.0 - _zoom / old)
			accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging:
			_pan += mm.relative
			_drag_moved += mm.relative.length()
			var lim := Vector2(9 * CELL, 7 * CELL) * _zoom
			_pan = _pan.clamp(-lim, lim)
		else:
			var h := _hit(mm.position)
			if h != hovered:
				hovered = h
				if h != "" and selected == "":
					node_selected.emit(h)
		accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.095, 0.081, 0.07, 0.96))
	# 은은한 격자 점
	var c0 := _center()
	for gx in range(-9, 10):
		for gy in range(-7, 8):
			var p := c0 + Vector2(gx, gy) * CELL * _zoom
			if Rect2(Vector2.ZERO, size).has_point(p):
				draw_circle(p, 1.5, Color(0.94, 0.78, 0.56, 0.16))
	# 연결선
	for s in Data.SKILLS:
		for r in s["req"]:
			var o := Data.skill_by_id(r)
			if o.is_empty():
				continue
			var a := _node_pos(o)
			var b := _node_pos(s)
			var own_a: bool = game.skills_owned.has(r)
			var own_b: bool = game.skills_owned.has(s["id"])
			var col: Color
			if own_a and own_b:
				col = Color(1.0, 0.72, 0.25)
			elif own_a:
				col = Color(0.62, 0.48, 0.3)
			else:
				col = Color(0.5, 0.34, 0.16)
			draw_line(a, b, col.darkened(0.65), 7.0 * _zoom, true)
			draw_line(a, b, col, 3.0 * _zoom, true)
	# 노드
	for s in Data.SKILLS:
		_draw_node(s)
	var f := Kit.font_bold()
	draw_string(f, Vector2(12, size.y - 12), L.t("드래그: 이동  ·  휠: 확대/축소"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.4))


func _draw_node(s: Dictionary) -> void:
	var c := _node_pos(s)
	var key := _is_key(s)
	var half := (KEY if key else NODE) * 0.5 * _zoom
	if c.x < -half or c.y < -half or c.x > size.x + half or c.y > size.y + half:
		return
	var st := state_of(s["id"])
	var bc: Color = Data.BRANCH_COLORS[s["branch"]]
	var fill: Color
	var border: Color
	var icon_col: Color
	match st:
		2:
			fill = bc.darkened(0.15)
			border = Color(1.0, 0.82, 0.4)
			icon_col = Color(1, 1, 1)
		1:
			fill = bc.darkened(0.6)
			border = bc.lightened(0.15)
			icon_col = bc.lightened(0.55)
		_:
			# 잠긴 노드도 가지 색으로 은은하게 (사진처럼 빨강/파랑/초록 구역이 보이게)
			fill = bc.darkened(0.72)
			border = bc.darkened(0.45)
			icon_col = Color(bc.r, bc.g, bc.b, 0.55).lightened(0.15)
	if s["id"] == hovered:
		fill = fill.lightened(0.12)
	var sel: bool = s["id"] == selected
	# 빛 번짐 (배운 노드)
	if st == 2:
		var glow := 0.25 + 0.08 * sin(_anim * 2.0 + c.x * 0.01)
		draw_circle(c, half * 1.45, Color(1.0, 0.75, 0.3, glow * 0.35))
	if key:
		var pts := PackedVector2Array([c + Vector2(0, -half), c + Vector2(half, 0), c + Vector2(0, half), c + Vector2(-half, 0)])
		draw_colored_polygon(pts, fill)
		pts.append(pts[0])
		draw_polyline(pts, Color(1, 1, 1) if sel else border, (4.0 if sel else 3.0) * _zoom, true)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.set_corner_radius_all(int(7 * _zoom))
		sb.set_border_width_all(int(max(2.0, (3.0 if sel else 2.0) * _zoom)))
		sb.border_color = Color(1, 1, 1) if sel else border
		sb.anti_aliasing = true
		sb.shadow_color = Color(0, 0, 0, 0.50)
		sb.shadow_size = maxi(1, int(3 * _zoom))
		sb.shadow_offset = Vector2(0, 2 * _zoom)
		draw_style_box(sb, Rect2(c - Vector2(half, half), Vector2(half, half) * 2.0))
	var ek: String = "root" if s["eff"].is_empty() else String(s["eff"].keys()[0])
	_icon(ek, c, half * (0.5 if key else 0.6), icon_col)
	# 지금 바로 배울 수 있으면 (앞 스킬 배움 + 돈 충분) 오른쪽 위에 작은 느낌표
	if st == 1 and game.money >= int(s["cost"]):
		var br := half * 0.3 * (1.0 + 0.08 * sin(_anim * 5.0))
		var bp := c + Vector2(half * 0.82, -half * 0.82)
		draw_circle(bp, br + 1.5 * _zoom, Color(0.15, 0.05, 0.02))
		draw_circle(bp, br, Color(1.0, 0.78, 0.15))
		draw_line(bp + Vector2(0, -br * 0.55), bp + Vector2(0, br * 0.15), Color(0.2, 0.08, 0.02), max(1.5, br * 0.28), true)
		draw_circle(bp + Vector2(0, br * 0.5), max(0.8, br * 0.15), Color(0.2, 0.08, 0.02))


## 그림 아이콘 (효과 종류마다)
func _icon(k: String, c: Vector2, r: float, col: Color) -> void:
	var w: float = max(1.5, r * 0.18)
	match k:
		"power":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.7, 0.55) * r, c + Vector2(0.55, -0.7) * r, c + Vector2(0.75, -0.5) * r, c + Vector2(-0.45, 0.75) * r]), col)
			draw_line(c + Vector2(-0.55, 0.55) * r, c + Vector2(-0.9, 0.9) * r, col.darkened(0.3), w * 1.6)
		"crit":
			var pts := PackedVector2Array()
			for i in 16:
				var a := TAU * i / 16.0 - PI / 2
				pts.append(c + Vector2(cos(a), sin(a)) * r * (1.0 if i % 2 == 0 else 0.45))
			draw_colored_polygon(pts, col)
		"zap", "zap_fast":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.15, -1.0) * r, c + Vector2(-0.55, 0.1) * r, c + Vector2(-0.05, 0.1) * r,
				c + Vector2(-0.2, 1.0) * r, c + Vector2(0.55, -0.15) * r, c + Vector2(0.05, -0.15) * r]), col)
		"reach":
			draw_line(c + Vector2(-0.85, 0) * r, c + Vector2(0.85, 0) * r, col, w)
			for sd in [-1, 1]:
				draw_colored_polygon(PackedVector2Array([c + Vector2(sd * 1.0, 0) * r, c + Vector2(sd * 0.55, -0.35) * r, c + Vector2(sd * 0.55, 0.35) * r]), col)
		"care", "bomb_safe":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.9) * r, c + Vector2(0.75, -0.6) * r, c + Vector2(0.6, 0.3) * r,
				c + Vector2(0, 0.9) * r, c + Vector2(-0.6, 0.3) * r, c + Vector2(-0.75, -0.6) * r]), col)
		"refund":
			draw_arc(c, r * 0.65, 0.3, TAU - 0.6, 20, col, w, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.65, 0.05) * r, c + Vector2(1.0, -0.4) * r, c + Vector2(0.3, -0.4) * r]), col)
		"peel_all":
			draw_arc(c, r * 0.6, 0, TAU, 24, col, w * 2.0, true)
			draw_rect(Rect2(c + Vector2(0.0, 0.45) * r, Vector2(0.9, 0.35) * r), col)
		"stamina":
			draw_circle(c + Vector2(-0.38, -0.25) * r, r * 0.45, col)
			draw_circle(c + Vector2(0.38, -0.25) * r, r * 0.45, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.82, -0.08) * r, c + Vector2(0.82, -0.08) * r, c + Vector2(0, 0.9) * r]), col)
		"drain":
			draw_rect(Rect2(c + Vector2(-0.6, -0.3) * r, Vector2(1.0, 1.0) * r), col)
			draw_arc(c + Vector2(0.45, 0.2) * r, r * 0.28, -PI / 2, PI / 2, 10, col, w, true)
			for i in 2:
				draw_line(c + Vector2(-0.3 + i * 0.4, -0.5) * r, c + Vector2(-0.2 + i * 0.4, -0.9) * r, col, w * 0.8)
		"refill", "clean":
			draw_arc(c, r * 0.85, 0, TAU, 24, col, w, true)
			draw_line(c + Vector2(-0.45, 0) * r, c + Vector2(0.45, 0) * r, col, w * 1.3)
			draw_line(c + Vector2(0, -0.45) * r, c + Vector2(0, 0.45) * r, col, w * 1.3)
		"combo_time":
			draw_arc(c, r * 0.85, 0, TAU, 24, col, w, true)
			draw_line(c, c + Vector2(0, -0.55) * r, col, w)
			draw_line(c, c + Vector2(0.4, 0.15) * r, col, w)
		"overtime":
			draw_circle(c, r * 0.8, col)
			draw_circle(c + Vector2(0.35, -0.25) * r, r * 0.68, col.darkened(0.85) if col.v > 0.5 else Color(0.1, 0.08, 0.07))
		"sell":
			draw_circle(c, r * 0.85, col)
			draw_string(Kit.font(), c + Vector2(-r * 0.45, r * 0.4), "₩", HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.2), col.darkened(0.7))
		"luck":
			for d in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.3), Vector2(0.4, 0.3)]:
				draw_circle(c + d * r, r * 0.38, col)
			draw_line(c + Vector2(0, 0.3) * r, c + Vector2(0.3, 1.0) * r, col, w)
		"discount":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.9, -0.5) * r, c + Vector2(0.4, -0.5) * r, c + Vector2(0.9, 0) * r,
				c + Vector2(0.4, 0.5) * r, c + Vector2(-0.9, 0.5) * r]), col)
			draw_circle(c + Vector2(0.4, 0) * r, r * 0.13, Color(0.1, 0.08, 0.07))
		"weird":
			draw_string(Kit.font(), c + Vector2(-r * 0.4, r * 0.55), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.8), col)
		"golden":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.85, 0.55) * r, c + Vector2(-0.85, -0.5) * r, c + Vector2(-0.4, 0.0) * r,
				c + Vector2(0, -0.75) * r, c + Vector2(0.4, 0.0) * r, c + Vector2(0.85, -0.5) * r, c + Vector2(0.85, 0.55) * r]), col)
		"bill_cut":
			draw_rect(Rect2(c + Vector2(-0.6, -0.85) * r, Vector2(1.2, 1.7) * r), col)
			for i in 3:
				draw_line(c + Vector2(-0.35, -0.4 + i * 0.4) * r, c + Vector2(0.35, -0.4 + i * 0.4) * r, Color(0.1, 0.08, 0.07), w * 0.8)
		"grace":
			draw_polyline(PackedVector2Array([c + Vector2(-0.7, 0.0) * r, c + Vector2(-0.2, 0.55) * r, c + Vector2(0.75, -0.6) * r]), col, w * 1.6, true)
		"dryer":
			draw_circle(c + Vector2(0, 0.25) * r, r * 0.55, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.95) * r, c + Vector2(0.5, 0.05) * r, c + Vector2(-0.5, 0.05) * r]), col)
		"combo":
			draw_string(Kit.font(), c + Vector2(-r * 0.85, r * 0.4), "x2", HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.2), col)
		"alba":
			draw_circle(c + Vector2(0, -0.45) * r, r * 0.35, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.7, 0.9) * r, c + Vector2(-0.5, 0.05) * r, c + Vector2(0.5, 0.05) * r, c + Vector2(0.7, 0.9) * r]), col)
		"free_first":
			draw_circle(c, r * 0.45, col)
			for i in 8:
				var a := TAU * i / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.62, c + Vector2(cos(a), sin(a)) * r * 0.95, col, w)
		"double":
			draw_rect(Rect2(c + Vector2(-0.9, -0.2) * r, Vector2(0.8, 0.8) * r), col)
			draw_rect(Rect2(c + Vector2(0.1, -0.6) * r, Vector2(0.8, 0.8) * r), col)
		"sense":
			var pts := PackedVector2Array()
			for i in 21:
				var t := float(i) / 20.0
				pts.append(c + Vector2(lerp(-1.0, 1.0, t), -sin(t * PI) * 0.55) * r)
			for i in range(19, 0, -1):
				var t := float(i) / 20.0
				pts.append(c + Vector2(lerp(-1.0, 1.0, t), sin(t * PI) * 0.55) * r)
			draw_colored_polygon(pts, col)
			draw_circle(c, r * 0.3, Color(0.1, 0.08, 0.07))
		"coin_find", "coin_sell", "coin_disc", "coin_up", "coin_lev", "coin_moon", "coin_safe":
			# 코인: 동전 두 겹 + 위로 꺾인 차트 줄
			draw_arc(c, r * 0.85, 0, TAU, 24, col, w, true)
			draw_arc(c, r * 0.55, 0, TAU, 20, col, w * 0.7, true)
			draw_polyline(PackedVector2Array([c + Vector2(-0.45, 0.25) * r, c + Vector2(-0.1, -0.05) * r, c + Vector2(0.1, 0.12) * r, c + Vector2(0.45, -0.35) * r]), col, w, true)
		"lock":
			draw_arc(c + Vector2(0, -0.2) * r, r * 0.4, PI, TAU, 12, col, w, true)
			draw_rect(Rect2(c + Vector2(-0.6, -0.2) * r, Vector2(1.2, 0.9) * r), col)
		_:
			# 상자 (시작)
			draw_rect(Rect2(c + Vector2(-0.75, -0.6) * r, Vector2(1.5, 1.3) * r), col)
			draw_rect(Rect2(c + Vector2(-0.12, -0.6) * r, Vector2(0.24, 1.3) * r), col.darkened(0.45))
