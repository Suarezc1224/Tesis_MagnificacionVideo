function files = vmmCreateEvaluationDemo(parent)
%VMMCREATEEVALUATIONDEMO Analytic translations, with known ideal output.
    [~,id]=fileparts(tempname); folder=fullfile(parent,['ensayo_sintetico_' id(end-5:end)]);
    mkdir(folder);
    files=struct('folder',folder,'input',fullfile(folder,'original.avi'), ...
        'ideal',fullfile(folder,'ideal_ganancia5.avi'));
    fs=30; count=150; time=(0:count-1)'/fs;
    inputShift=0.4*sin(2*pi*2*time); idealShift=5*inputShift;
    [x,y]=meshgrid(1:128,1:96);
    paths={files.input,files.ideal}; shifts={inputShift,idealShift};
    for j=1:2
        writer=VideoWriter(paths{j},'Uncompressed AVI'); writer.FrameRate=fs; open(writer);
        cleanup=onCleanup(@()close(writer));
        for n=1:count
            image=0.45+0.20*tanh((x-64-shifts{j}(n))/3)+ ...
                0.10*cos(2*pi*(x-shifts{j}(n))/19).*exp(-((y-48)/35).^2);
            frame=uint8(round(255*min(1,max(0,image))));
            writeVideo(writer,repmat(frame,1,1,3));
        end
        clear cleanup;
    end
    truth=table(time,inputShift,idealShift,'VariableNames', ...
        {'Tiempo_captura_s','Desplazamiento_entrada_px','Desplazamiento_ideal_px'});
    writetable(truth,fullfile(folder,'verdad_analitica.csv'));
    fid=fopen(fullfile(folder,'LEEME.txt'),'w','n','UTF-8');
    if fid<0, error('VMM:Write','No se pudo guardar la guia.'); end
    cleanup=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fprintf(fid,['Ensayo analitico; no son resultados de un algoritmo de magnificacion.\n' ...
        'fs=30 Hz; 150 cuadros; frecuencia=2 Hz; amplitud entrada=0.4 px; ideal=2 px.\n' ...
        'Abra el original, agregue ideal_ganancia5.avi como salida y como referencia ideal.\n' ...
        'Eje X, ROI [1 1 128 96], maximo 6 px, f0=2 Hz, ganancia objetivo=5.\n' ...
        'La cuantizacion y la interpolacion del estimador producen un error finito.\n']);
end
