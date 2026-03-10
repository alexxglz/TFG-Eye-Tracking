clear all
close all

%% 
% --- Tablas con métricas y edades ---
tabla_global = readtable('RESULTADOS_GLOBALES_TODOS_LOS_SUJETOS.xlsx');
tabla_edades = readtable('Eyetracking_anon_feb2025.xlsx');

% Extraer solo 'casoXXX' del nombre del archivo
% Ejemplo:
%   expto_combinado_caso023_preproc.mat
% → caso023
% Esto es necesario para poder hacer el cruce correcto
% entre ambas tablas.
Sujetos_limpio = erase(tabla_global.Sujetos, 'expto_combinado_');
Sujetos_limpio = erase(Sujetos_limpio, '_preproc.mat');

tabla_global.SujetoID = Sujetos_limpio;

%%
% --- Union de ambas tablas ---
tabla_completa = outerjoin(tabla_global, tabla_edades, ...
    'LeftKeys','SujetoID', ...
    'RightKeys','NOMBRE2', ...
    'MergeKeys',true);
tabla_completa = tabla_completa(~cellfun(@isempty, tabla_completa.Imagenes), :);

%%
% --- Obtener nombres únicos de las imágenes ---
nombresImagen = unique(tabla_completa.Imagenes);

% Lista de métricas calculadas previamente en el script global
metricas = {'Dispersion','Compacidad','Area','Anisotropia','Centralidad', ...
            'Entropia','Gini', ...
            'PathLength','Velocidad','CambiosDir','NumSacadas','FreqSacadas', ...
            'SkewX','SkewY'};

%%
%  BUCLE PRINCIPAL: MÉTRICAS × IMÁGENES

for m = 1:length(metricas)
    
    nombreMetrica = metricas{m};
    
    figure
    % Título global de la figura
    sgtitle(['Relación Edad - ', nombreMetrica])
    
    for k = 1:length(nombresImagen)
        
        nombreImagen = nombresImagen{k};
        % Índices correspondientes a la imagen
        idx_img = strcmp(tabla_completa.Imagenes, nombreImagen);
        
        % Extraer edad y valores de la métrica
        x = tabla_completa.EDAD(idx_img);
        y = tabla_completa.(nombreMetrica)(idx_img);
        
        subplot(3,3,k)
        
        % SCATTER PLOT
        scatter(x,y,50,'filled')
        lsline                  % recta de regresión lineal
        
        % CÁLCULO DE CORRELACIÓN   
        % r = coeficiente de correlación de Pearson
        % p = valor p asociado (significancia estadística)
        [r,p] = corr(x,y,'Rows','complete');
        
        title({nombreImagen; ...
              ['r=', num2str(r,2), ...
               '  p=', num2str(p,2)]})
        
        xlabel('Edad')
        ylabel(nombreMetrica)
        grid on
        
    end
end

% %% 
% %  MAPAS DE CALOR (KS DENSITY)
% 
% % Elegir un sujeto para visualizar
% % Número real del sujeto
% numSujeto = 8;
% 
% sujetoEjemplo = sprintf('caso%03d', numSujeto);
% 
% if ~any(strcmp(tabla_global.SujetoID, sujetoEjemplo))
%     error(['El sujeto ', sujetoEjemplo, ' no existe en los datos.']);
% end
% 
% % Construir nombre de archivos preprocesados
% nombreX = ['expto_combinado_', sujetoEjemplo, '_preproc.mat'];
% nombreY = ['expto_combinado_', sujetoEjemplo, '_preproc_Y.mat'];
% 
% load(nombreX)   % carga posicion_x y t
% load(nombreY)   % carga posicion_y
% 
% t_s = t * 1e-5; % convertir tiempo a segundos
% 
% % Intervalos de las 9 imágenes (segundos reales del vídeo)
% intervalos = [
%     13*60+33   13*60+39;
%     13*60+41   13*60+47;
%     13*60+49   13*60+55;
%     13*60+58   14*60+4;
%     14*60+6    14*60+13;
%     14*60+15   14*60+21;
%     14*60+23   14*60+29;
%     14*60+32   14*60+38;
%     14*60+41   14*60+47;
% ];
% 
% video = VideoReader('expto_combinadoV4.mp4');
% 
% figure
% sgtitle(['Mapas de calor - ', sujetoEjemplo])
% 
% for k = 1:9
% 
%     t_ini = intervalos(k,1);
%     t_fin = intervalos(k,2);
% 
%     % Índices temporales de esa imagen
%     idx = find(t_s >= t_ini & t_s < t_fin);
% 
%     if isempty(idx)
%         continue
%     end
% 
%     x = posicion_x(idx);
%     y = posicion_y(idx);
% 
%     % Obtener frame central de esa imagen
%     video.CurrentTime = mean([t_ini t_fin]);
%     frame = readFrame(video);
%     [frameHeight, frameWidth, ~] = size(frame);
% 
%     % Escalar coordenadas a píxeles
%     x_pix = x * frameWidth;
%     y_pix = y * frameHeight;
% 
%     % Crear cuadrícula
%     numPuntos = 150;
%     [Xgrid,Ygrid] = meshgrid( ...
%         linspace(0, frameWidth, numPuntos), ...
%         linspace(0, frameHeight, numPuntos));
% 
%     % Estimación de densidad 2D
%     density = ksdensity([x_pix(:), y_pix(:)], ...
%                         [Xgrid(:), Ygrid(:)]);
% 
%     density = reshape(density, size(Xgrid));
%     density = density / max(density(:)); % normalizar
% 
%     subplot(3,3,k)
% 
%     imshow(frame)
%     hold on
% 
%     h = imagesc([0 frameWidth], [0 frameHeight], density);
%     set(h,'AlphaData',0.6*density)
% 
%     colormap(jet)
% 
%     title(nombresImagen{k})
%     hold off
% 
% end