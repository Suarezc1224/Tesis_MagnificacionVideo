function [d,contraste] = perfilJin(p)
% Una fila por cuadro. Proyección firmada de la traslación del perfil.
    m = mean(p,1)';
    contraste = max(m)-min(m);
    B = [ones(size(m)),m-mean(m)];
    g = gradient(m);
    g = g-B*(pinv(B)*g);
    d = -(p-m')*g/max(g'*g,eps);
end
