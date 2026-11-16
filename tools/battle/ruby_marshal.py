"""Lector mínimo del formato Marshal 4.8 de Ruby (los .rxdata de RPG Maker XP / Essentials).

Devuelve tipos de Python: None, bool, int, float, str/bytes, list, dict y RObject (objetos con
clase e ivars), RUser (_dump: Table, Color, Tone...). No ejecuta nada.
"""
import struct


class RObject:
    def __init__(self, cls):
        self.cls = cls
        self.ivars = {}
        self.data = None   # contenido de una subclase de Array/Hash/String

    def get(self, name, default=None):
        return self.ivars.get("@" + name, default)

    def __repr__(self):
        return f"<{self.cls} {list(self.ivars)}>"


class RUser:
    def __init__(self, cls, raw):
        self.cls = cls
        self.raw = raw

    def __repr__(self):
        return f"<{self.cls} _dump {len(self.raw)}b>"


class Reader:
    def __init__(self, data):
        self.d = data
        self.p = 0
        self.symbols = []
        self.objects = []

    def byte(self):
        b = self.d[self.p]
        self.p += 1
        return b

    def long(self):
        c = struct.unpack("b", bytes([self.byte()]))[0]
        if c == 0:
            return 0
        if 5 <= c <= 127:
            return c - 5
        if -128 <= c <= -5:
            return c + 5
        if c > 0:
            n = 0
            for i in range(c):
                n |= self.byte() << (8 * i)
            return n
        c = -c
        n = -1
        for i in range(c):
            n &= ~(0xFF << (8 * i))
            n |= self.byte() << (8 * i)
        return n

    def raw(self):
        n = self.long()
        s = self.d[self.p:self.p + n]
        self.p += n
        return s

    def symbol(self):
        t = chr(self.byte())
        if t == ":":
            s = self.raw().decode("utf-8", "replace")
            self.symbols.append(s)
            return s
        if t == ";":
            return self.symbols[self.long()]
        raise ValueError("símbolo esperado, " + t)

    def load(self):
        major, minor = self.byte(), self.byte()
        assert (major, minor) == (4, 8), (major, minor)
        return self.value()

    def _reg(self, v):
        self.objects.append(v)
        return v

    def value(self):
        t = chr(self.byte())
        if t == "0":
            return None
        if t == "T":
            return True
        if t == "F":
            return False
        if t == "i":
            return self.long()
        if t == ":":
            self.p -= 1
            return self.symbol()
        if t == ";":
            self.p -= 1
            return self.symbol()
        if t == "@":
            return self.objects[self.long()]
        if t == "I":
            v = self.value()
            n = self.long()
            for _ in range(n):
                k = self.symbol()
                iv = self.value()
                if isinstance(v, RObject):
                    v.ivars[k] = iv
            return v
        if t == '"':
            s = self.raw()
            try:
                return self._reg(s.decode("utf-8"))
            except UnicodeDecodeError:
                return self._reg(s)
        if t == "f":
            s = self.raw().decode()
            return self._reg(float({"nan": "nan", "inf": "inf", "-inf": "-inf"}.get(s, s)))
        if t == "l":
            sign = chr(self.byte())
            n = self.long()
            b = self.d[self.p:self.p + n * 2]
            self.p += n * 2
            v = int.from_bytes(b, "little")
            return self._reg(-v if sign == "-" else v)
        if t == "[":
            arr = self._reg([])
            for _ in range(self.long()):
                arr.append(self.value())
            return arr
        if t in "{}":
            h = self._reg({})
            for _ in range(self.long()):
                k = self.value()
                h[k if not isinstance(k, list) else tuple(k)] = self.value()
            if t == "}":
                self.value()
            return h
        if t == "o":
            o = self._reg(RObject(self.symbol()))
            for _ in range(self.long()):
                k = self.symbol()
                o.ivars[k] = self.value()
            return o
        if t == "u":
            cls = self.symbol()
            return self._reg(RUser(cls, self.raw()))
        if t == "U":
            o = self._reg(RObject(self.symbol()))
            o.data = self.value()
            return o
        if t == "C":
            cls = self.symbol()
            o = RObject(cls)
            idx = len(self.objects)
            inner = self.value()
            o.data = inner
            # sustituye el registro del contenido por el objeto
            if idx < len(self.objects) and self.objects[idx] is inner:
                self.objects[idx] = o
            return o
        if t == "e":
            self.symbol()
            return self.value()
        if t in "c":
            return self._reg(self.raw().decode())
        if t == "m":
            return self._reg(self.raw().decode())
        if t == "/":
            s = self.raw()
            self.byte()
            return self._reg(s)
        if t == "S":
            o = self._reg(RObject(self.symbol()))
            for _ in range(self.long()):
                o.ivars[self.symbol()] = self.value()
            return o
        raise ValueError(f"tipo Marshal desconocido {t!r} en {self.p - 1}")


def load(path):
    with open(path, "rb") as f:
        return Reader(f.read()).load()


def color(u):
    """Color/Tone de RGSS (_dump: 4 doubles)."""
    if isinstance(u, RUser) and len(u.raw) >= 32:
        return list(struct.unpack("<4d", u.raw[:32]))
    return [255.0, 255.0, 255.0, 255.0]
