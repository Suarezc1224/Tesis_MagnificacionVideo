function [nombres,internas] = vmmNombresEtapas()
% Categorías exclusivas del reloj de pared. El orden define las columnas.
    internas = {'Descomposicion','FaseAmplitud','FiltradoTemporal', ...
        'Suavizado','Amplificacion','Complemento','Reconstruccion'};
    nombres = [{'Lectura'},internas,{'Escritura','Otros'}];
end
