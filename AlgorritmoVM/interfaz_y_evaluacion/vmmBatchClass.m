function [ratio,label] = vmmBatchClass(seconds,duration,inputFrames,outputFrames)
% Clasificación por duración de captura. La latencia individual es independiente.
    ratio = NaN;
    label = 'No verificable';
    if ~isfinite(seconds) || seconds<=0 || ~isfinite(duration) || duration<=0
        return
    end
    ratio = seconds/duration;
    if ~isfinite(inputFrames) || inputFrames<=0 || outputFrames~=inputFrames
        return
    end
    if ratio<=1
        label = 'Dentro de la duración del video';
    elseif ratio<=2
        label = 'Cuasi-tiempo real';
    else
        label = 'Offline';
    end
end
