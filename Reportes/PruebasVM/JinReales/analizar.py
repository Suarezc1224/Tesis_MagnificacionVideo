"""Analiza los CSV pequeños del piloto. No lee ni regenera videos."""
from pathlib import Path
import csv
import json
import numpy as np

R = Path(__file__).resolve().parent / "registro"


def ajuste(t, x, f):
    a = 2*np.pi*f*t
    B = np.column_stack((np.ones_like(t), t-t.mean(), np.cos(a), np.sin(a)))
    b = np.linalg.lstsq(B, x, rcond=None)[0]
    amp = np.hypot(*b[2:])
    rms = np.mean((x-B@b)**2)**0.5
    return amp, np.degrees(np.arctan2(-b[3], b[2])), rms


def buscador(t, centro):
    # Retirar el intercepto y tendencia de los datos y de la base sinusoidal.
    f = centro + np.arange(-1400, 1401)/100
    B = np.column_stack((np.ones_like(t), t-t.mean()))
    q, _ = np.linalg.qr(B)
    a = 2*np.pi*t[:, None]*f
    c, s = np.cos(a), np.sin(a)
    c -= q@(q.T@c)
    s -= q@(q.T@s)
    cc, ss, cs = (c*c).sum(0), (s*s).sum(0), (c*s).sum(0)

    def pico(x, banda=None):
        u, v = x@c, x@s
        potencia = (ss*u*u - 2*cs*u*v + cc*v*v)/(cc*ss-cs*cs)
        if banda:
            potencia[(f<banda[0]) | (f>banda[1])] = -np.inf
        return f[potencia.argmax()]

    return pico


def medir(t, x, f0, pico):
    a, fase, residuo = ajuste(t, x, f0)
    k = len(t)//2
    return dict(amp_px=a, pico_Hz=pico(x), fase_deg=fase, residuo_px=residuo,
                ajuste_dB=20*np.log10(a/(np.sqrt(2)*residuo)),
                primera_px=ajuste(t[:k], x[:k], f0)[0],
                segunda_px=ajuste(t[k:], x[k:], f0)[0])


def comparar(escena, metodo, par, f0, banda, df):
    a, b = par
    def cambio(campo):
        return 100*(b[campo]/a[campo]-1)
    d = dict(escena=escena, metodo=metodo, f0_Hz=f0, resolucion_Hz=df,
             ruido_base=a["ruidoY"], ruido_jin=b["ruidoY"], ruido_pct=cambio("ruidoY"),
             amp_base=a["amp_px"], amp_jin=b["amp_px"], amp_pct=cambio("amp_px"),
             pico_base=a["pico_Hz"], pico_jin=b["pico_Hz"],
             delta_Hz=b["pico_Hz"]-a["pico_Hz"],
             fase_deg=(b["fase_deg"]-a["fase_deg"]+180)%360-180,
             residuo_pct=cambio("residuo_px"), primera_pct=cambio("primera_px"),
             segunda_pct=cambio("segunda_px"), relativa_pct=cambio("rel_amp_px"),
             rel_base=a["rel_amp_px"], rel_jin=b["rel_amp_px"])
    d["ruido_ok"] = d["ruido_pct"]<=-5
    d["amplitud_ok"] = abs(d["amp_pct"])<=5
    d["frecuencia_ok"] = abs(d["delta_Hz"])<=df/2 and all(
        banda[0]<=v["pico_Hz"]<=banda[1] and abs(v["pico_Hz"]-f0)<=df/2 for v in par)
    d["mitades_ok"] = max(abs(d["primera_pct"]),abs(d["segunda_pct"]))<=5
    return d


def procesar(escena, centro):
    meta = json.loads((R/(escena+".json")).read_text(encoding="utf-8-sig"))
    assert meta["fs"] == 1000 and meta["jin"]["method"] == "Jin2025-adapted"
    frames = np.arange(41, meta["n"]-19)
    t = (frames-1)/meta["fs"]
    df = meta["fs"]/len(t)
    pico = buscador(t, centro)
    mediciones, pares = [], []
    for metodo in ("Entrada", "EVM", "PVM", "Riesz"):
        for estado in ("base", "jin"):
            x = np.genfromtxt(R/f"{escena}_{metodo}_{estado}.csv", names=True, delimiter=",")
            assert np.array_equal(x["cuadro"], frames) and np.all(x["varY"]>=0)
            if metodo=="Entrada" and estado=="base":
                f0 = pico(x["obj_px"], meta["banda"])
                a0 = ajuste(t,x["obj_px"],f0)[0]
            fila = dict(escena=escena, metodo=metodo, estado=estado, n=len(t), f0_Hz=f0,
                        ruidoY=np.sqrt(x["varY"].mean()), brillo_ampY=ajuste(t,x["brilloY"],f0)[0],
                        brillo_pico_Hz=pico(x["brilloY"]), extremos_pct=100*x["fraccion_extremos"].mean(),
                        contraste=x["contraste"][0], contraste_control=x["contrasteControl"][0])
            for prefijo, serie in [("",x["obj_px"]), ("control_",x["control_px"]),
                                   ("rel_",x["obj_px"]-x["control_px"])]:
                fila.update({prefijo+k:v for k,v in medir(t,serie,f0,pico).items()})
            fila["ganancia"] = fila["amp_px"]/a0
            mediciones.append(fila)
        pares.append(comparar(escena,metodo,mediciones[-2:],f0,meta["banda"],df))
    return mediciones, pares


if __name__ == "__main__":
    registros, pares = [], []
    for nombre, nominal in [("C0036",50),("C0042",100)]:
        m, p = procesar(nombre,nominal)
        registros.extend(m)
        pares.extend(p)
    for nombre, filas in [("mediciones",registros),("pares",pares)]:
        with (R/(nombre+".csv")).open("x",encoding="utf-8",newline="") as f:
            w = csv.DictWriter(f,fieldnames=filas[0].keys())
            w.writeheader()
            w.writerows(filas)
