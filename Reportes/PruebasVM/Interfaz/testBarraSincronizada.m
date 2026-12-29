function testBarraSincronizada()
% Dos AVI de control en una carpeta temporal. Cada canal identifica su cuadro.
% Comparar los dos paneles al buscar en ambos sentidos, pausar, reanudar,
% cambiar de vista y alcanzar los límites del intervalo común, sin magnificar.
configurar_pruebas_vm;
carpeta=tempname; mkdir(carpeta);
limpiar=onCleanup(@() rmdir(carpeta,'s'));
archivos={fullfile(carpeta,'entrada.avi'),fullfile(carpeta,'salida.avi')};
crear(archivos{1},1,31);
crear(archivos{2},2,26);
f=uifigure('Visible','off','Position',[1 1 1100 660]);
cerrar=onCleanup(@() delete(f));
g=uigridlayout(f,[3 2],'RowHeight',{'1x',36,36});
a={uiaxes(g),uiaxes(g)};
play=uibutton(g,'Text','Reproducir');
r=vmmReproduccionPar(g,a,play,@() [],@(activo) set(play,'UserData',activo));
liberar=onCleanup(@() r.liberar());
r.panel.Layout.Row=3; r.panel.Layout.Column=[1 2];
buscar=@(tag) findall(f,'Tag',tag);
s=buscar('CuadroVM'); izq=buscar('AnteriorVM'); der=buscar('SiguienteVM');
r.cargar(archivos,[31 26]);
assert(isequal(s.Limits,[1 26]) && strcmp(izq.Enable,'off'));
verificar(a,s,1);
saltar(s,18.7); verificar(a,s,19);
pulsar(izq); verificar(a,s,18);
pulsar(der); verificar(a,s,19);
saltar(s,6); verificar(a,s,6);
pulsar(der); verificar(a,s,7);
assert(contains(buscar('PosicionVM').Text,'00:00.600'));
pulsar(play);
esperar(s,7);
pulsar(izq);
k=s.Value; assert(~play.UserData);
pause(.22); verificar(a,s,k);
vmmVistaVideos(f,g,a,{play,r.panel});
assert(isscalar(findall(buscar('VistaVideosVM'),'Tag','CuadroVM')));
verificar(a,s,k);
seleccion=buscar('SeleccionVistaVM');
for j=[3 2 1]
    seleccion.Value=seleccion.Items{j}; seleccion.ValueChangedFcn(seleccion,[]);
    saltar(s,12+j); verificar(a,s,12+j);
    pulsar(der); verificar(a,s,13+j);
    pulsar(izq); verificar(a,s,12+j);
end
pulsar(play); esperar(s,13);
s.ValueChangingFcn(s,struct('Value',22));
assert(~play.UserData);
saltar(s,22); verificar(a,s,22);
f.WindowKeyPressFcn(f,struct('Key','escape'));
assert(r.panel.Parent==g && isequal(r.panel.Layout.Column,[1 2]));
verificar(a,s,22);
saltar(s,26); assert(strcmp(der.Enable,'off'));
pulsar(der); verificar(a,s,26);
pulsar(play); esperar(s,26); pulsar(play);
assert(s.Value<26); verificar(a,s,s.Value);
r.liberar(); pulsar(der); verificar(a,s,s.Value);
saltar(s,1); pulsar(izq); verificar(a,s,1);
r.quitarSalida(); assert(s.Limits(2)==31);
saltar(s,30); pulsar(der);
img=findobj(a{1},'Type','image'); assert(img.CData(1,1,1)==31);
r.cargar(archivos(1));
assert(isequal(s.Limits,[1 31]) && s.Value==1);
clear liberar cerrar limpiar
disp('BARRA_SINCRONIZADA_OK')
end

function esperar(s,k)
reloj=tic;
while s.Value==k && toc(reloj)<4, pause(.03); end
assert(s.Value~=k,'El reproductor no avanzó.');
end
function saltar(s,k)
s.Value=k; s.ValueChangedFcn(s,[]);
end
function pulsar(b)
b.ButtonPushedFcn(b,[]);
end
function verificar(a,s,k)
assert(s.Value==k);
for j=1:2
    img=findobj(a{j},'Type','image');
    assert(isequal(img.CData,cuadro(j,k)),'Desfase en el panel %d, cuadro %d.',j,k);
end
end
function crear(ruta,j,n)
w=VideoWriter(ruta,'Uncompressed AVI'); w.FrameRate=10; open(w);
cerrar=onCleanup(@() close(w));
for k=1:n, writeVideo(w,cuadro(j,k)); end
end
function x=cuadro(j,k)
x=repmat(reshape(uint8([k j*75 255-k]),1,1,3),[48 64 1]);
end
