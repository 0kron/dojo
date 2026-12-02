
import numpy as np
from dataclasses import dataclass

# ============================================================
# ----------------------- Carr-Madan -------------------------
# ============================================================

@dataclass
class HestonParams:
    kappa: float
    theta: float
    sigma: float
    rho: float
    v0: float


def heston_cf(u, T, S0, r, q, p: HestonParams):
    """Función característica φ(u) = E[exp(i u ln S_T)] bajo Q
    (parametrización Little Heston Trap)."""
    i = 1j
    x0 = np.log(S0)
    a = p.kappa * p.theta
    b = p.kappa - p.rho * p.sigma * i * u
    d = np.sqrt(b * b + (p.sigma**2) * (i * u + u * u))
    g = (b - d) / (b + d)

    eDT = np.exp(-d * T)
    one_minus_g_eDT = 1 - g * eDT
    one_minus_g     = 1 - g
    one_minus_g_eDT = np.where(np.abs(one_minus_g_eDT) < 1e-15, 1e-15, one_minus_g_eDT)
    one_minus_g     = np.where(np.abs(one_minus_g)     < 1e-15, 1e-15, one_minus_g)

    C = i * u * (r - q) * T + (a / p.sigma**2) * ((b - d) * T - 2.0 * np.log(one_minus_g_eDT / one_minus_g))
    D = ((b - d) / p.sigma**2) * ((1 - eDT) / one_minus_g_eDT)
    return np.exp(C + D * p.v0 + i * u * x0)


def _simpson_weights(N):
    if N % 2 != 0:
        raise ValueError("N must be even for Simpson weights.")
    w = np.ones(N)
    w[1:N-1:2] = 4
    w[2:N-2:2] = 2
    return w


def heston_fft_calls(S0, T, r, q, p, N=4096, eta=0.25, alpha=1.5):
    """Carr–Madan + FFT: precio de call en toda la grilla de strikes."""
    n = np.arange(N)
    v = eta * n
    i = 1j

    phi_shift = heston_cf(v - (alpha + 1) * i, T, S0, r, q, p)
    denom = alpha**2 + alpha - v**2 + i * (2 * alpha + 1) * v
    psi = np.exp(-r * T) * phi_shift / denom

    w = _simpson_weights(N) * (eta / 3.0)
    lam = 2.0 * np.pi / (N * eta)
    b = 0.5 * N * lam
    x = psi * np.exp(1j * b * v) * w

    F = np.real(fft(x))

    j = np.arange(N)
    k = -b + j * lam
    K = np.exp(k)
    calls = np.exp(-alpha * k) / np.pi * F
    order = np.argsort(K)
    return K[order], np.maximum(calls[order], 0.0)


# ============================================================
# --------------- Simulación Monte Carlo ---------------------
# ============================================================

def heston(S0, v0, mu, kappa, theta, sigma, rho, T, n, semilla=None):
    """Una trayectoria de Heston con Euler–Maruyama."""
    rng = np.random.default_rng(semilla)
    dt = T / n
    sqrt_dt = np.sqrt(dt)

    tiempos = np.linspace(0, T, n + 1)
    S = np.empty(n + 1, dtype=np.float64)
    v = np.empty(n + 1, dtype=np.float64)
    S[0] = S0
    v[0] = v0

    eps_S   = rng.normal(size=n)
    eps_add = rng.normal(size=n)
    eps_v   = rho * eps_S + np.sqrt(1.0 - rho**2) * eps_add

    for k in range(1, n + 1):
        v_prev = max(v[k - 1], 0.0)
        sqrt_v = np.sqrt(v_prev)
        S[k] = S[k - 1] * (1.0 + mu * dt + sqrt_v * sqrt_dt * eps_S[k - 1])
        v_inc = kappa * (theta - v_prev) * dt + sigma * sqrt_v * sqrt_dt * eps_v[k - 1]
        v[k] = max(v_prev + v_inc, 0.0)

    return tiempos, S, v


def heston_mc_terminal(S0, v0, mu, kappa, theta, sigma, rho, T, n, n_paths, semilla=0):
    """Vector S_T de n_paths trayectorias (vectorizado, sin guardar la trayectoria)."""
    rng = np.random.default_rng(semilla)
    dt = T / n
    sqrt_dt = np.sqrt(dt)

    S = np.full(n_paths, S0, dtype=float)
    v = np.full(n_paths, v0, dtype=float)

    for _ in range(n):
        v = np.maximum(v, 0.0)
        eps_S   = rng.normal(size=n_paths)
        eps_add = rng.normal(size=n_paths)
        eps_v   = rho * eps_S + np.sqrt(1.0 - rho**2) * eps_add
        S = S * (1.0 + mu * dt + np.sqrt(v) * sqrt_dt * eps_S)
        v = np.maximum(v + kappa * (theta - v) * dt + sigma * np.sqrt(v) * sqrt_dt * eps_v, 0.0)

    return S

