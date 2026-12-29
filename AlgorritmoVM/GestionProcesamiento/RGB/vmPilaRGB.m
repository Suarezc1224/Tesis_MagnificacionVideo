classdef vmPilaRGB < handle
    % Volumen binario privado, por cuadros contiguos, sin cuantización.
    % Se intercambian planos espaciales y bloques de series de tiempo completas.
    properties (SetAccess=private)
        forma
        n=0
        bytes
    end
    properties (Access=private)
        archivo
        fid=-1
        tipo
        complejo
        elementos
        ancho
    end
    methods
        function obj=vmPilaRGB(forma,tipo,complejo,bytes)
            obj.forma=forma;
            obj.tipo=validatestring(tipo,{'single','double'});
            obj.complejo=complejo;
            obj.bytes=bytes;
            obj.elementos=prod(forma);
            obj.ancho=4*(1+strcmp(obj.tipo,'double'))*(1+complejo);
            obj.archivo=[tempname '.vmrgb'];
            [obj.fid,msg]=fopen(obj.archivo,'w+b');
            assert(obj.fid~=-1,'VM:TemporalRGB','No se pudo abrir el temporal. %s',msg);
        end
        function delete(obj)
            if obj.fid>=0
                fclose(obj.fid);
                obj.fid=-1;
                if isfile(obj.archivo), delete(obj.archivo); end
            end
        end
        function guardar(obj,j,x)
            assert(j>=1 && j<=obj.n+1 && numel(x)==obj.elementos && (obj.complejo || isreal(x)));
            if obj.complejo
                x=[real(x(:)) imag(x(:))];
            end
            obj.escribir(j,0,x);
            obj.n=max(obj.n,j);
        end
        function x=leer(obj,j)
            x=obj.extraer(j,0,obj.elementos*(1+obj.complejo));
            if obj.complejo
                x=complex(x(1:obj.elementos),x(obj.elementos+1:end));
            end
            x=reshape(x,obj.forma);
        end
        function sumar(obj,j,iy,ix,valor)
            if j<=obj.n
                x=obj.leer(j);
            else
                x=zeros(obj.forma,obj.tipo);
            end
            x(iy,ix)=x(iy,ix)+valor;
            obj.guardar(j,x);
        end
        function filtrar(obj,f,grupo,inicio,fin)
            % Cada grupo contiene posiciones contiguas de un mismo cuadro.
            % Se conserva la longitud temporal incluso en el último bloque.
            if nargin<3, grupo=1; end
            if nargin<4, inicio=1; fin=obj.elementos; end
            assert(~obj.complejo && obj.n>0 && mod(fin-inicio+1,grupo)==0);
            paso=grupo*max(1,floor(obj.bytes/(grupo*obj.ancho*obj.n)));
            for i=inicio:paso:fin
                m=min(paso,fin-i+1);
                x=zeros(m,1,obj.n,obj.tipo);
                for j=1:obj.n
                    x(:,1,j)=obj.extraer(j,i-1,m);
                end
                y=f(reshape(x,grupo,m/grupo,obj.n));
                if isempty(y), continue; end % pasada de estadísticos sin escritura
                y=reshape(y,m,obj.n);
                assert(isreal(y),'VM:ComplejoRGB','Se esperaba una señal real.');
                for j=1:obj.n
                    obj.escribir(j,i-1,y(:,j));
                end
            end
        end
    end
    methods (Access=private)
        function situar(obj,j,offset)
            pos=((j-1)*obj.elementos+offset)*obj.ancho;
            assert(fseek(obj.fid,pos,'bof')==0,'VM:TemporalRGB','Error al posicionar la pila temporal.');
        end
        function x=extraer(obj,j,offset,m)
            assert(j>=1 && j<=obj.n);
            obj.situar(j,offset);
            x=fread(obj.fid,m,['*' obj.tipo]);
            assert(numel(x)==m,'VM:TemporalRGB','Lectura temporal incompleta.');
        end
        function escribir(obj,j,offset,x)
            obj.situar(j,offset);
            assert(fwrite(obj.fid,x,obj.tipo)==numel(x),'VM:TemporalRGB', ...
                'Escritura temporal incompleta. Compruebe el espacio disponible.');
        end
    end
end
