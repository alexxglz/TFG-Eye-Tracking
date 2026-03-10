clear all
close all

%% 
% BUSCAR TODOS LOS SUJETOS

archivos = dir('*_preproc.mat');

% Eliminar los de Y (nos quedamos solo con X)
archivos = archivos(~contains({archivos.name}, '_Y'));

nSujetos = length(archivos);

%% 
% INTERVALOS FIJOS DE LAS 9 IMÁGENES
% Intervalos temporales (en segundos reales del vídeo)
% que corresponden a la aparición de cada imagen experimental.
% Cada fila es: [inicio fin]

intervalos = [
    13*60+33   13*60+39;
    13*60+41   13*60+47;
    13*60+49   13*60+55;
    13*60+58   14*60+4;
    14*60+6    14*60+13;
    14*60+15   14*60+21;
    14*60+23   14*60+29;
    14*60+32   14*60+38;
    14*60+41   14*60+47;
];

nombresImagen = {
    'Galaxia'
    'Ruido_vertical'
    'Bosque'
    'Estrella'
    'Playa'
    'Nieve'
    'Pantano'
    'Fractal'
    'Ruido_horizontal'
};

%%
% INICIALIZAR TABLA GLOBAL
% Cada vector almacenará una métrica por cada
% combinación Sujeto × Imagen

Sujetos      = {};
Imagenes     = {};
Dispersion   = [];
Radio        = [];
Entropia     = [];
Area         = [];
Anisotropia  = [];
Centralidad  = [];
PathLength   = [];
Velocidad    = [];
CambiosDir   = [];
Compacidad   = [];
Gini         = [];
SkewX        = [];
SkewY        = [];
NumSacadas   = [];
FreqSacadas  = [];

video = VideoReader('expto_combinadoV4.mp4');

%% ============================================================
% BUCLE POR SUJETOS
% =============================================================

