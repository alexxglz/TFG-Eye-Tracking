function preprocesa_datos_eye_tracking_expto_combinado_Y(nombre_fichero)

%--------------------------------------------------------------------------
% PREPROCESADO DE LA COORDENADA VERTICAL (Y) DEL EYE-TRACKER
%
% Esta función aplica una serie de pasos de preprocesado a la señal
% vertical de posición de la pupila registrada durante el experimento.
%
% Objetivos del preprocesado:
%   1) Igualar la duración temporal de todas las adquisiciones.
%   2) Forzar una tasa de muestreo uniforme.
%   3) Centrar la señal eliminando offset global.
%   4) Alinear temporalmente con una señal de referencia.
%   5) Normalizar la amplitud de forma robusta (0–1).
%   6) Guardar los datos listos para análisis posterior.
%
% El resultado final es una señal vertical normalizada y sincronizada,
% comparable entre sujetos.
%--------------------------------------------------------------------------


%% CARGAMOS SEÑAL DE REFERENCIA
% Se carga un caso concreto que se toma como referencia temporal.
% Esta señal se usará para estimar el desfase temporal mediante correlación.

load expto_combinado_caso002.mat

% Se seleccionan únicamente las muestras dentro de la duración estándar
% del experimento (98500290 unidades de tiempo) para que todas las señales 
% tengan la misma duración.
ind = find((time_t - time_t(1)) <= 98500290);

% Se recorta la señal vertical original, se redefine el tiempo para que 
% empiece en 0
posicion_y = posicion_y(ind);
t = time_t - time_t(1);

% Se define un nuevo vector temporal uniforme.
% 1110 unidades corresponden a ~11.1 ms (tasa de muestreo del eye-tracker).
t2 = 0:1110:98500290;

% Se interpola la señal, se elimina el offset y se elimina la última
% muestra,
posicion_y2 = interp1(t(ind), posicion_y, t2);
posicion_y2_ref = posicion_y2 - mean(posicion_y2(1:end-1));
posicion_y2_ref = posicion_y2_ref(1:end-1);


%% CARGAMOS DATOS DEL SUJETO
% Se carga el archivo correspondiente al sujeto actual.
load(nombre_fichero)

%% RECORTE TEMPORAL
% Se repite el mismo recorte temporal que en la señal de referencia.

ind = find((time_t - time_t(1)) <= 98500290);
posicion_y = posicion_y(ind);

%% REMUESTREO UNIFORME (como en la de referencia)

t = time_t - time_t(1);
t2 = 0:1110:98500290;
posicion_y2 = interp1(t(ind), posicion_y, t2);
posicion_y2 = posicion_y2(1:end-1);
t2 = t2(1:end-1);

%% CENTRADO GLOBAL
% Se elimina el valor medio global de la señal para corregir posibles 
% offsets debidos al eye-tracker.

posicion_y2 = posicion_y2 - mean(posicion_y2(1:end-1));

%% ALINEAMIENTO TEMPORAL
% Se calcula la correlación cruzada entre la señal del sujeto y la señal
% de referencia. Solo se usa una ventana concreta (62000:67000),
% correspondiente a una zona aproximadamente sinusoidal del experimento.

[r, desplazamiento] = xcorr( ...
    posicion_y2(62000:67000), ...
    posicion_y2_ref(62000:67000));

% Se identifica el máximo de correlación.
% El desplazamiento asociado indica el desfase temporal óptimo.
ind_max = find(r == max(r));
ind_max = ind_max(1);

mi_desplazamiento = desplazamiento(ind_max);

% Se aplica el desplazamiento usando wshift (desplazamiento circular).
posicion_y2_nueva = wshift(1, posicion_y2, mi_desplazamiento);

% Tras el desplazamiento circular, se anulan con 0 las muestras
% introducidas artificialmente en los extremos.
if (mi_desplazamiento < 0)
    posicion_y2_nueva(1:abs(mi_desplazamiento)) = 0;
elseif (mi_desplazamiento > 0)
    posicion_y2_nueva(end-mi_desplazamiento+1:end) = 0;
end

%% ESCALADO
% En lugar de usar ventanas específicas arriba/abajo (como en X),
% se emplea una normalización robusta basada en percentiles

% Primero se elimina el offset usando una zona de calibración central.
valor_medio_central = median( ...
    posicion_y2_nueva([1300:1800, 2450:2850]), 'omitnan');

posicion_y2_nueva = posicion_y2_nueva - valor_medio_central;

% Se calculan percentiles 5 y 95.
% Esto evita que valores extremos distorsionen la escala.
p5  = prctile(posicion_y2_nueva, 5);
p95 = prctile(posicion_y2_nueva, 95);

% Se normaliza la señal al rango [0,1].
posicion_y2_nueva = (posicion_y2_nueva - p5) / (p95 - p5);

% Se limita explícitamente al rango válido.
posicion_y2_nueva(posicion_y2_nueva < 0) = 0;
posicion_y2_nueva(posicion_y2_nueva > 1) = 1;

%% PROTECCIÓN DE BORDES
% Se fuerzan a 0 las primeras y últimas 200 muestras.

posicion_y2_nueva(1:200) = 0;
posicion_y2_nueva(end-200+1:end) = 0;
%% GUARDADO
% Se guarda la señal procesada en un nuevo archivo .mat.

nombre_fichero2 = strcat( ...
    nombre_fichero(1:end-4), '_preproc_Y.mat');

posicion_y = posicion_y2_nueva;
t = t2;

save(nombre_fichero2, 'posicion_y', 't');


end
