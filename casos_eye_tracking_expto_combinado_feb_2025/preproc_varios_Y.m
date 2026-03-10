clear
clc

% ============================================================
% BUSCAR TODOS LOS ARCHIVOS .mat ORIGINALES
% ============================================================

archivos = dir('*.mat');

% Eliminar archivos que ya estén preprocesados
archivos = archivos(~contains({archivos.name}, '_preproc'));
archivos = archivos(~contains({archivos.name}, '_preproc_Y'));

nArchivos = length(archivos);

disp(['Se han encontrado ', num2str(nArchivos), ' archivos para procesar.'])

% ============================================================
% APLICAR PREPROCESADO Y A CADA ARCHIVO
% ============================================================

for i = 1:nArchivos
    
    nombre = archivos(i).name;
    
    disp(['Procesando: ', nombre])
    
    try
        preprocesa_datos_eye_tracking_expto_combinado_Y(nombre);
        disp('   ✔ Correcto')
    catch ME
        disp('   ✖ Error en este archivo')
        disp(ME.message)
    end
    
end

disp('----------------------------------------')
disp('Preprocesado terminado para todos los sujetos.')
