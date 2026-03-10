function preprocesa_varios_casos_eye_tracking

% Usamos esta funcion para preprocesar varios casos a la vez, llamando a la
% funcion preprocesa_datos_eye_tracking_expto_combinado

% Excluyo los casos 008 y 029, para los que no funciona. 
casos_a_procesar=[55 56 57 58 59 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77];

for i=1:length(casos_a_procesar)
    num_caso=casos_a_procesar(i);
    
    if(num_caso<10)
        nombre_fichero=strcat('datos/expto_combinado_caso00',num2str(num_caso),'.mat');
    else
        nombre_fichero=strcat('datos/expto_combinado_caso0',num2str(num_caso),'.mat');
    end
        
    
    preprocesa_datos_eye_tracking_expto_combinado(nombre_fichero);
    
end