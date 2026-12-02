
import numpy as np

def fft(f):
    f = np.asarray(f, dtype=complex)
    n = len(f)
    if n == 1:
        return f

    omega = np.exp(-2j * np.pi / n)
    y_p, y_i = fft(f[0::2]), fft(f[1::2])
    y = np.zeros(n, dtype=complex)

    for j in range(n // 2):
        w = omega ** j
        y[j]            = y_p[j] + w * y_i[j]
        y[j + n // 2]   = y_p[j] - w * y_i[j]

    return y


def _ifft(f):
    f = np.asarray(f, dtype=complex)
    n = len(f)
    if n == 1:
        return f

    omega = np.exp(2j * np.pi / n)
    y_p, y_i = _ifft(f[0::2]), _ifft(f[1::2])
    y = np.zeros(n, dtype=complex)

    for j in range(n // 2):
        w = omega ** j
        y[j]            = y_p[j] + w * y_i[j]
        y[j + n // 2]   = y_p[j] - w * y_i[j]

    return y


def ifft(f):
    f = np.asarray(f, dtype=complex)
    return _ifft(f) / len(f)

