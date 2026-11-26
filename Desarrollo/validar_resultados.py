"""Verifica integridad y coherencia de los entregables de esta comparación."""
from pathlib import Path
import csv
import hashlib
import json
import math
import sys

sys.stdout.reconfigure(encoding="utf-8")

BASE = Path(__file__).resolve().parent
ROOT = BASE.parent
SOURCES = ("video_barra_horizontal", "video_rectangulo_vertical", "video_circulo_brillo")
METHODS = ("EVM_Ideal", "EVM_Butterworth", "EVM_IIR", "PVM_FIRWindowBP",
           "PVM_differenceOfButterworths", "PVM_differenceOfIIR", "Riesz_Butterworth",
           "EVM_control0", "PVM_control0", "Riesz_control0")


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest().upper()


def main():
    checked_sources = 0
    with (BASE / "datos/huellas_fuentes_entradas.csv").open(encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            path = ROOT / row["archivo"]
            assert path.stat().st_size == int(row["bytes"]), path
            assert sha256(path) == row["sha256"], f"Fuente o entrada modificada: {path}"
            checked_sources += 1
    for video in SOURCES:
        for method in METHODS:
            folder = BASE / "videos" / video
            assert (folder / (method + ".avi")).stat().st_size > 10000
            assert (folder / (method + ".completo.mat")).is_file()
    with (BASE / "datos/metricas.csv").open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
    assert len(rows) == 33, f"Se esperaban 33 mediciones, hay {len(rows)}"
    for video in SOURCES:
        selection = [row for row in rows if row["video"] == video]
        assert {row["metodo"] for row in selection} == {"Entrada", *METHODS}
        input_amplitude = float(next(row["amplitud_2Hz"] for row in selection if row["metodo"] == "Entrada"))
        for row in selection:
            for key in ("amplitud_2Hz", "ganancia_entrada", "frecuencia_Hz", "fase_2Hz_grados", "rmse_perfil_media"):
                assert math.isfinite(float(row[key])), (video, row["metodo"], key)
            expected_frames = 300
            if row["metodo"] == "EVM_Ideal":
                expected_frames = 289
            elif row["metodo"].startswith("EVM_"):
                expected_frames = 290
            assert int(row["cuadros"]) == expected_frames
            assert float(row["fps"]) == 30
            assert abs(float(row["ganancia_entrada"]) - float(row["amplitud_2Hz"]) / input_amplitude) < 1e-8
    for short in ("barra", "rectangulo", "brillo"):
        assert (BASE / "videos" / f"comparacion_{short}.mp4").stat().st_size > 10000
    figure_names = ["respuesta_temporal", "etapas_senal"]
    for n in range(1, 4):
        figure_names += [f"comparacion_video{n}", f"panel_video{n}",
                         f"etapas_pvm_video{n}", f"series_etapas_pvm_video{n}"]
    for name in figure_names:
        for suffix in ("png", "pdf"):
            assert (BASE / "figuras" / f"{name}.{suffix}").stat().st_size > 1000
    from pypdf import PdfReader
    pdf = BASE / "desarrollo_comparacion.pdf"
    reader = PdfReader(pdf)
    assert len(reader.pages) >= 20
    text = "\n".join(page.extract_text() or "" for page in reader.pages)
    assert "Las mediciones se incorporan al terminar" not in text
    summary = {"videos_procesados_alpha15": 21, "controles_alpha0": 9, "paneles_sincronizados": 3,
               "avi_medidos_incluyendo_entradas": len(rows), "figuras": len(figure_names),
               "paginas_pdf": len(reader.pages), "fuentes_y_entradas_sin_cambios": checked_sources,
               "sha256_pdf": sha256(pdf), "verificacion_numerica": "correcta",
               "nota": "La revisión visual de las páginas PNG se realiza por separado."}
    (BASE / "datos/validacion_final.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
