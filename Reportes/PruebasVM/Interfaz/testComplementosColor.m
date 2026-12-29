function results = testComplementosColor()
% Prueba reproducible de los dos tipos de señal. Ver protocolo en README.
    configurar_vm('EVM');
    folder = tempname;
    mkdir(folder);
    cleanup = onCleanup(@() rmdir(folder,'s')); %#ok<NASGU>
    fs = 24;
    t = (0:95)/fs;
    wave = round(4*sin(2*pi*2*t));
    results = table;
    for channel = ["IQ","Y"]
        input = fullfile(folder,channel+".avi");
        writer = VideoWriter(input,'Uncompressed AVI');
        writer.FrameRate = fs;
        open(writer);
        for n = 1:numel(t)
            frame = 120*ones(80,96,3);
            if channel=="Y"
                change = [1 1 1]*wave(n);
            else
                change = [-2 1 0]*wave(n);
            end
            frame(17:64,25:72,:) = frame(17:64,25:72,:)+reshape(change,1,1,3);
            writeVideo(writer,uint8(frame));
        end
        close(writer);
        families = ["EVM","PVM","Riesz"];
        modes = ["Intensity","GreenMinusRed"];
        if channel=="IQ"
            modes = flip(modes);
        end
        for family = families
            variants = ["Control","Ideal","Guided"];
            if channel=="Y" && family=="EVM", variants = [variants,"BVMF","JerkAware"]; end
            files = cell(1,numel(variants));
            for k = 1:numel(variants)
                variant = variants(k);
                opts = struct('channels',char(channel),'filter','Ideal','guidedRadius',0, ...
                    'guidedEpsilon',0.01,'epsilonY',0.05,'beta',0.1,'targetHz',2);
                if variant=="Guided"
                    opts.guidedRadius = 4;
                elseif ismember(variant,["BVMF","JerkAware"])
                    opts.filter = char(variant);
                end
                files{k} = char(fullfile(folder,family+channel+variant+".avi"));
                magnificarColorPiramide(char(family),char(input),files{k}, ...
                    4*(variant~="Control"),1.5,2.5,fs,[],opts);
                reader = VideoReader(files{k});
                assert(reader.FrameRate==fs && reader.Width==96 && reader.Height==80);
                frames = read(reader);
                assert(size(frames,4)==numel(t));
                if variant=="Ideal", base = frames; end
                if variant=="Guided", assert(~isequal(base,frames),'El guiado no modificó el clip.'); end
                clear reader
            end
            config = struct('CaptureFs',fs,'ROI',[37 29 24 24],'Mode',char(modes(1)), ...
                'BandHz',[1 4],'TargetFrequencyHz',2,'StartSeconds',0.5,'EndSeconds',3.5);
            selected = vmmAnalyzeVideos(char(input),files,config);
            config.Mode = char(modes(2));
            other = vmmAnalyzeVideos(char(input),files,config);
            config.Mode = char(modes(1));
            config.ROI = [1 1 12 12];
            background = vmmAnalyzeVideos(char(input),files,config);
            metrics = selected.summary;
            assert(all(metrics.FramesCompared==72) && all(abs(metrics.FrequencyHz-2)<0.1));
            assert(abs(metrics.Gain(1)-1)<0.3 && all(metrics.Gain(2:end)>1));
            assert(all(isfinite(metrics.PhaseDegrees)) && all(abs(metrics.PhaseDegrees)<30));
            assert(all(other.summary.Amplitude<0.01) && all(background.summary.Amplitude<0.01));
            rows = table(repmat(family,numel(files),1),repmat(channel,numel(files),1),variants', ...
                metrics.Gain,metrics.FrequencyHz,metrics.PhaseDegrees,other.summary.Amplitude, ...
                background.summary.Amplitude,metrics.ClippedPercent,'VariableNames', ...
                {'Familia','Canal','Variante','Ganancia','Hz','FaseGrados','OtraAmplitud','Fondo','ExtremosPct'});
            disp(rows);
            results = [results; rows]; %#ok<AGROW>
        end
    end
    % Pulso de gran amplitud sobre una oscilación pequeña. Evaluar su entorno.
    pulse = reshape(0.4+0.01*sin(2*pi*2*t),1,1,[]);
    pulse(49) = pulse(49)+0.4;
    for method = ["BVMF","JerkAware"]
        if method=="BVMF", parameters = [0.05 10]; else, parameters = [0.1 1e-6]; end
        for k = 1:2
            d = evmIncrementoColor(pulse,4,fs,char(method),2,parameters(k));
            energy(k) = norm(reshape(d(45:53),[],1)); %#ok<AGROW>
        end
        assert(energy(1)<energy(2));
        fprintf('%s, norma del incremento en torno al pulso: %.6f frente a %.6f\n', ...
            method,energy(1),energy(2));
    end
end