for s = 1:nSujetos
    
    nombreX = archivos(s).name;
    nombreY = strrep(nombreX, '_preproc.mat', '_preproc_Y.mat');
    
    disp(['Procesando sujeto: ', nombreX])
    
    load(nombreX)   % posicion_x, t
    load(nombreY)   % posicion_y
    
    % Conversión del tiempo a segundos reales
    t_s = t * 1e-5;
    
    %%
    % BUCLE POR IMÁGENES
    
    for k = 1:9
        
        t_ini = intervalos(k,1);
        t_fin = intervalos(k,2);
        
        % Índices del eye-tracker que caen dentro
        % de esa ventana temporal
        idx = find(t_s >= t_ini & t_s < t_fin);
        
        if isempty(idx)
            continue
        end
        
        x = posicion_x(idx);
        y = posicion_y(idx);
        
        %% 
        % MAPA DE CALOR
        
        video.CurrentTime = mean([t_ini t_fin]);
        frame = readFrame(video);
        [frameHeight, frameWidth, ~] = size(frame);
        
        x_pix = x * frameWidth;
        y_pix = y * frameHeight;
        
        numPuntos = 150;
        
        [Xgrid,Ygrid] = meshgrid( ...
            linspace(0, frameWidth, numPuntos), ...
            linspace(0, frameHeight, numPuntos));
        
        density = ksdensity([x_pix(:), y_pix(:)], [Xgrid(:), Ygrid(:)]);
        density = reshape(density, size(Xgrid));
        density = density / max(density(:));
        
        %% 
        % MÉTRICAS
        
        % --- DISPERSIÓN ---
        % Variabilidad global de la nube de puntos
        var_x = var(x);
        var_y = var(y);
        dispersion_total = var_x + var_y;
        
         % --- RADIO MEDIO ---
        % Distancia media al centroide
        cx = mean(x);
        cy = mean(y);
        radio_medio = mean( sqrt((x-cx).^2 + (y-cy).^2) );
        
        % --- ENTROPÍA ---
        % Medida de distribución espacial
        P = density(:);
        P = P / sum(P);
        P(P==0) = [];
        entropia_val = -sum(P .* log(P));

        % --- ÁREA ACTIVADA ---
        % Número de celdas con densidad alta
        umbral = 0.5 * max(density(:));
        area_val = sum(density(:) > umbral);
        
        % --- ANISOTROPÍA ---
        % Direccionalidad del patrón de exploración
        C = cov(x,y);
        eigval = eig(C);
        anisotropia_val = max(eigval) / min(eigval);
        
        % --- CENTRALIDAD ---
        % Proporción de muestras cercanas al centro
        dist_centro = sqrt((x-0.5).^2 + (y-0.5).^2);
        centralidad_val = sum(dist_centro < 0.1) / length(dist_centro);

        % --- PATH LENGTH ---
        % Longitud total recorrida por la mirada
        dx = diff(x);
        dy = diff(y);
        path_length = sum(sqrt(dx.^2 + dy.^2));
        
        % --- VELOCIDAD MEDIA ---
        % Movimiento medio por unidad de tiempo
        dt = mean(diff(t_s(idx)));
        velocidad = mean(sqrt(dx.^2 + dy.^2)) / dt;

        % --- SACADAS (detección por velocidad) ---        
        % Velocidad instantánea
        vel_inst = sqrt(dx.^2 + dy.^2) / dt;
        
        % Umbral (percentil 85)
        umbral_sacada = prctile(vel_inst, 85);
        
        % Máscara booleana
        mask_sacadas = vel_inst > umbral_sacada;
        mask_sacadas = mask_sacadas(:);
        
        % Detectar inicio de eventos (transiciones 0→1)
        % Si se tiene, por ejemplo, 0 0 0 1 1 1 0 1 1, el
        % diff sería 0 0 1 0 0 -1 1 0. Donde aparece un 1
        % el diff significa una transición 0-->, es decir,
        % un inicio de sacada.
        cambios_sac = [true; diff(mask_sacadas)==1];
        inicio_sacadas = find(mask_sacadas & cambios_sac);
        
        num_sacadas = length(inicio_sacadas);
        
        % Duración del intervalo
        duracion = t_fin - t_ini;
        
        freq_sacadas = num_sacadas / duracion;  % sacadas por segundo
        
        % --- CAMBIOS DE DIRECCIÓN ---
        % Número de cambios bruscos en la trayectoria
        angulo = atan2(dy, dx);
        cambios_direccion = sum(abs(diff(angulo)) > pi/4);
        
        % --- COMPACIDAD ---
        % Desviación estándar de distancias al centroide
        distancias = sqrt((x-cx).^2 + (y-cy).^2);
        compacidad = std(distancias);
        
        % --- GINI ESPACIAL ---
        % Desigualdad en distribución del heatmap
        P_sorted = sort(P);
        nP = length(P_sorted);
        gini_val = (2*sum((1:nP)'.*P_sorted) / (nP*sum(P_sorted))) - (nP+1)/nP;
        
        % --- ASIMETRÍA ---
        skew_x_val = skewness(x);
        skew_y_val = skewness(y);
        
        %%
        % GUARDAR EN TABLA GLOBAL

        
        Sujetos{end+1,1}     = nombreX;
        Imagenes{end+1,1}    = nombresImagen{k};
        Dispersion(end+1,1)  = dispersion_total;
        Radio(end+1,1)       = radio_medio;
        Entropia(end+1,1)    = entropia_val;
        Area(end+1,1)        = area_val;
        Anisotropia(end+1,1) = anisotropia_val;
        Centralidad(end+1,1) = centralidad_val;
        PathLength(end+1,1)  = path_length;
        Velocidad(end+1,1)   = velocidad;
        CambiosDir(end+1,1)  = cambios_direccion;
        Compacidad(end+1,1)  = compacidad;
        Gini(end+1,1)        = gini_val;
        SkewX(end+1,1)       = skew_x_val;
        SkewY(end+1,1)       = skew_y_val;
        NumSacadas(end+1,1)  = num_sacadas;
        FreqSacadas(end+1,1) = freq_sacadas;
        
    end
end

%%
% CREAR TABLA FINAL

tabla_global = table( ...
    Sujetos, ...
    Imagenes, ...
    Dispersion, ...
    Radio, ...
    Entropia, ...
    Area, ...
    Anisotropia, ...
    Centralidad, ...
    PathLength, ...
    Velocidad, ...
    CambiosDir, ...
    Compacidad, ...
    Gini, ...
    SkewX, ...
    SkewY, ...
    NumSacadas, ...
    FreqSacadas);

writetable(tabla_global,'RESULTADOS_GLOBALES_TODOS_LOS_SUJETOS.xlsx');
