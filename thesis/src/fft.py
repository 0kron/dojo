
import numpy as np

def fft(f): 
    f = np.asarray(f, dtype=complex)
    n = len(f) # Está garantizado que n = 2^k 
    if n == 1: 
        return f

    omega = np.exp(2j * np.pi / n)
    y_p, y_i = fft(f[0::2]), fft(f[1::2])
    y = np.zeros(n)

    for j in range(n//2):
        y[j] = y_p[j] + pow(omega, j) * y_i[j]
        y[j + n//2] = y_p[j] - pow(omega, j) * y_i[j]

    return y

def _ifft(f): 
    n = len(f)
    if n == 1: 
        return f

    omega = np.exp(-2j * np.pi / n)
    y_p, y_i = _ifft(f[0::2]), _ifft(f[1::2])
    y = np.zeros(n)

    for j in range(n//2):
        y[j] = y_p[j] + pow(omega, j) * y_i[j]
        y[j + n//2] = y_p[j] - pow(omega, j) * y_i[j]

    return y

def ifft(f): 
    return _ifft(np.asarray(f, dtype=complex)) / len(f)   # normalización 1/n

