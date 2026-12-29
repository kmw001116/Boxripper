## 테이프 자르기 (cardboard_box.gd 에서 발췌 · 단독 실행용이 아니에요)
## 테이프 한 줄을 26칸으로 나눠서, 마우스가 지나간 길이만큼 칸마다 "잘린 정도"를 쌓아요.
## 한 겹을 다 자르고 남은 힘은 아래 겹으로 넘어가서, 센 도구는 여러 겹을 한 번에 잘라요.

const BINS := 26

func apply_cut(x0: float, x1: float, power: float) -> Dictionary:
	var res := {"new_bins": 0, "layer_done": false, "all_done": false, "length": 0.0, "cut_length": 0.0}
	if opened or layers_left <= 0:
		return res
	var lo: float = min(x0, x1)
	var hi: float = max(x0, x1)
	var half := size.x * 0.5
	# 끝을 넘어간 부분도 마지막 칸으로 쳐줌
	lo = clamp(lo, -half - CUT_MARGIN, half + CUT_MARGIN)
	hi = clamp(hi, -half - CUT_MARGIN, half + CUT_MARGIN)
	if hi - lo <= 0.0:
		return res
	res["length"] = hi - lo
	lo = clamp(lo, -half, half)
	hi = clamp(hi, -half, half)
	var bl := size.x / BINS
	var extend_lo := lo <= -half + 0.0001 and minf(x0, x1) < -half
	var extend_hi := hi >= half - 0.0001 and maxf(x0, x1) > half
	var cut_len := 0.0
	for i in BINS:
		var b0 := -half + bl * i
		var b1 := b0 + bl
		var ov: float = max(0.0, min(hi, b1) - max(lo, b0))
		if i == 0 and extend_lo:
			ov = max(ov, bl * 0.5)
		if i == BINS - 1 and extend_hi:
			ov = max(ov, bl * 0.5)
		# 남은 겹을 다 자른 칸 위에서 움직이는 건 자르는 게 아님. 한 겹을 자르고 남은 힘은 아래 겹으로 쌓여요
		if ov <= 0.0 or bins[i] >= float(layers_left):
			continue
		var before := bins[i]
		bins[i] = min(bins[i] + ov / bl * power, float(layers_left) + 0.001)
		cut_len += ov
		if bins[i] >= 1.0 and before < 1.0:
			res["new_bins"] += 1
	res["cut_length"] = cut_len
	_refresh_slits()
	# 힘이 남으면 아래 겹까지 한 번에 잘림 (센 도구일수록 여러 겹을 한 번에)
	while layers_left > 0 and is_layer_cut():
		var carry := PackedFloat32Array()
		carry.resize(BINS)
		for i in BINS:
			carry[i] = max(0.0, bins[i] - 1.0)
		res["layer_done"] = true
		res["layers_peeled"] = int(res.get("layers_peeled", 0)) + 1
		peel_layer()
		if layers_left > 0:
			bins = carry
			_refresh_slits()
	res["all_done"] = layers_left <= 0
	return res


func _refresh_slits() -> void:
	for i in min(BINS, _slits.size()):
		var s: MeshInstance3D = _slits[i]
		if bins[i] <= 0.0:
			s.visible = false
		elif bins[i] >= 1.0:
			s.visible = true
			s.scale = Vector3.ONE
		else:
			s.visible = true
			s.scale = Vector3(1, 0.6, 0.15 + bins[i] * 0.55)


func is_layer_cut() -> bool:
	for b in bins:
		if b < 1.0:
			return false
	return true


func cut_ratio() -> float:
	var c := 0.0
	for b in bins:
		c += min(b, 1.0)
	return c / BINS


func peel_layer() -> void:
	if layers_left <= 0:
		return
	var layer: Node3D = _tape_layers[layers_left - 1]
	layers_left -= 1
	_slits.clear()
	# 테이프가 두 조각으로 찢어져 날아감
	var tw := create_tween().set_parallel(true)
	var dir := 1.0 if randf() < 0.5 else -1.0
	tw.tween_property(layer, "position", layer.position + Vector3(dir * 0.15, 0.55, 0.25), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(layer, "rotation_degrees", layer.rotation_degrees + Vector3(randf_range(-60, 60), randf_range(-90, 90), dir * 50), 0.45)
	tw.tween_property(layer, "scale", Vector3(0.6, 0.6, 0.6), 0.45)
	tw.chain().tween_callback(layer.queue_free)
	_reset_bins()
