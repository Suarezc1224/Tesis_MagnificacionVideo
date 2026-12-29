function t=vmmDatosEncuesta(t)
% Metadatos propios de los ocho estímulos preparados de la encuesta.
    assert(height(t)==24 && isequal(unique(t.Escena),compose("O%02d",(1:8)')), ...
        'VMM:Encuesta','Se esperaban 24 registros de las ocho escenas.');
    base="Casos/"+t.Escena+"/"+t.Escena+"_"+t.Algoritmo;
    t.Video_guardado=base+".avi";
    t.Metadatos=base+".json";
    t.Excel_individual=base+".xlsx";
    t.Perfil_temporal=strings(height(t),1);
    t.Ejecucion_RGB=strings(height(t),1);
    for i=1:height(t)
        p=jsondecode(t.Parametros(i));
        assert(p.Fs_Hz==t.FPS_Entrada(i) && p.Alpha==t.Alfa(i) && ...
            p.f_low_Hz==t.Desde_Hz(i) && p.f_high_Hz==t.Hasta_Hz(i), ...
            'VMM:Parametros','Parámetros distintos de la ficha de encuesta.');
        t.Perfil_temporal(i)=string(p.PerfilTemporal);
        t.Ejecucion_RGB(i)=string(p.EjecucionRGB);
    end
    t.ROI_procesada=repmat("Cuadro completo",height(t),1);
    % El filtro se especificó en el reloj del MP4. No cambiar Fs_Hz ni Factor_R.
    t.Fs_fuente_Hz=t.FPS_Entrada;
    t.Paso_fuente=ones(height(t),1);
    t.Origen_captura=repmat("Muestreo nominal de la ficha de encuesta",height(t),1);
    t.Origen_captura(t.Tipo_Video=="Sintética")="Reloj de generación sintética";
    motor=t.Escena=="O04";
    assert(all(contains(t.Video(motor),"motor_Original.mp4") & ...
        t.FPS_Entrada(motor)==25 & t.Numero_Cuadros(motor)==250), ...
        'VMM:Motor','Revise la ficha del motor antes de inferir el tiempo de captura.');
    % Pregunta.txt de Vibracion/01_ACR_claridad, cuadros 51, 53, ..., 549.
    t.Fs_fuente_Hz(motor)=400;
    t.Paso_fuente(motor)=2;
    t.Origen_captura(motor)="Estimación condicional con 400 Hz publicados y paso 2 según la ficha";
    t.Fs_captura_efectiva_Hz=t.Fs_fuente_Hz./t.Paso_fuente;
    t.Duracion_captura_s=t.Cuadros_Entrada./t.Fs_captura_efectiva_Hz;
    t.Factor_R_captura=nan(height(t),1);
    t.Clasificacion_captura=strings(height(t),1);
    for i=1:height(t)
        [r,clase]=vmmBatchClass(t.Tiempo_Procesamiento_s(i),t.Duracion_captura_s(i), ...
            t.Cuadros_Entrada(i),t.Numero_Cuadros(i));
        t.Factor_R_captura(i)=r;
        t.Clasificacion_captura(i)=string(clase);
    end
end
