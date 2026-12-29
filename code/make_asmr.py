"""ASMR 느낌 테이프 소리 합성
- tape_drag.wav : 테이프가 상자에서 '츠즈즈즈직' 떨어지는 연속음 (루프, 모든 도구 공통 바탕 소리)
- tear.wav      : 테이프 한 줄이 끝까지 '쯔으으윽-탁' 뜯기는 마무리 소리
- flap.wav      : 상자 뚜껑이 '바스락-툭' 열리는 골판지 소리
원리: 끈적이가 붙었다 떨어졌다 하는 순간(스틱-슬립)마다 아주 짧은 '틱'이 생기고,
그 틱이 골판지 상자 몸통을 울려서 따뜻한 '츠츠츠' 소리가 돼요.
"""
import sys
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else './'   # 저장할 폴더
rng = np.random.default_rng(7)


def events(rate_fn, n, shape=5.0):
    """시간에 따라 빠르기가 바뀌는 '틱' 위치들 (감마 간격 = 약간 규칙적인 떨림)"""
    t = 0.0
    out = []
    dur = n / SR
    while t < dur:
        r = max(rate_fn(t), 1.0)
        t += rng.gamma(shape, 1.0 / (r * shape))
        if t < dur:
            out.append(t)
    return np.array(out)


def resonate(x, modes):
    """골판지 몸통 울림: 여러 개의 짧게 울리는 공명 (주파수, 감쇠 시간, 세기)"""
    y = np.zeros_like(x)
    for f, tau, g in modes:
        r = np.exp(-1.0 / (tau * SR))
        w = 2 * np.pi * f / SR
        b = [1 - r]
        a = [1, -2 * r * np.cos(w), r * r]
        y += signal.lfilter(b, a, x) * g
    return y


BODY = [(170, 0.020, 1.0), (310, 0.016, 0.9), (560, 0.012, 0.8), (980, 0.009, 0.7),
        (1650, 0.006, 0.6), (2700, 0.004, 0.5)]


def varied_body(x, seg=0.06):
    """몸통 울림 높이를 조금씩 바꿔서 '웅-' 하는 일정한 울림(기계음 느낌)을 없앰"""
    L = int(seg * SR)
    hop = L // 2
    win = np.hanning(L)
    y = np.zeros(len(x) + L)
    for s0 in range(0, len(x), hop):
        k = rng.uniform(0.8, 1.25)
        modes = [(f * k * rng.uniform(0.93, 1.07), tau * 0.6, g) for f, tau, g in BODY]
        chunk = np.zeros(L)
        part = x[s0:s0 + L]
        chunk[:len(part)] = part
        y[s0:s0 + L] += resonate(chunk, modes) * win
    return y[:len(x)]


def bp(x, lo, hi, order=2):
    b, a = signal.butter(order, [lo / (SR / 2), hi / (SR / 2)], 'band')
    return signal.lfilter(b, a, x)


def peel(n, rate_fn, amp_fn, pop_rate=8.0, sizzle=0.25):
    x = np.zeros(n)
    ev = events(rate_fn, n)
    for t in ev:
        i = int(t * SR)
        x[i] += rng.lognormal(0, 0.45) * amp_fn(t)
    # 가끔 '톡' 하고 큰 섬유 뜯김
    t = 0.0
    while True:
        t += rng.exponential(1.0 / pop_rate)
        if t >= n / SR:
            break
        i = int(t * SR)
        x[i] += rng.uniform(2.0, 4.0) * amp_fn(t)
    body = varied_body(x)
    crisp = bp(x, 2200, 9000) * 0.9          # 가까이서 듣는 바삭함
    # 끈적이 '지글지글' (틱이 많을수록 커짐)
    dens = np.convolve(np.abs(x), np.ones(int(0.01 * SR)) / (0.01 * SR), 'same')
    siz = bp(rng.normal(0, 1, n), 3500, 10000) * dens
    y = body / (np.std(body) + 1e-9) + crisp / (np.std(crisp) + 1e-9) * 0.55 \
        + siz / (np.std(siz) + 1e-9) * sizzle
    # 부드럽게 (귀 안 아프게): 아주 높은 소리 살짝 깎기
    b, a = signal.butter(2, 11000 / (SR / 2), 'low')
    return signal.lfilter(b, a, y)


def norm(y, peak=0.85):
    y = np.tanh(y / (np.max(np.abs(y)) + 1e-9) * 1.6)
    return y / np.max(np.abs(y)) * peak


def save(name, y):
    wavfile.write(OUT + name, SR, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    print(name, round(len(y) / SR, 2), 's')


# ---- 1) 연속 뜯는 소리 (루프) ----
D = 3.0
N = int(SR * D)
ph = rng.uniform(0, 6, 3)


def rate(t):  # 초당 400~1300번 붙었다 떨어짐, 천천히 출렁
    return 800 + 300 * np.sin(2 * np.pi * 0.9 * t + ph[0]) + 200 * np.sin(2 * np.pi * 2.3 * t + ph[1])


def amp(t):
    return 0.75 + 0.25 * np.sin(2 * np.pi * 1.7 * t + ph[2])


loop = peel(N + int(0.12 * SR), rate, amp, pop_rate=9.0)
xf = int(0.12 * SR)
loop[:xf] = loop[:xf] * np.linspace(0, 1, xf) + loop[-xf:] * np.linspace(1, 0, xf)
loop = loop[:-xf]
save('tape_drag.wav', norm(loop, 0.8))

# ---- 2) 마무리 '쯔으으윽-탁' ----
D = 0.75
N = int(SR * D)
tear = peel(N, lambda t: 350 + 2600 * (t / D) ** 1.6, lambda t: min(1.0, t / 0.08) * (0.6 + 0.6 * t / D),
            pop_rate=18.0, sizzle=0.35)
env = np.ones(N)
end = int(0.66 * SR)
env[end:] = np.linspace(1, 0, N - end) ** 2
tear *= env
# 끝에 테이프가 '탁' 떨어지는 소리
snap = np.zeros(N)
snap[end] = 6.0
snap = resonate(snap, [(240, 0.03, 1.0), (520, 0.02, 0.7), (1300, 0.01, 0.5)]) + bp(snap, 2000, 8000) * 0.6
tear = tear / np.max(np.abs(tear)) + snap / np.max(np.abs(snap)) * 0.8
save('tear.wav', norm(tear, 0.9))

# ---- 3) 골판지 뚜껑 열림 '바스락-툭' ----
D = 0.6
N = int(SR * D)
x = np.zeros(N)
for t in events(lambda t: 260 * np.exp(-t * 5), N, 2.0):
    x[int(t * SR)] += rng.lognormal(0, 0.7)
crinkle = resonate(x, [(420, 0.008, 1.0), (900, 0.006, 0.8), (2100, 0.004, 0.6)]) + bp(x, 2500, 8000) * 0.7
air = bp(rng.normal(0, 1, N), 150, 900) * np.exp(-np.arange(N) / SR * 6) * np.sin(np.pi * np.minimum(np.arange(N) / (0.25 * SR), 1))
thud = np.zeros(N)
thud[int(0.03 * SR)] = 1.0
thud = resonate(thud, [(95, 0.06, 1.0), (190, 0.04, 0.6)])
flap = crinkle / np.max(np.abs(crinkle)) * 0.8 + air / np.max(np.abs(air)) * 0.35 + thud / np.max(np.abs(thud)) * 0.7
save('flap.wav', norm(flap, 0.85))
