"""Proceso local de una sola ejecución. No instala servicios ni tareas de inicio."""
import os
from datetime import datetime
import ctypes
import tempfile
import subprocess
import sys
from avi import ROOT, OUT
from informe import informe


def lote():
    # Un único controlador por sesión de Windows. El sistema libera el mutex al salir.
    kernel=ctypes.WinDLL('kernel32',use_last_error=True)
    kernel.CreateMutexW.restype=ctypes.c_void_p
    lock=kernel.CreateMutexW(None,False,'Local\\TesisSinteticosFPS_20261229')
    if not lock or ctypes.get_last_error()==183:
        raise SystemExit('Ya hay un controlador de SinteticosFPS o no se pudo reservar.')
    print(datetime.now(), 'Controlador',os.getpid(),flush=True)
    with tempfile.TemporaryDirectory(prefix='SinteticosFPS_') as temp:
        env=dict(os.environ,SINT_PY=sys.executable,TEMP=temp,TMP=temp)
        comando=['matlab','-wait','-nosplash','-singleCompThread','-batch',
                 "addpath('Reportes/PruebasVM/SinteticosFPS'); loteFPS"]
        proc=subprocess.Popen(comando,env=env,cwd=ROOT)
        print(datetime.now(),'MATLAB',proc.pid,'TEMP',temp,flush=True)
        estado=proc.wait()
        print(datetime.now(), 'MATLAB terminó con', estado, 'temporales al cierre',
              len(list(os.scandir(temp))),flush=True)
    informe(False)
    if estado:
        sys.exit(estado)
    if not (OUT/'PAUSA').exists():
        informe(True)


if __name__=='__main__':
    lote()
