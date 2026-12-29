function [etapa,finalizar,muestrear,token] = vmmCronometro(token)
% Con tic externo se conserva el reloj simple. Sin argumentos se miden
% tiempo, CPU y memoria residente del mismo proceso en cada transición.
    nombres = vmmNombresEtapas();
    indice = cell2struct(num2cell(1:numel(nombres)),nombres,2);
    actual = indice.Otros;
    previo = 0;
    tiempos = zeros(size(nombres));
    etapa = @cambiar;
    finalizar = @cerrar;
    muestrear = @progreso;
    medir = nargin==0;
    if ~medir, return; end

    visitas = tiempos;
    muestras = tiempos;
    cpu = tiempos;
    pico = NaN(size(nombres));
    primera = pico;
    aumento = pico;
    ultima = 0;
    coste = 0;
    cpuInicial = NaN;
    ramInicial = NaN;
    procesadores = NaN;
    try
        sistema = java.lang.management.ManagementFactory.getOperatingSystemMXBean();
        procesadores = double(sistema.getAvailableProcessors());
        cpuInicial = double(sistema.getProcessCpuTime())/1e9;
    catch
        cpuInicial = NaN;
    end
    try
        ramInicial = double(System.Environment.WorkingSet)/2^20;
    catch
        % Sin .NET no se sustituye memoria residente por memoria virtual.
    end
    conCPU = isfinite(cpuInicial) && cpuInicial>=0 && procesadores>0;
    conRAM = isfinite(ramInicial) && ramInicial>0;
    if ~conCPU, cpu(:)=NaN; end
    cpuAnterior = leerCPU();
    cpuInicial = cpuAnterior;
    entrada = ramInicial;
    entrar(ramInicial);
    token = tic;

    function segundos = leerCPU()
        segundos = NaN;
        if conCPU
            segundos = double(sistema.getProcessCpuTime())/1e9;
        end
    end

    function entrar(ram)
        visitas(actual) = visitas(actual)+1;
        entrada = ram;
        if visitas(actual)==1, primera(actual)=ram; end
        registrar(ram);
    end

    function registrar(ram)
        if ~conRAM, return; end
        pico(actual) = max(pico(actual),ram);
        aumento(actual) = max(aumento(actual),ram-entrada);
        muestras(actual) = muestras(actual)+1;
    end

    function ram = leerRAM()
        ram = NaN;
        if conRAM, ram=double(System.Environment.WorkingSet)/2^20; end
    end

    function progreso(~,~)
        instante = toc(token);
        if ~conRAM || instante-ultima<.25, return; end
        registrar(leerRAM());
        ultima = instante;
        coste = coste + toc(token)-instante;
    end

    function ram = terminarVisita()
        ahora = leerCPU();
        assert(~conCPU || ahora>=cpuAnterior,'VMM:CPU','Contador de CPU no monótono.');
        cpu(actual) = cpu(actual) + (ahora-cpuAnterior);
        cpuAnterior = ahora;
        ram = leerRAM();
        registrar(ram);
    end

    function cambiar(siguiente)
        nuevo = indice.(siguiente);
        if nuevo==actual, return; end
        instante = toc(token);
        if medir, ram=terminarVisita(); end
        tiempos(actual) = tiempos(actual) + (instante-previo);
        previo = instante;
        actual = nuevo;
        if medir
            entrar(ram);
            ultima = instante;
            coste = coste + toc(token)-instante;
        end
    end

    function [segundos,r] = cerrar(total)
        assert(total>=previo,'VMM:Reloj','El total precede a la última marca.');
        if medir, terminarVisita(); end
        valores = tiempos;
        valores(actual) = valores(actual) + (total-previo);
        segundos = cell2struct(num2cell(valores),nombres,2);
        r = struct();
        if ~medir, return; end
        r.processorCount = procesadores;
        r.cpuSeconds = cpuAnterior-cpuInicial;
        r.cpuAveragePercent = 100*r.cpuSeconds/(procesadores*total);
        r.ramStartMB = ramInicial;
        r.ramMaxMB = max(pico);
        r.ramIncrementalMB = r.ramMaxMB-ramInicial;
        % La muestra entre visitas pertenece a ambas y se cuenta una vez en el total.
        r.ramSamples = sum(muestras) - conRAM*(sum(visitas)-1);
        r.samplingSeconds = coste;
        cpu(visitas==0) = NaN;
        for k=1:numel(nombres)
            pct = NaN;
            if valores(k)>0, pct=100*cpu(k)/(procesadores*valores(k)); end
            r.stageResources.(nombres{k}) = struct('cpuSeconds',cpu(k), ...
                'cpuAveragePercent',pct,'ramFirstMiB',primera(k),'ramMaxMiB',pico(k), ...
                'ramMaxGrowthMiB',aumento(k),'ramSamples',muestras(k),'visits',visitas(k));
        end
    end
end
