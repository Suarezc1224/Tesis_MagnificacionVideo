function r=comparar_filtros(destino)
% Señales anteriores a la escritura de video. Ver PROTOCOLO.md.
aqui=fileparts(mfilename('fullpath'));
if nargin<1, destino=aqui; end
archivo=fullfile(destino,'filtros.csv');
assert(~isfile(archivo),'Elija otra carpeta para conservar el registro.');
raiz=fileparts(fileparts(fileparts(aqui)));
anterior=path; restaurar=onCleanup(@() path(anterior));
fs=24; lo=1.8; hi=3; r=table;
for version=["Autores","Tesis"]
    path(anterior);
    if version=="Autores"
        evm=fullfile(raiz,'Algoritmos','EVM_Matlab');
        pvm=fullfile(raiz,'Algoritmos','vidmag-master','Filters');
    else
        evm=fullfile(raiz,'AlgorritmoVM','EVM');
        pvm=fullfile(raiz,'AlgorritmoVM','PVM','Filters');
    end
    addpath(evm,pvm,'-begin');
    assert(startsWith(which('ideal_bandpassing'),evm));
    for nombre={'FIRWindowBP','differenceOfButterworths','differenceOfIIR'}
        assert(startsWith(which(nombre{1}),pvm));
    end
    for tipo=["EVM_Ideal","Butterworth","EVM_IIR","PVM_IIR","PVM_FIR"]
        largos=1200;
        if tipo=="PVM_FIR", largos=[120 121]; end
        for n=largos
            t=(0:n-1)'/fs;
            for nominal=[1.2 1.8 2.4 3 7.2]
                % El bin más cercano evita fuga en la convolución circular.
                f=round(nominal*n/fs)*fs/n;
                ang=2*pi*f*t; x=sin(ang);
                cubo=repmat(reshape(x,1,1,[]),20,2,1);
                switch tipo
                    case "EVM_Ideal"
                        y=ideal_bandpassing(cubo,3,lo,hi,fs);
                    case "Butterworth"
                        % Misma recurrencia de dos pasabajos que en EVM.
                        y=differenceOfButterworths(cubo,lo/fs,hi/fs);
                    case "PVM_IIR"
                        y=differenceOfIIR(cubo,lo/fs,hi/fs);
                    case "EVM_IIR"
                        % x(1)=0, estado inicial nulo en ambos motores.
                        y=filter(.4,[1 -.6],x)-filter(.05,[1 -.95],x);
                    case "PVM_FIR"
                        y=FIRWindowBP(cubo,lo/fs,hi/fs);
                end
                if ~isvector(y), y=reshape(y(1,1,:),[],1); end
                idx=1:n;
                if n==1200, idx=601:1200; end
                X=[sin(ang) cos(ang) ones(n,1)]; b=X(idx,:)\double(y(idx));
                modH=hypot(b(1),b(2)); fase=atan2d(b(2),b(1));
                if modH<1e-7, fase=NaN; end
                fila=table(version,tipo,n,nominal,f,modH,fase, ...
                    'VariableNames',{'Version','Filtro','N','Nominal_Hz','Frecuencia_Hz','Ganancia','Fase_deg'});
                if isempty(r), r=fila; else, r=[r;fila]; end %#ok<AGROW>
            end
        end
    end
end
assert(height(r)==60 && all(isfinite(r.Ganancia)));
writetable(r,archivo);
disp(r(r.Nominal_Hz==2.4,:))
disp('FILTROS_AISLADOS_OK')
end
