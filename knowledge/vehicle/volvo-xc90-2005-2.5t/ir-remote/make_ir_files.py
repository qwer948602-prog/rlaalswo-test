"""Volvo RTI 리모컨(30657371) IR 파일 생성기.
비트 패턴은 JM-Lemmi/Volvo-Remotes raw 로그(mode2)에서 디코딩: 10비트, 마크 ~290us,
0 = 스페이스 ~765us, 1 = 스페이스 ~1820us, 헤더 없음, 같은 프레임을 ~25.3ms 주기로 반복.
반송파 주파수는 수신기 로그로는 알 수 없어 38kHz를 기본으로 두고 36/40kHz 시험판을 따로 만든다.
실행: python3 make_ir_files.py  (이 폴더에 파일 생성)
"""
import os

BUTTONS = {  # 원본 로그 파일 이름 -> 비트
    "UP": "0011010100", "DOWN": "0010001100", "LEFT": "0010110100",
    "RIGHT": "0011110100", "ENTER": "0011100100", "BACK": "0010101100",
}
MARK, SP0, SP1, PERIOD, REPEATS = 290, 765, 1820, 25300, 3
HERE = os.path.dirname(os.path.abspath(__file__))


def frame(bits):
    d = []
    for b in bits:
        d += [MARK, SP1 if b == "1" else SP0]
    d.append(MARK)
    d.append(PERIOD - sum(d))  # 프레임 사이 쉼(주기 일정)
    return d


def pattern(bits):
    d = frame(bits) * REPEATS
    return d  # 마크로 시작, 마지막은 쉼


def flipper(entries):
    out = ["Filetype: IR signals file", "Version: 1"]
    for name, bits, hz in entries:
        out += ["#", f"name: {name}", "type: raw", f"frequency: {hz}",
                "duty_cycle: 0.330000", "data: " + " ".join(map(str, pattern(bits)))]
    return "\n".join(out) + "\n"


def pronto(bits, hz=38000):
    unit = 1e6 / hz
    words = [round(x / unit) for x in pattern(bits)]
    head = [0, round(1e6 / (hz * 0.241246)), 0, len(words) // 2]
    return " ".join(f"{w:04X}" for w in head + words)


def write(name, text):
    with open(os.path.join(HERE, name), "w", encoding="utf-8") as f:
        f.write(text)


write("volvo-rti.ir", flipper([(k, v, 38000) for k, v in BUTTONS.items()]))
write("volvo-rti-carrier-test.ir", flipper(
    [(f"{k}_{hz // 1000}k", BUTTONS[k], hz) for hz in (36000, 40000, 33000, 56000) for k in ("ENTER", "BACK")]))
write("volvo-rti-pronto.txt", "# Volvo RTI 리모컨 30657371, Pronto Hex, 38kHz, 3회 반복\n" +
      "".join(f"\n{k}\n{pronto(v)}\n" for k, v in BUTTONS.items()))
