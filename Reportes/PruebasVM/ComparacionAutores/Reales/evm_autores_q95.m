function archivo=evm_autores_q95(tipo,vidFile,outDir,alpha,fl,fh,samplingRate)
% Ensayo aislado. Ejecutar el cuerpo verificado en memoria para fijar solo
% la calidad de VideoWriter. No escribir ni reemplazar las fuentes del MIT.
lambda_c=16; chromAttenuation=0; resultsDir=outDir; r1=.4; r2=.05; level=2; %#ok<NASGU>
switch tipo
    case "Ideal"
        nombre='amplify_spatial_lpyr_temporal_ideal';
        huella='27D8F0A323B2646C9D2DEB6CE9460BB2E4F9DEA8C84B373B752820D76BEA7FEB';
    case "Butterworth"
        nombre='amplify_spatial_lpyr_temporal_butter';
        huella='285D853F69CC4F59F257767B04574E16455099C7D9B45FA68BCCC939E1BDF34C';
    case "IIR"
        nombre='amplify_spatial_lpyr_temporal_iir';
        huella='82A30A9A9FF03F8B425A3EFAB3F36B64D744263FD87FE37252EE5310878B6214';
    case "IdealColor"
        nombre='amplify_spatial_Gdown_temporal_ideal'; chromAttenuation=1; %#ok<NASGU>
        huella='16D82CAC9D7FF4C8DBFAB123360EBF38B75EB86DF4A09D4EE095B39B8AA9BD32';
    otherwise
        error('Motor EVM desconocido');
end
archivo=which(nombre);
fid=fopen(archivo,'rb'); assert(fid>=0);
bytes=fread(fid,Inf,'*uint8'); fclose(fid);
md=java.security.MessageDigest.getInstance('SHA-256');
hash=reshape(dec2hex(typecast(md.digest(typecast(bytes,'int8')),'uint8'),2).',1,[]);
assert(strcmp(hash,huella),'El archivo de referencia no coincide con el verificado.');
lineas=splitlines(strtrim(native2unicode(bytes(:)','UTF-8')));
k=find(startsWith(lineas,'function ')); assert(isscalar(k));
while endsWith(strtrim(lineas{k}),'...'), k=k+1; end
assert(strcmp(strtrim(lineas{end}),'end'));
cuerpo=strjoin(lineas(k+1:end-1),newline);
assert(count(cuerpo,'open(vidOut)')==1);
cuerpo=strrep(cuerpo,'open(vidOut)','vidOut.Quality=95; open(vidOut)');
evalc(cuerpo);
assert(vidOut.Quality==95);
end
