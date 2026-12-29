"""Espera a la sesión de Riesz indicada y continúa el mismo encargo una sola vez."""
from pathlib import Path
import csv
import ctypes
from ctypes import wintypes
from datetime import datetime
import os
import sys
import subprocess

ROOT=Path(__file__).resolve().parents[3]
D=ROOT/'Data/resultados/Camara1080'
PY=Path(sys.executable)
A=Path(__file__).resolve().parent


def esperar(pid):
    k=ctypes.WinDLL('kernel32',use_last_error=True)
    k.OpenProcess.argtypes=[wintypes.DWORD,wintypes.BOOL,wintypes.DWORD]
    k.OpenProcess.restype=wintypes.HANDLE
    k.WaitForSingleObject.argtypes=[wintypes.HANDLE,wintypes.DWORD]
    k.WaitForSingleObject.restype=wintypes.DWORD
    k.CloseHandle.argtypes=[wintypes.HANDLE]
    proc=k.OpenProcess(0x00100000,False,pid)
    if not proc:
        if ctypes.get_last_error()==87: return
        raise ctypes.WinError(ctypes.get_last_error())
    try:
        print(datetime.now(),'Esperando a Riesz',pid,flush=True)
        vistos=-1
        while True:
            cerrados=len(list(D.glob('*/Riesz.json')))
            if vistos!=cerrados:
                print(datetime.now(),cerrados,'cierres de Riesz',flush=True)
                subprocess.run([str(PY),'-B',str(A/'evaluar1080.py')],cwd=ROOT,check=True)
                vistos=cerrados
            v=k.WaitForSingleObject(proc,60000)
            if v==0: return
            if v!=258: raise ctypes.WinError(ctypes.get_last_error())
    finally:
        k.CloseHandle(proc)


if __name__=='__main__':
    os.environ['OPENBLAS_NUM_THREADS']='1'
    if len(sys.argv)>1: esperar(int(sys.argv[1]))
    print(datetime.now(),'Continuacion de la corrida',flush=True)
    orden="addpath('Reportes/PruebasVM/Camara1080'); continuar1080('"+PY.as_posix().replace("'","''")+"')"
    resultado=subprocess.run(['matlab','-wait','-nosplash','-batch',orden],cwd=ROOT)
    print(datetime.now(),'MATLAB final',resultado.returncode,flush=True)
    if resultado.returncode: sys.exit(resultado.returncode)
    subprocess.run([str(PY),'-B',str(A/'evaluar1080.py'),'--final'],cwd=ROOT,check=True)
    print(datetime.now(),'Fin de la evaluacion a 1080p',flush=True)
