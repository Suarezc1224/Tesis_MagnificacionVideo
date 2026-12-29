function m=medir_par_real(x,y,fs,f0,lo,hi,alpha,esColor)
% Señal en la misma ventana de cuadros base. Solo se quita tendencia lineal.
x=detrend(x(:)); y=detrend(y(:)); n=numel(x); t=(0:n-1)'/fs;
k=(0:n-1)'; f=min(k,n-k)*fs/n;
b=f>=lo-1e-10 & f<=hi+1e-10; assert(any(b));
proyectar=@(v) real(ifft(fft(v).*b));
xb=proyectar(x); yb=proyectar(y); inc=y-x;
r=@(v) sqrt(mean(v.^2));
objetivo=x+alpha*xb;
ganancia=r(yb)/r(xb);
normal=NaN;
if alpha>0 && r(yb-xb)>eps
    normal=r(x+inc*alpha*r(xb)/r(yb-xb)-objetivo);
end
% Proyección en la frecuencia fijada antes del procesamiento.
coef=@(v) sum(v.*exp(-2i*pi*f0*t))*2/n;
fase=angle(coef(y)/coef(x))*180/pi;
if esColor, zona=f>=.7 & f<=3; else, zona=b; end
zona=zona & k<=n/2;
[~,i]=max(abs(fft(x)).*zona); [~,j]=max(abs(fft(y)).*zona);
m=table(f(i),f(j),abs(f(j)-f0),r(xb),r(yb),ganancia,abs(coef(y)/coef(x)),fase,...
    r(inc-proyectar(inc)),r(y-objetivo),normal,r(y-objetivo)/r(xb), ...
    'VariableNames',{'PicoEntrada_Hz','PicoSalida_Hz','ErrorPico_Hz','RMSentrada','RMSsalida',...
    'GananciaBanda','GananciaF0','FaseF0_deg','CambioFuera','RMSE','RMSE_normalizado','RMSE_relativo'});
end
