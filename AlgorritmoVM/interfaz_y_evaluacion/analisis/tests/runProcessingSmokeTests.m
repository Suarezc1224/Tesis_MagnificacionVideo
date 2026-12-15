function runProcessingSmokeTests()
%RUNPROCESSINGSMOKETESTS Every exposed family writes all frames on a short clip.
    code=fileparts(fileparts(fileparts(mfilename('fullpath'))));
    addpath(code);
    familias={'EVM','EVM','EVM','PVM','Riesz','PVM','PVM','PVM'};
    folder=tempname; mkdir(folder);
    cleanup=onCleanup(@()rmdir(folder,'s')); %#ok<NASGU>
    input=fullfile(folder,'entrada.avi');
    writer=VideoWriter(input,'Uncompressed AVI'); writer.FrameRate=30; open(writer);
    [x,y]=meshgrid(1:64,1:64);
    for n=1:30
        shift=0.2*sin(2*pi*2*(n-1)/30);
        image=uint8(128+45*cos(2*pi*(x-shift)/16).*exp(-((y-32)/25).^2));
        writeVideo(writer,repmat(image,1,1,3));
    end
    close(writer); clear writer;
    for method=1:8
        configurar_vm(familias{method});
        subfolder=fullfile(folder,sprintf('metodo_%d',method)); mkdir(subfolder);
        output=fullfile(subfolder,'salida.avi');
        switch method
            case 1
                amplify_spatial_lpyr_temporal_ideal(input,subfolder,0,16,1,3,30,0);
            case 2
                amplify_spatial_lpyr_temporal_butter(input,subfolder,0,16,1,3,30,0);
            case 3
                amplify_spatial_lpyr_temporal_iir(input,subfolder,0,16,0.4,0.05,0);
            case 4
                phaseAmplify(input,1,1,3,30,subfolder,'pyrType','octave');
            case 5
                rieszMagnifyVideo(input,output,1,1,3,'SamplingRate',30,'Verbose',false);
            case 6
                bilateralVideoMagnification(input,output,1,2,30,0.25,'PyramidType','octave');
            case 7
                jerkAwareVideoAccelerationMagnification(input,output,1,2,30,1,'PyramidType','octave');
            case 8
                handheldPhaseMagnification(input,output,1,1,3,30,[16 16 16 16],'PyramidType','octave');
        end
        videos=dir(fullfile(subfolder,'*.avi'));
        assert(numel(videos)==1,'El metodo %d no produjo una salida unica.',method);
        reader=VideoReader(fullfile(subfolder,videos(1).name)); count=0;
        while hasFrame(reader), readFrame(reader); count=count+1; end
        dimensions=[reader.Height reader.Width];
        clear reader;
        assert(count==30 && isequal(dimensions,[64 64]), ...
            'El metodo %d no conserva cuadros/dimensiones: %d cuadros.',method,count);
        if method<=3
            config=struct('CaptureFs',30,'Mode','X','BandHz',[1 3], ...
                'TargetFrequencyHz',2,'MaxShift',3);
            result=vmmAnalyzeVideos(input,{fullfile(subfolder,videos(1).name)},config);
            assert(abs(result.summary.Gain-1)<0.2, ...
                'El control EVM alpha=0 altera la ganancia de movimiento.');
        end
        fprintf('PROCESSING_METHOD_%d_PASSED\n',method);
    end
    fprintf('TESIS3_PROCESSING_SMOKE_PASSED\n');
end
