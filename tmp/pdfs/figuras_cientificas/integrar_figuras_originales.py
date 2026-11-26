from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
p=ROOT/'TT_Overleaft/sections/02_Capitulo2_MarcoTeorico.tex'
s=p.read_text(encoding='utf-8-sig')

def replace_figure(label, content, lead=''):
    global s
    needle=r'\label{'+label+'}'
    assert s.count(needle)==1
    pos=s.index(needle)
    begin=s.rfind(r'\begin{figure}',0,pos)
    end=s.index(r'\end{figure}',pos)+len(r'\end{figure}')
    assert begin>=0
    s=s[:begin]+lead+content+s[end:]

replace_figure('fig:evm_pipeline',r'''\begin{figure}[htbp]
\centering
\includegraphics[width=0.99\linewidth]{figures/articulos/evm_wu2012_fig2.pdf}
\caption[Diagrama original de magnificación euleriana]{Diagrama original de EVM: las bandas espaciales se filtran temporalmente, reciben ganancias por escala y se combinan con la señal original antes de la reconstrucción; los cortes espacio--tiempo de entrada y salida permiten observar el cambio de movimiento. Reproducida de la Figura~2 de Wu et al., con recorte de márgenes y etiquetas originales; versión de autor en DSpace@MIT bajo \href{https://creativecommons.org/licenses/by-nc-sa/4.0/}{CC BY-NC-SA 4.0} \cite{wu2012eulerian}.}
\label{fig:evm_pipeline}
\end{figure}''',lead=r'''La Figura~\ref{fig:evm_pipeline} muestra la arquitectura publicada por los autores: cada volumen representa la evolución temporal de una banda espacial, mientras que las ramas que llegan a los sumadores conservan la información original; de este modo, la salida integra la variación seleccionada y amplificada, en correspondencia con las ecuaciones~\eqref{eq:filtrado_temporal_multiescala}--\eqref{eq:reconstruccion_euleriana}.

''')

replace_figure('fig:fase_pipeline',r'''\begin{figure}[htbp]
\centering
\includegraphics[width=0.99\linewidth]{figures/articulos/pvm_wadhwa2013_fig2.pdf}
\caption[Diagrama original de magnificación basada en fase]{Diagrama original de PVM: (a) descomposición en escalas y orientaciones, (b) filtrado temporal de fase, (c) suavizado opcional, (d) modificación de fase y (e) reconstrucción. Las imágenes de amplitud y fase corresponden a coeficientes locales, no a mediciones directas de desplazamiento. Reproducida de la Figura~2 de Wadhwa et al., con recorte de márgenes y etiquetas originales; versión de autor en DSpace@MIT bajo \href{https://creativecommons.org/licenses/by-nc-sa/4.0/}{CC BY-NC-SA 4.0} \cite{wadhwa2013phase}.}
\label{fig:fase_pipeline}
\end{figure}''')

replace_figure('fig:piramides_riesz_componentes',r'''\begin{figure}[htbp]
\centering
\includegraphics[width=0.99\linewidth]{figures/articulos/riesz_wadhwa2014_fig2.pdf}
\caption[Representaciones originales de la pirámide de Riesz]{Representaciones de la pirámide de Riesz: (a) entrada circular, (b) canales real y de Riesz por escala, (c) subbanda, orientación y cuadratura, y (d) amplitud, orientación y fase. El amarillo identifica regiones de baja amplitud donde los ángulos no son fiables. Reproducida de la Figura~2 de Wadhwa et al., con recorte de márgenes y etiquetas originales; licencia \href{https://creativecommons.org/licenses/by-nc-sa/4.0/}{CC BY-NC-SA 4.0} indicada para la versión de autor en DSpace@MIT \cite{wadhwa2014riesz}.}
\label{fig:piramides_riesz_componentes}
\end{figure}''')

old=r'''Como muestra la Figura~\ref{fig:piramides_riesz_componentes}, las tres componentes describen un mismo nivel espacial, de manera que no representan tres escalas ni tres orientaciones independientes; además, conservarlas permite obtener una dirección dominante por posición sin almacenar un banco completo de ángulos.'''
new=r'''Como muestra el panel (b) de la Figura~\ref{fig:piramides_riesz_componentes}, cada fila corresponde a una escala y sus tres canales describen la misma subbanda mediante $I_s$, $R_{1,s}$ y $R_{2,s}$; los paneles (c) y (d) reorganizan esa información en términos de cuadratura, orientación, amplitud y fase. Por consiguiente, los tres canales de una fila no representan tres escalas independientes; además, conservarlos permite obtener una dirección dominante por posición sin almacenar un banco completo de ángulos.'''
assert old in s
s=s.replace(old,new)
old=r'''La Figura~\ref{fig:fase_pipeline} resume la arquitectura basada en fase, donde la rama de amplitud evita la amplificación directa de intensidades y se combina con la fase modificada para obtener los coeficientes de síntesis; no obstante, conservar las magnitudes de estos coeficientes no garantiza la conservación exacta de la energía de la imagen reconstruida.'''
new=r'''La Figura~\ref{fig:fase_pipeline} permite seguir la amplitud y la fase de una misma subbanda: el filtrado temporal actúa sobre la fase y la etapa opcional reduce su ruido mediante suavizado ponderado, mientras que la amplitud se conserva al formar los coeficientes modificados; posteriormente, estos se combinan durante la síntesis. Conservar las magnitudes de los coeficientes no garantiza por sí solo la conservación exacta de la energía de la imagen reconstruida.'''
assert old in s
s=s.replace(old,new)
p.write_text(s,encoding='utf-8-sig')

bib=ROOT/'TT_Overleaft/Bibliografia.bib'
b=bib.read_text(encoding='utf-8-sig')
for key,url in [('wu2012eulerian','https://hdl.handle.net/1721.1/86955'),
                ('wadhwa2013phase','https://hdl.handle.net/1721.1/86135'),
                ('wadhwa2014riesz','https://hdl.handle.net/1721.1/100016')]:
    start=b.index('{'+key+',')
    end=b.index('\n}',start)
    block=b[start:end]
    if 'url ' not in block and 'url=' not in block:
        block+='\n  url       = {'+url+'},'
        b=b[:start]+block+b[end:]
bib.write_text(b,encoding='utf-8-sig')
print('Tres figuras originales integradas; etiquetas conservadas y enlaces bibliográficos añadidos.')
