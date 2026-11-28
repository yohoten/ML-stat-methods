import sympy as sp
import numpy as np
import matplotlib.pyplot as plt

# 符号与方程
x, y, t = sp.symbols('x y t', real=True)
eq = x**2 + y**2 - 1

# 各阶隐函数导数
y1, y2, y3 = (sp.idiff(eq, y, x, n) for n in (1, 2, 3))
print("y'  =", sp.simplify(y1))
print("y'' =", sp.simplify(y2))
print("y'''=", sp.simplify(y3))

# 利用 x^2+y^2=1 化简
sub_circle = lambda e: sp.simplify(e.subs(x**2, 1 - y**2))
print("y'' 化到圆上:", sub_circle(y2))       # -1/y**3
print("y'''化到圆上:", sub_circle(y3))

# 参数化验证 x=cos t, y=sin t
dx, dy = -sp.sin(t), sp.cos(t)
y1p = dy / dx
y2p = sp.diff(y1p, t) / dx
print("参数化 y'' 与隐函数一致:",
      sp.simplify(y2p - y2.subs({x: sp.cos(t), y: sp.sin(t)})) == 0)

# 数值验证（中心差分）
f = lambda v: np.sqrt(1 - v**2)
d2 = lambda v, h=1e-5: (f(v+h) - 2*f(v) + f(v-h)) / h**2
for xv in (-0.6, 0.0, 0.5):
    yv = f(xv)
    print(f"x={xv:+.2f} 解析={-1/yv**3:+.6f} 差分={d2(xv):+.6f}")

# 曲率 κ = |y''| / (1+y'^2)^{3/2}，圆上恒为 1
kappa = sp.Abs(y2) / (1 + y1**2)**sp.Rational(3, 2)
print("圆上曲率 κ =", sp.simplify(kappa.subs({x: sp.cos(t), y: sp.sin(t)})))

# 绘图：圆 + 切线(红虚) + 法线(绿点)
th = np.linspace(0, 2*np.pi, 400)
fig, ax = plt.subplots(figsize=(5, 5))
ax.plot(np.cos(th), np.sin(th), 'b-', lw=2)
for a in np.deg2rad([30, 120, 210, 300]):
    px, py = np.cos(a), np.sin(a)
    s = np.linspace(-1.2, 1.2, 2)
    ax.plot(px - s*py, py + s*px, 'r--', lw=1)   # 切线
    ax.plot(px + s*px, py + s*py, 'g:',  lw=1)   # 法线
    ax.plot(px, py, 'ko', ms=4)
ax.set_aspect('equal'); ax.grid(alpha=.3)
ax.set_title("tangent (red) / normal (green)")
plt.tight_layout(); plt.savefig("circle_tangent_normal.png", dpi=120)
print("已保存 circle_tangent_normal.png")
