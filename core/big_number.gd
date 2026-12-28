class_name BigNumber
extends RefCounted
## Zahl als Mantisse (1 <= |m| < 10) mal 10^e. Rechnet nie mit INF/NAN weiter.

const MAX_E := 1_000_000_000_000_000

var m := 0.0
var e := 0


static func of(v: float) -> BigNumber:
	var b := BigNumber.new()
	b.m = v
	b._norm()
	return b


static func parts(mantissa: float, exponent: int) -> BigNumber:
	var b := BigNumber.new()
	b.m = mantissa
	b.e = exponent
	b._norm()
	return b


## 10^x für beliebig große x (Endlosmodus-Ziele).
static func pow10(x: float) -> BigNumber:
	var f := floorf(x)
	return parts(pow(10.0, x - f), int(f))


static func from_array(a) -> BigNumber:
	if a is Array and a.size() == 2 and (a[0] is float or a[0] is int) and (a[1] is int or a[1] is float):
		return parts(float(a[0]), int(a[1]))
	return BigNumber.new()


func to_array() -> Array:
	return [m, e]


func copy() -> BigNumber:
	var b := BigNumber.new()
	b.m = m
	b.e = e
	return b


func _norm() -> void:
	if is_nan(m) or m == 0.0:
		m = 0.0
		e = 0
		return
	if is_inf(m):
		m = 9.99 if m > 0.0 else -9.99
		e = MAX_E
		return
	var a := absf(m)
	if a < 1.0 or a >= 10.0:
		var l := int(floorf(log(a) / log(10.0)))
		m = m / pow(10.0, l) if l > -300 else 0.0
		e += l
		a = absf(m)
		if a >= 10.0:
			m /= 10.0
			e += 1
		elif a < 1.0 and a > 0.0:
			m *= 10.0
			e -= 1
	if e > MAX_E:
		m = 9.99 if m > 0.0 else -9.99
		e = MAX_E
	elif e < -300:
		m = 0.0
		e = 0


func add(o: BigNumber) -> BigNumber:
	if o.m == 0.0:
		return self
	if m == 0.0:
		m = o.m
		e = o.e
		return self
	var d := e - o.e
	if d > 18:
		return self
	if d < -18:
		m = o.m
		e = o.e
		return self
	if d >= 0:
		m += o.m / pow(10.0, d)
	else:
		m = m / pow(10.0, -d) + o.m
		e = o.e
	_norm()
	return self


func addf(v: float) -> BigNumber:
	return add(BigNumber.of(v))


func mul(o: BigNumber) -> BigNumber:
	m *= o.m
	e += o.e
	_norm()
	return self


func mulf(v: float) -> BigNumber:
	return mul(BigNumber.of(v))


func cmp(o: BigNumber) -> int:
	if m == 0.0 or o.m == 0.0 or (m > 0.0) != (o.m > 0.0):
		return 0 if m == o.m else (1 if m > o.m else -1)
	var s := 1 if m > 0.0 else -1
	if e != o.e:
		return s if e > o.e else -s
	if absf(m - o.m) < 1e-12:
		return 0
	return 1 if m > o.m else -1


func gte(o: BigNumber) -> bool:
	return cmp(o) >= 0


## Abrunden auf ganze Zahl, solange die Mantisse das genau darstellen kann.
func floored() -> BigNumber:
	if e < 0:
		return BigNumber.new()
	if e >= 15:
		return copy()
	return BigNumber.of(floorf(m * pow(10.0, e) + 1e-6))


func to_float() -> float:
	if e > 300:
		return 1e300 if m > 0.0 else -1e300
	return m * pow(10.0, e)


func log10v() -> float:
	return -1.0 if m <= 0.0 else log(m) / log(10.0) + e


## Dezimalzahl ohne überflüssige Nullen am Ende.
static func num_text(v: float, decimals: int) -> String:
	var s := String.num(v, decimals)
	return s.rstrip("0").rstrip(".") if s.contains(".") else s


## decimals: Nachkommastellen bei kleinen Werten. mode: 0 kompakt, 1 wissenschaftlich.
func fmt(decimals := 0, mode := 0, comma := true) -> String:
	var out := ""
	if m == 0.0:
		return "0"
	if e < 6 or (mode == 0 and e < 9 and decimals == 0):
		var v := m * pow(10.0, e)
		if decimals > 0 and absf(v - roundf(v)) > 0.001 and e < 5:
			out = num_text(v, decimals)
		else:
			var i := int(floorf(absf(v) + 1e-6))
			var t := str(i)
			var g := ""
			while t.length() > 3:
				g = "." + t.right(3) + g
				t = t.left(t.length() - 3)
			out = ("-" if v < 0.0 else "") + t + g
			return out if comma else out.replace(".", ",")
	elif mode == 0 and e < 15:
		var units := {9: "Mrd", 12: "Bio"} if comma else {9: "B", 12: "T"}
		var k := (e / 3) * 3
		out = num_text(m * pow(10.0, e - k), 2) + " " + String(units.get(k, ""))
		if k == 6:
			out = num_text(m * pow(10.0, e - k), 2) + (" Mio" if comma else " M")
	else:
		var mm := floorf(m * 1000.0 + 1e-6) / 1000.0
		out = num_text(mm, 3) + "e" + str(e)
	return out.replace(".", ",") if comma else out
