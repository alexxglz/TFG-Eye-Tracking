function preprocesa_datos_eye_tracking_expto_combinado(nombre_fichero)

% En esta funcion vamos a hacer varias cosas para mejorar la señal de
% eye-tracking procedente del experimento combinado (solamente
% consideraremos la señal horizontal, que parece ser la mas informativa y
% menos propensa a espúreos y pestañeos)

% 1- Nos quedamos solamente con las muestras anteriores al instante
% 985.00290 segundos. Esto lo hacemos porque no todas las adquisiciones
% tienen la misma longitud en muestras ni en tiempo capturado. La cifra
% empleada es un múltiplo del periodo de muestreo nominal, y practicamente
% todas las adquisiciones cumplen con ese requisito
%
% 2- Remuestreamos con un periodo de muestreo de 1110e-5 segundos. Esto lo
% hacemos porque el muestreo no es completamente uniforme. Asi nos
% garantizamos que todas las señales tengan la misma longitud (88740
% muestras)
%
% 3- Restamos a la señal su valor medio, para que quede centrada en 0. Esto
% lo hacemos porque no siempre esta bien centrada
%
% 4- Buscamos y aplicamos un desplazamiento longitudinal en la señal para
% que encaje bien con una señal que consideramos de referencia. Esto lo
% hacemos porque algunas señales parecen estar desplazadas una cantidad 
% apreciable (unas 180 muestras), que corresponde aproximadamente a 2 segundos. El
% desplazamiento lo buscamos maximizando la correlacion con la señal de
% referencia en la zona en la que la señal es aproximadamente sinusoidal. 
% Esto provocará que haya que rellenar la señal con ceros al
% principio o al final, lo que deberá ser tenido en cuenta después
%
% 5- Escalamos la señal para que en la zona de calibración del principio la
% señal promedio alcance un valor normalizado de 0.5 (entre 0 y 1) en la 
% calibracion central, de 0.1 (entre 0 y 1)
% en la calibración izquierda y un valor normalizado de 0.9 (entre 0 y 1)
% en la calibración derecha. Aprovechamos también para recolocar la señal
% entre 0 y 1
%
% 6- Ponemos 200 muestras a 0 al principio y al final, para protegernos de
% posibles desplazamientos por el motivo indicado en el punto 4



%% Cargamos la señal de referencia para el punto 4 del procesamiento. Lo hacemos aqui para que no se pisen las variables despues
load datos/expto_combinado_caso002.mat
ind=find((time_t-time_t(1))<=98500290);
posicion_x=posicion_x(ind);
t=time_t-time_t(1);
t2=0:1110:98500290;
posicion_x2 = interp1(t(ind), posicion_x, t2);
posicion_x2_referencia=posicion_x2-mean(posicion_x2(1:end-1));
posicion_x2_referencia=posicion_x2_referencia(1:end-1);


%% Cargamos el fichero con los datos
load(nombre_fichero)


%% 1- Recortamos la señal, eliminando muestras posteriores al instante 985.00290 segundos
ind=find((time_t-time_t(1))<=98500290);
posicion_x=posicion_x(ind);


%% 2- Remuestreamos con un periodo de muestreo de 1110e-5 segundos. Quitamos tambien la ultima muestra
t=time_t-time_t(1);
t2=0:1110:98500290;
posicion_x2 = interp1(t(ind), posicion_x, t2);
posicion_x2 = posicion_x2(1:end-1);
t2=t2(1:end-1);


%% 3- Restamos a la señal su valor medio
posicion_x2=posicion_x2-mean(posicion_x2(1:end-1));
%figure;
%plot(posicion_x2);
%pause;


%% 4- Buscamos y aplicamos un desplazamiento longitudinal para que la señal encaje bien con una de referencia
[r,desplazamiento] = xcorr(posicion_x2(62000:67000),posicion_x2_referencia(62000:67000));   % 62000:67000 es la zona sinusoidal
ind_max=find(r==max(r));
ind_max=ind_max(1);
mi_desplazamiento=desplazamiento(ind_max)

posicion_x2_nueva=wshift(1,posicion_x2,mi_desplazamiento);
if(desplazamiento<0)
    posicion_x2_nueva(1:abs(mi_desplazamiento))=0;
elseif(desplazamiento>0)
    posicion_x2_nueva(end-mi_desplazamiento+1:end)=0;
end


%% 5- Escalamos la señal

% Zona de calibracion central: 1300:1800,2450:2850
valor_medio_central=median(posicion_x2_nueva([1300:1800,2450:2850]));
posicion_x2_nueva=posicion_x2_nueva-valor_medio_central;

% Zona de calibración izquierda: 3200:4000
valor_medio_izquierda=median(posicion_x2_nueva(3200:4000));
ind=find(posicion_x2_nueva<0);
posicion_x2_nueva(ind)=posicion_x2_nueva(ind)*0.4/abs(valor_medio_izquierda);

% Zona de calibración derecha: 4200:5000
valor_medio_derecha=median(posicion_x2_nueva(4200:5000));
ind=find(posicion_x2_nueva>0);
posicion_x2_nueva(ind)=posicion_x2_nueva(ind)*0.4/abs(valor_medio_derecha);

% Ponemos a -0.5 o 0.5 los valores que superen esas cantidades
ind=find(posicion_x2_nueva<-0.5);
posicion_x2_nueva(ind)=-0.5;

ind=find(posicion_x2_nueva>0.5);
posicion_x2_nueva(ind)=0.5;

posicion_x2_nueva=0.5+posicion_x2_nueva;

valor_medio_central=median(posicion_x2_nueva([1300:1800,2450:2850]));
valor_medio_izquierda=median(posicion_x2_nueva(3200:4000));
valor_medio_derecha=median(posicion_x2_nueva(4200:5000));



%% 6- Ponemos 200 muestras a 0 al principio y al final
posicion_x2_nueva(1:200)=0;
posicion_x2_nueva(end-200+1:end)=0;


%% 7- Guardamos los datos preprocesados
nombre_fichero2=strcat(nombre_fichero(1:end-4),'_preproc.mat');
posicion_x=posicion_x2_nueva;
t=t2;
save(nombre_fichero2,'posicion_x','t');


%% 8- Creamos una imagen con los datos
% Los valores estan entre 0 y 1. Tenemos que escalar entre 0 y 65535 para 
% guardarlo como imagen .tiff tras convertirlo en uint16

% La duracion de la señal es de 88739 muestras. sqrt(88739)=297.89, así que
% podemos crear una imagen de 300x300 pixels. Aquí se puede cambiar
% también ese tamaño para generar imágenes, por ejemplo, de 320x320 u otro
% tamaño
imagen=zeros(299,299);
imagen(1:length(posicion_x))=65535*posicion_x;
imagen=uint16(imagen');

%figure;
%imshow(imagen,[]);
%colormap jet

nombre_fichero2=strcat(nombre_fichero(1:end-4),'_299x299.tiff');
imwrite(imagen,nombre_fichero2);









