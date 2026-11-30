from pathlib import Path
import shutil

base=Path('Tesis3/Evaluacion/codigo')
def edit(relative,transform):
    p=base/relative
    old=p.read_text(encoding='utf-8')
    new=transform(old)
    if old==new: raise RuntimeError(f'No change: {relative}')
    backup=Path('tmp/tesis3_pre_ampliacion/Evaluacion')/relative
    backup.parent.mkdir(parents=True,exist_ok=True)
    if not backup.exists(): shutil.copy2(p,backup)
    p.write_text(new,encoding='utf-8')

edit('vidmag-master/Linear/ideal_bandpassing.m',lambda s:s.replace(
    'mask = Freq > wl & Freq < wh;',
    'Freq = min(Freq, samplingRate-Freq); % conjugate-symmetric two-sided mask\n    mask = Freq >= wl & Freq <= wh;'))
edit('vidmag-master/Linear/amplify_spatial_lpyr_temporal_butter.m',lambda s:s.replace(
    'fl/samplingRate', '2*fl/samplingRate').replace('fh/samplingRate','2*fh/samplingRate').replace('endIndex = len-10;','endIndex = len;'))
for name in ('ideal','iir'):
    edit(f'vidmag-master/Linear/amplify_spatial_lpyr_temporal_{name}.m',lambda s:s.replace('endIndex = len-10;','endIndex = len;'))
edit('vidmag-master/Filters/differenceOfButterworths.m',lambda s:s.replace(
    "butter(1, fl, 'low')","butter(1, 2*fl, 'low')").replace("butter(1, fh, 'low')","butter(1, 2*fh, 'low')"))
edit('vidmag-master/Filters/differenceOfIIR.m',lambda s:s.replace('    timeDimension = 3;', '''    % fl/fh arrive as fractions of fs. Map each to an exact discrete -3 dB pole.
    d = 1-cos(2*pi*[rl rh]);
    rates = sqrt(d.^2+2*d)-d;
    rl = rates(1); rh = rates(2);
    timeDimension = 3;'''))
fir='''function delta = FIRWindowBP(delta, fl, fh)
%FIRWINDOWBP Zero-phase periodic FIR, cutoffs are fractions of capture fs.
% Odd kernel length avoids dropping one coefficient and preserves symmetry.
    len=size(delta,3);
    if len<3, error('VMM:FIRLength','Se necesitan al menos tres cuadros.'); end
    order=2*floor((len-1)/2);
    coefficients=fir1(order,2*[fl fh],hamming(order+1));
    radius=order/2;
    kernel=zeros(1,len); kernel(mod(-radius:radius,len)+1)=coefficients;
    response=reshape(fft(kernel),1,1,len);
    for row=1:size(delta,1)
        delta(row,:,:)=real(ifft(fft(delta(row,:,:),[],3).*response,[],3));
    end
end
'''
edit('vidmag-master/Filters/FIRWindowBP.m',lambda s:fir)
def phase(s):
    s=s.replace("    addParameter(p, 'scaleVideo', defaultScale);", """    addParameter(p, 'scaleVideo', defaultScale);
    addParameter(p, 'gdgifRadius', 0, @(x) isscalar(x) && x>=0 && x==fix(x));
    addParameter(p, 'gdgifMu', 1e-4, @(x) isscalar(x) && isfinite(x) && x>0);""")
    s=s.replace('    magnifiedLumaFFT = zeros(h,w,nF,\'single\');', """    magnifiedLumaFFT = zeros(h,w,nF,'single');
    if p.Results.gdgifRadius>0
        scaleLumaFFT=complex(zeros(h,w,nF,'single'));
        if strcmp(pyrType,'octave'), orientations=4; else, orientations=8; end
    end""")
    old='            magnifiedLumaFFT(filtIDX{level,1}, filtIDX{level,2},frameIDX) = curLevelFrame + magnifiedLumaFFT(filtIDX{level,1}, filtIDX{level,2},frameIDX);'
    assert old in s
    s=s.replace(old,"""            if p.Results.gdgifRadius>0
                scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            else
                magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            end""")
    old='    end\n    %% Add unmolested lowpass residual'
    assert old in s
    s=s.replace(old,"""        % Sum all orientations of a scale before filtering its real detail image.
        if p.Results.gdgifRadius>0 && (mod(level-1,orientations)==0 || level==numLevels-1)
            for frameIDX=1:nF
                detail=real(ifft2(ifftshift(scaleLumaFFT(:,:,frameIDX))));
                detail=vmmRowGdgif(detail,p.Results.gdgifRadius,p.Results.gdgifMu);
                magnifiedLumaFFT(:,:,frameIDX)=magnifiedLumaFFT(:,:,frameIDX)+fftshift(fft2(detail));
            end
            scaleLumaFFT(:)=0;
        end
    end
    %% Add unmolested lowpass residual""")
    return s
edit('vidmag-master/PhaseBased/phaseAmplify.m',phase)
def pyramid(s):
    s=s.replace('    for filterIndex = 1:numel(filters)', """    switch pyramidType
        case 'octave', scalesPerOctave=1;
        case 'quarterOctave', scalesPerOctave=4;
        otherwise, scalesPerOctave=2;
    end
    for filterIndex = 1:numel(filters)""")
    return s.replace("'pyramidType', pyramidType);", "'pyramidType', pyramidType, 'scalesPerOctave', scalesPerOctave);")
edit('methods/common/vmmCreatePhasePyramid.m',pyramid)
for relative in ('methods/jerk_aware_acceleration/jerkAwareVideoAccelerationMagnification.m',
                 'methods/handheld_phase_magnification/handheldPhaseMagnification.m'):
    edit(relative,lambda s:s.replace('2^(-(scaleGroup-1)/2)','2^(-(scaleGroup-1)/pyramid.scalesPerOctave)').replace(
        'coarseLevel = 2+(coarseGroup-1)*pyramid.orientations;',
        'coarseLevel = 2+(coarseGroup-1)*pyramid.orientations+mod(level-2,pyramid.orientations);'))
edit('methods/handheld_phase_magnification/handheldPhaseMagnification.m',lambda s:s.replace(
    'size(acceleration, 2), roi, state.processSize);','size(acceleration, 2), roi, state.sourceSize);'))
edit('methods/common/vmmReadVideoFFT.m',lambda s:s.replace('if scale ~= 1','if ~isequal(sourceSize,processSize)'))
edit('methods/bilateral_magnification/bilateralVideoMagnification.m',lambda s:s.replace(
    '    normalization = abs(sum(rawKernel .*',
    '    rawKernel = rawKernel-mean(rawKernel); % finite-window DC balance\n    normalization = abs(sum(rawKernel .*'))

# The two front ends use exactly the same implementation of each method.
for p in (base/'vidmag-master').rglob('*.m'):
    destination=Path('Tesis3/Filtros/codigo')/p.relative_to(base)
    if destination.read_bytes()!=p.read_bytes(): shutil.copy2(p,destination)
for p in (base/'methods').rglob('*.m'):
    destination=Path('Tesis3/Filtros/codigo')/p.relative_to(base)
    if not destination.exists() or destination.read_bytes()!=p.read_bytes(): shutil.copy2(p,destination)
for name in ('writeLabeledVideo.m','vmmWriteResultMetadata.m'):
    shutil.copy2(base/name,Path('Tesis3/Filtros/codigo')/name)
print('CLASSICAL_FILTER_UPGRADE_APPLIED')
