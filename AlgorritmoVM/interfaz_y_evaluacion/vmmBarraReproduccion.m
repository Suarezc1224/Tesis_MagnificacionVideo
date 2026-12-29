function barra=vmmBarraReproduccion(padre,buscar,pausar)
% Un índice entero para todo el reproductor. El cuadro 1 corresponde a t = 0.
panel=uipanel(padre,'BorderType','none','Tag','BarraTiempoVM');
g=uigridlayout(panel,[1 4],'ColumnWidth',{40,40,'1x',165}, ...
    'Padding',[0 1 0 1],'ColumnSpacing',12,'BackgroundColor',[.93 .96 .98]);
anterior=uibutton(g,'Text','−1','Tag','AnteriorVM','Tooltip','Cuadro anterior', ...
    'ButtonPushedFcn',@(~,~) saltar(-1));
siguiente=uibutton(g,'Text','+1','Tag','SiguienteVM','Tooltip','Cuadro siguiente', ...
    'ButtonPushedFcn',@(~,~) saltar(1));
cursor=uislider(g,'Tag','CuadroVM','Limits',[1 2],'Value',1, ...
    'MajorTicks',[],'MinorTicks',[],'Tooltip','Arrastre y suelte para ir a otro cuadro', ...
    'ValueChangingFcn',@arrastrar,'ValueChangedFcn',@soltar);
indicador=uilabel(g,'Tag','PosicionVM','Text','—','HorizontalAlignment','center', ...
    'FontWeight','bold','FontColor',[.04 .21 .34],'FontSize',12);
actual=1; total=0; fps=1;
barra=struct('panel',panel,'configurar',@configurar,'mostrar',@mostrar);
configurar(0,1);

    function configurar(n,tasa)
        total=n; fps=tasa;
        cursor.Value=1;
        cursor.Limits=[1 max(2,total)];
        mostrar(1);
    end
    function mostrar(k)
        actual=k;
        cursor.Value=k;
        cursor.Enable=total>1;
        anterior.Enable=k>1;
        siguiente.Enable=k<total;
        if total==0, indicador.Text='—'; else, rotular(k); end
    end
    function rotular(k)
        ms=round(1000*(k-1)/fps);
        indicador.Text=sprintf('%02d:%02d.%03d    %d / %d', ...
            floor(ms/60000),mod(floor(ms/1000),60),mod(ms,1000),k,total);
    end
    function saltar(paso)
        if total<2, return; end
        pausar();
        buscar(min(total,max(1,actual+paso)));
    end
    function arrastrar(~,ev)
        pausar();
        rotular(round(ev.Value));
    end
    function soltar(~,~)
        if total<2, return; end
        pausar();
        buscar(min(total,max(1,round(cursor.Value))));
    end
end
