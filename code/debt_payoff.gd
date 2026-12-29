## Debt interest and payoff guide (excerpt from main.gd, not runnable on its own)
## 빚 이자와 완납 안내 (main.gd 에서 발췌 · 단독 실행용이 아니에요)
## - 정해진 라운드부터 매일 밤 "남은 빚"에만 이자가 붙어서, 미리 갚을수록 덜 내요.
## - 화면에 보여주는 금액은 실제 정산과 똑같이 계산해서, 안내대로 모으면 파산하지 않아요.

func interest_on() -> bool:
	return Settings.bills and debt > 0 and round_idx + 1 >= Data.INTEREST_FROM


func interest_preview() -> int:
	return int(ceil(float(debt) * Data.DEBT_INTEREST))


func debt_after(days: int) -> int:
	# 밤마다 실제 정산과 똑같이 올림해서 계산 (며칠 뒤 진짜 빠져나갈 돈)
	var d := debt
	for k in days:
		d += int(ceil(float(d) * Data.DEBT_INTEREST))
	return d


func due_shown() -> int:
	if interest_on() and round_idx == Data.ROUNDS.size() - 1:
		return debt_after(maxi(0, round_days_left))
	return round_due


func payoff_info() -> Dictionary:
	if not Settings.bills or debt <= 0 or round_idx + 1 < Data.PAYOFF_INFO_FROM:
		return {}
	var days := maxi(1, round_days_left)
	for i in range(round_idx + 1, Data.ROUNDS.size()):
		days += int(Data.ROUNDS_DAYS_LOOP2[i]) if loop_n >= 2 else int(Data.ROUNDS[i][0])
	var grow := pow(1.0 + Data.DEBT_INTEREST, days)      # 마지막 날까지 안 갚으면 불어나는 배수
	var need := int(ceil(float(maxi(0, debt_after(days) - money)) / float(days)))
	var last: Array = income_hist.slice(maxi(0, income_hist.size() - 3))
	var avg := 0.0
	for v in last:
		avg += float(v)
	avg /= float(maxi(1, last.size()))
	var half := mini(int(money / 2.0), debt)
	return {"days": days, "need": need, "avg": int(avg), "can_clear": money >= debt, "short": not last.is_empty() and avg < float(need),
		"half": half, "save": int(float(half) * (grow - 1.0))}


func payoff_text(short_form: bool = false) -> String:
	var p := payoff_info()
	if p.is_empty():
		return ""
	if p["can_clear"]:
		return L.t("지금 '전부 갚기'를 누르면 빚이 끝나요!")
	if short_form:
		return L.t("완납까지 %d일") % p["days"] + " · " + L.t("하루에 약 %s원 필요 · 최근 3일 평균 %s원") % [GameUI.fmt(p["need"]), GameUI.fmt(p["avg"])]
	var t := L.t("완납까지 %d일 · 남은 빚 %s원 · 내일 이자 %s원") % [p["days"], GameUI.fmt(debt), GameUI.fmt(interest_preview())]
	t += "\n" + L.t("하루에 약 %s원 필요 · 최근 3일 평균 %s원") % [GameUI.fmt(p["need"]), GameUI.fmt(p["avg"])]
	if p["short"] and int(p["save"]) > 0:
		t += "\n" + L.t("이대로면 모자라요! 지금 %s원 갚으면 이자가 약 %s원 줄어요") % [GameUI.fmt(p["half"]), GameUI.fmt(p["save"])]
	return t
