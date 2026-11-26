function ejecutar_comparacion(videoIndices)
% Ejecuta las funciones originales que usa Tesis2/gui_magnification.m.
% No regenera entradas ni cambia algoritmos. Reanuda resultados ya terminados.
root=fileparts(fileparts(mfilename('fullpath')));
if nargin<1, videoIndices=1:3; end
validateattributes(videoIndices,{'numeric'},{'vector','integer','>=',1,'<=',3});
addpath(genpath(fullfile(root,'Tesis2','vidmag-master')));
addpath(genpath(fullfile(root,'Tesis2','Riesz_Matlab')));
out=fullfile(root,'Desarrollo');
if ~isfolder(fullfile(out,'videos')), mkdir(fullfile(out,'videos')); end
if ~isfolder(fullfile(out,'datos')), mkdir(fullfile(out,'datos')); end
assert(contains(which('phaseAmplify'),fullfile('Tesis2','vidmag-master')));
assert(contains(which('amplify_spatial_lpyr_temporal_ideal'),fullfile('Tesis2','vidmag-master')));
assert(contains(which('rieszMagnifyVideo'),fullfile('Tesis2','Riesz_Matlab')));
sources={'video_barra_horizontal','video_rectangulo_vertical','video_circulo_brillo'};
methods={'EVM_Ideal','EVM_Butterworth','EVM_IIR','PVM_FIRWindowBP', ...
    'PVM_differenceOfButterworths','PVM_differenceOfIIR','Riesz_Butterworth', ...
    'EVM_control0','PVM_control0','Riesz_control0'};
config=struct('alpha',15,'fs',30,'lowHz',1,'highHz',3,'lambda_c',16, ...
    'chroma',0,'evm_r1',0.4,'evm_r2',0.05,'pvm_sigma',3,'pvm_pyramid','octave','riesz_sigma',2);
save(fullfile(out,'datos','configuracion.mat'),'config');
fid=fopen(fullfile(out,'datos','rutas_funciones.txt'),'w');
fprintf(fid,'%s\n%s\n%s\nMATLAB %s\n',which('phaseAmplify'), ...
    which('amplify_spatial_lpyr_temporal_ideal'),which('rieszMagnifyVideo'),version); fclose(fid);
for v=reshape(videoIndices,1,[])
    input=fullfile(root,'Data',[sources{v} '.avi']);
    for m=1:numel(methods)
        method=methods{m}; a=config.alpha;
        if contains(method,'control0'), a=0; end
        folder=fullfile(out,'videos',sources{v});
        if ~isfolder(folder), mkdir(folder); end
        target=fullfile(folder,[method '.avi']);
        done=fullfile(folder,[method '.completo.mat']);
        if isfile(done) && isfile(target)
            previous=load(done,'meta');
            assert(isequaln(previous.meta.config,config) && previous.meta.alpha==a, ...
                'Los parametros cambiaron. Archive las salidas anteriores antes de repetir el experimento.');
            fprintf('EXISTE %s %s\n',sources{v},method); continue;
        end
        stage=fullfile(out,'datos',['temporal_' sources{v} '_' method]);
        if ~isfolder(stage), mkdir(stage); end
        fprintf('\nINICIO %s %s %s\n',sources{v},method,datestr(now,31)); tic;
        try
            switch method
                case 'EVM_Ideal'
                    amplify_spatial_lpyr_temporal_ideal(input,stage,a,config.lambda_c,config.lowHz,config.highHz,config.fs,config.chroma);
                case {'EVM_Butterworth','EVM_control0'}
                    amplify_spatial_lpyr_temporal_butter(input,stage,a,config.lambda_c,config.lowHz,config.highHz,config.fs,config.chroma);
                case 'EVM_IIR'
                    amplify_spatial_lpyr_temporal_iir(input,stage,a,config.lambda_c,config.evm_r1,config.evm_r2,config.chroma);
                case {'PVM_FIRWindowBP','PVM_differenceOfButterworths','PVM_differenceOfIIR','PVM_control0'}
                    filter=@FIRWindowBP;
                    if strcmp(method,'PVM_differenceOfButterworths'), filter=@differenceOfButterworths; end
                    if strcmp(method,'PVM_differenceOfIIR'), filter=@differenceOfIIR; end
                    name=phaseAmplify(input,a,config.lowHz,config.highHz,config.fs,stage,'sigma',config.pvm_sigma, ...
                        'pyrType',config.pvm_pyramid,'temporalFilter',filter);
                    assert(isfile(fullfile(stage,name)));
                case {'Riesz_Butterworth','Riesz_control0'}
                    rieszMagnifyVideo(input,fullfile(stage,'resultado.avi'),a,config.lowHz,config.highHz, ...
                        'SamplingRate',config.fs,'Overwrite',true,'Verbose',false,'Sigma',config.riesz_sigma);
            end
            files=dir(fullfile(stage,'*.avi'));
            assert(numel(files)==1,'Salida ambigua o ausente');
            movefile(fullfile(files(1).folder,files(1).name),target,'f');
            seconds=toc; reader=VideoReader(target);
            frames=0; while hasFrame(reader), readFrame(reader); frames=frames+1; end
            meta=struct('source',input,'method',method,'alpha',a,'seconds',seconds, ...
                'frames',frames,'fps',reader.FrameRate,'height',reader.Height,'width',reader.Width, ...
                'date',datestr(now,31),'config',config);
            assert(meta.fps==30 && meta.height==400 && meta.width==400 && frames>280);
            save(done,'meta');
            fprintf('\nTERMINADO %s %s: %d cuadros, %.1f s\n',sources{v},method,frames,seconds);
        catch err
            fid=fopen(fullfile(folder,[method '.error.txt']),'w'); fprintf(fid,'%s',getReport(err,'extended','hyperlinks','off')); fclose(fid);
            fprintf(2,'FALLO %s %s: %s\n',sources{v},method,err.message);
        end
        close all force;
    end
end
fprintf('\nLOTE FINALIZADO\n');
end
