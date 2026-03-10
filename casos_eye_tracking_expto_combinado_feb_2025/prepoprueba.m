function preprocesa_datos_eye_tracking_expto_combinado_Y(nombre_fichero)

% Preprocesado de la señal vertical de eye-tracking
% Mismo pipeline que el usado para X pero adaptado a calibraciones
% verticales (arriba / abajo).


%% Cargamos señal de referencia
load expto_combinado_caso002.mat

ind=find((time_t-time_t(1))<=98500290);
posicion_y=posicion_y(ind);

t=time_t-time_t(1);
t2=0:1110:98500290;

posicion_y2 = interp1(t(ind), posicion_y, t2);
posicion_y2_referencia=posicion_y2-mean(posicion_y2(1:end-1));
posicion_y2_referencia=posicion_y2_referencia(1:end-1);


%% Cargamos fichero del sujeto
load(nombre_fichero)


%% 1- Recorte temporal
ind=find((time_t-time_t(1))<=98500290);
posicion_y=posicion_y(ind);


%% 2- Remuestreo
t=time_t-time_t(1);
t2=0:1110:98500290;

posicion_y2 = interp1(t(ind), posicion_y, t2);
posicion_y2 = posicion_y2(1:end-1);

t2=t2(1:end-1);


%% 3- Centrado
posicion_y2=posicion_y2-mean(posicion_y2(1:end-1));


%% 4- Alineamiento temporal
[r,desplazamiento] = xcorr(posicion_y2(62000:67000),posicion_y2_referencia(62000:67000));

ind_max=find(r==max(r));
ind_max=ind_max(1);

mi_desplazamiento=desplazamiento(ind_max);

posicion_y2_nueva=wshift(1,posicion_y2,mi_desplazamiento);

if(mi_desplazamiento<0)
    posicion_y2_nueva(1:abs(mi_desplazamiento))=0;
elseif(mi_desplazamiento>0)
    posicion_y2_nueva(end-mi_desplazamiento+1:end)=0;
end


%% 5- Escalado usando calibraciones verticales

% Centro
valor_medio_central=median(posicion_y2_nueva([1300:1800,2450:2850]));
posicion_y2_nueva=posicion_y2_nueva-valor_medio_central;


% Calibración inferior
valor_medio_abajo=median(posicion_y2_nueva(3200:4000));

ind=find(posicion_y2_nueva<0);
posicion_y2_nueva(ind)=posicion_y2_nueva(ind)*0.4/abs(valor_medio_abajo);


% Calibración superior
valor_medio_arriba=median(posicion_y2_nueva(4200:5000));

ind=find(posicion_y2_nueva>0);
posicion_y2_nueva(ind)=posicion_y2_nueva(ind)*0.4/abs(valor_medio_arriba);


% Saturación
ind=find(posicion_y2_nueva<-0.5);
posicion_y2_nueva(ind)=-0.5;

ind=find(posicion_y2_nueva>0.5);
posicion_y2_nueva(ind)=0.5;


% Pasar a rango [0,1]
posicion_y2_nueva=0.5+posicion_y2_nueva;


% Comprobación de calibraciones
valor_medio_central=median(posicion_y2_nueva([1300:1800,2450:2850]));
valor_medio_abajo=median(posicion_y2_nueva(3200:4000));
valor_medio_arriba=median(posicion_y2_nueva(4200:5000));


%% 6- Protección bordes
posicion_y2_nueva(1:200)=0;
posicion_y2_nueva(end-200+1:end)=0;


%% 7- Guardar
nombre_fichero2=strcat(nombre_fichero(1:end-4),'_preproc_Y.mat');

posicion_y=posicion_y2_nueva;
t=t2;

save(nombre_fichero2,'posicion_y','t');


%% 8- Crear imagen

imagen=zeros(299,299);

imagen(1:length(posicion_y))=65535*posicion_y;

imagen=uint16(imagen');

nombre_fichero2=strcat(nombre_fichero(1:end-4),'_Y_299x299.tiff');

imwrite(imagen,nombre_fichero2);

end