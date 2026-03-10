clear all
close all

%--------------------------------------------------------------------------
% SCRIPT DE VISUALIZACIÓN Y VALIDACIÓN TEMPORAL
%
% Este script:
%   1) Carga los datos preprocesados (X e Y).
%   2) Extrae el tramo correspondiente a la secuencia de imágenes.
%   3) Calcula la distancia de la mirada al centro de la pantalla.
%   4) Detecta automáticamente fijaciones centrales.
%   5) Representa gráficamente la evolución temporal.
%   6) Superpone la posición de la mirada sobre el vídeo original.
%
% Objetivo principal:
%   Verificar sincronización entre eye-tracker y vídeo y comprobar
%   comportamiento de fijación durante el experimento.
%--------------------------------------------------------------------------


%% CARGA DE DATOS
% Se cargan las señales X e Y ya remuestreadas, alineadas y normalizadas.
% Ambas señales están en el rango [0,1].

load('expto_combinado_caso076_preproc.mat');      % Contiene posicion_x y t
load('expto_combinado_caso076_preproc_Y.mat');    % Contiene posicion_y

% t está en unidades de 10^-5 segundos.


%% DEFINICIÓN DEL TRAMO DE IMÁGENES
% Se selecciona únicamente el intervalo del experimento donde
% aparecen las imágenes visuales (entre 13:33 y 14:47 del vídeo).

t_start = ((4*60)+33) * 10^5;   % Conversión a unidades del registro
t_stop  = ((5*60)+47) * 10^5;

% Se buscan los índices más cercanos en el vector temporal
[~, a] = min(abs(t - t_start));
[~, b] = min(abs(t - t_stop));

% Se extrae el segmento correspondiente
x_seg = posicion_x(a:b);
y_seg = posicion_y(a:b);
t_seg = t(a:b);


%% CÁLCULO DE DISTANCIA AL CENTRO
% El centro de la pantalla corresponde a (0.5, 0.5).
% Se calcula la distancia euclídea de cada muestra al centro.

dist = sqrt((x_seg - 0.5).^2 + (y_seg - 0.5).^2);

% Se aplica un suavizado mediante media móvil
% 18 muestras ≈ 18 * 0.0111 s ≈ 0.2 s
ventana = 18;
dist_suav = movmean(dist, ventana);


%% DETECCIÓN DE FIJACIONES CENTRALES
% Se detectan periodos donde la mirada está suficientemente cerca
% del centro mediante un umbral en la distancia.

umbral = 0.08;

indices_centro = find(dist_suav < umbral);

tiempo_fijaciones = [];

if ~isempty(indices_centro)

    % Se fuerza orientación en columna
    indices_centro = indices_centro(:);

    % Se detectan cambios de bloque (separación >1 muestra)
    cambios = [true; diff(indices_centro) > 1];

    % Se toman solo los inicios de cada bloque continuo
    inicio_bloques = indices_centro(cambios);

    % Se convierten a tiempo real
    tiempo_fijaciones = t_seg(inicio_bloques);
end


%% MOSTRAR RESULTADOS TEMPORALES
% Conversión del tiempo a segundos reales
tiempo_segundos = tiempo_fijaciones * 1e-5;

disp('Tiempos donde la mirada se centra (s):')
disp(tiempo_segundos)


%% REPRESENTACIÓN GRÁFICA
figure(1)

% Subgráfico 1: distancia al centro
subplot(2,1,1)
plot(t_seg*1e-5, dist_suav)
xlabel('Tiempo (s)')
ylabel('Distancia al centro')
title('Distancia al centro vs tiempo')
grid on

% Subgráfico 2: evolución de X e Y
subplot(2,1,2)
plot(t_seg*1e-5, x_seg, 'r')
hold on
plot(t_seg*1e-5, y_seg, 'b')
yline(0.5,'k--')  % línea que indica el centro vertical
xlabel('Tiempo (s)')
ylabel('Posición normalizada')
legend('X','Y')
grid on


%% VISUALIZACIÓN SOBRE EL VÍDEO ORIGINAL
% Se abre el vídeo del experimento.
video = VideoReader('expto_combinadoV4.mp4');

% Se fija el instante inicial del tramo de imágenes
inicio_imagenes = 4*60 + 33;  % En segundos reales del vídeo

% Se posiciona el vídeo en ese instante
video.CurrentTime = inicio_imagenes;

% Conversión del tiempo del eye-tracker a segundos
t_seg_s = t_seg * 1e-5;

% Se guarda el tiempo inicial del tramo
t0 = t_seg_s(1);

figure(2)

% Se reproduce únicamente hasta el final del tramo
while hasFrame(video) && video.CurrentTime <= (14*60+47)

    % Leer siguiente frame
    frame = readFrame(video);
    
    % Tiempo actual del vídeo (en segundos)
    tiempo_actual = video.CurrentTime;

    % Se calcula el tiempo relativo dentro del tramo de imágenes
    tiempo_relativo = tiempo_actual - inicio_imagenes;

    % Se busca la muestra del eye-tracker más cercana en el tiempo
    [~, idx] = min(abs((t_seg_s - t0) - tiempo_relativo));

    % Conversión de coordenadas normalizadas [0,1]
    % a píxeles reales del frame
    x_pix = x_seg(idx) * size(frame,2);
    y_pix = y_seg(idx) * size(frame,1);

    % Mostrar frame
    imshow(frame)
    hold on
    
    % Dibujar punto rojo indicando posición de la mirada
    plot(x_pix, y_pix, 'ro', 'MarkerSize',10,'LineWidth',2)
    
    hold off
    drawnow
end
