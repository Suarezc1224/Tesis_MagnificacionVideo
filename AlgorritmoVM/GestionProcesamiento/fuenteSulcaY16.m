function [fuente,c]=fuenteSulcaY16(id,python)
% FUENTESULCAY16 Abre el lector verificado del ensayo anterior por pasada.
arguments
    id (1,1) string
    python (1,1) string = fullfile(getenv('USERPROFILE'),'.cache','codex-runtimes',...
        'codex-primary-runtime','dependencies','python','python.exe')
end
assert(~isempty(regexp(id,'^S[0-9]{2}$','once')),'Identificador inválido.');
raiz=fileparts(fileparts(fileparts(mfilename('fullpath'))));
base=fullfile(raiz,'Data','resultados','Paneles_EVM');
script=fullfile(base,'Sulca16','fuente.py');
assert(isfile(python)&&isfile(script),'Falta Python o el lector original de los RAR.');
c=jsondecode(fileread(fullfile(base,'Frank_Sulca',id,'datos.json')));
assert(strcmp(c.id,id)&&c.n==600&&~ismember(id,["S03" "S06" "S07" "S10"]),...
    'Se necesita una toma completa de 600 cuadros.');
tipo='int16';
if endsWith(c.origen,'.tif'),tipo='uint16';end
fuente=struct('alto',512,'ancho',640,'n',c.n,'tipo',tipo,...
    'abrir',@()abrir(python,script,id,tipo));
end

function [leer,terminar,cierre]=abrir(python,script,id,tipo)
p=System.Diagnostics.Process;
p.StartInfo.FileName=char(python);
p.StartInfo.Arguments=sprintf('-B "%s" %s',script,id);
p.StartInfo.UseShellExecute=false;
p.StartInfo.RedirectStandardOutput=true;
p.StartInfo.CreateNoWindow=true;
assert(p.Start());
br=System.IO.BinaryReader(p.StandardOutput.BaseStream);
cierre=onCleanup(@()cerrar(p,br));
leer=@(cuantos)leerBloque(br,tipo,cuantos);
terminar=@()comprobar(p,br,id);
end

function x=leerBloque(br,tipo,cuantos)
x=zeros(512,640,cuantos,tipo);
for j=1:cuantos
    b=uint8(br.ReadBytes(int32(512*640*2)));
    assert(numel(b)==512*640*2,'Cuadro incompleto del lector de Sulca.');
    x(:,:,j)=reshape(typecast(b(:),tipo),640,512).';
end
if strcmp(tipo,'int16'),x(1,:,:)=x(2,:,:);end
end

function comprobar(p,br,id)
assert(br.BaseStream.ReadByte()==-1,'Datos sobrantes en la fuente.');
p.WaitForExit();
assert(p.ExitCode==0,'Error de contador, lectura o SHA-256 en %s.',id);
end

function cerrar(p,br)
br.Close();
p.WaitForExit();
p.Dispose();
end
