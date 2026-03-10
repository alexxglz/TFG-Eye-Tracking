clear all
close all

%% 
%  CREAR CARPETA RESULTADOS (SI NO EXISTE)


carpetaResultados = 'Resultados';

if ~exist(carpetaResultados,'dir')
    mkdir(carpetaResultados);
end

%% 
%  CARGAR TABLAS


tabla_global = readtable('RESULTADOS_GLOBALES_TODOS_LOS_SUJETOS.xlsx');
tabla_edades = readtable('Eyetracking_anon_feb2025.xlsx');

% Limpiar nombre de sujeto
Sujetos_limpio = erase(tabla_global.Sujetos, 'expto_combinado_');
Sujetos_limpio = erase(Sujetos_limpio, '_preproc.mat');
tabla_global.SujetoID = Sujetos_limpio;

%%
%  UNIÓN TABLAS

tabla_completa = outerjoin(tabla_global, tabla_edades, ...
    'LeftKeys','SujetoID', ...
    'RightKeys','NOMBRE2', ...
    'MergeKeys',true);

tabla_completa = tabla_completa(~cellfun(@isempty, tabla_completa.Imagenes), :);

%% 
%  DEFINIR IMÁGENES Y MÉTRICAS

nombresImagen = unique(tabla_completa.Imagenes);

metricas = {'Dispersion','Compacidad','Area','Anisotropia','Centralidad', ...
            'Entropia','Gini', ...
            'PathLength','Velocidad','CambiosDir','NumSacadas','FreqSacadas', ...
            'SkewX','SkewY'};

%% 
%  DEFINIR GRUPOS DE EDAD
% 

grupoEdad = discretize(tabla_completa.EDAD,[18 30 46 80]);
grupoEdad = categorical(grupoEdad,1:3,{'Joven','Adulto','Mayor'});

%% 
%  BUCLE PRINCIPAL

for m = 1:length(metricas)
    
    nombreMetrica = metricas{m};
    
    for k = 1:length(nombresImagen)
        
        nombreImagen = nombresImagen{k};
        idx_img = strcmp(tabla_completa.Imagenes, nombreImagen);
        
        x = tabla_completa.EDAD(idx_img);
        y = tabla_completa.(nombreMetrica)(idx_img);
        grupo_local = grupoEdad(idx_img);
        
        if isempty(y)
            continue
        end
        
        fig = figure('Position',[300 300 900 400]);
        
        % SCATTER

        subplot(1,2,1)
        scatter(x,y,60,'filled')
        hold on
        lsline
        
        [r,p] = corr(x,y,'Rows','complete');
        
        title({['Scatter - ', nombreImagen]; ...
               ['r = ', num2str(r,3), ...
                '   p = ', num2str(p,3)]})
        
        xlabel('Edad')
        ylabel(nombreMetrica)
        grid on
        
        % BOXPLOT

        subplot(1,2,2)
        boxplot(y, grupo_local)
        
        title(['Boxplot - ', nombreImagen])
        xlabel('Grupo edad')
        ylabel(nombreMetrica)
        grid on
        
        % TÍTULO GLOBAL

        sgtitle([nombreMetrica,'  |  ',nombreImagen], ...
            'FontSize',14,'FontWeight','bold')
        
        % GUARDAR PNG

        nombreArchivo = [nombreMetrica,'_',nombreImagen,'.png'];
        saveas(fig, fullfile(carpetaResultados,nombreArchivo));
        
        close(fig)
        
    end
end