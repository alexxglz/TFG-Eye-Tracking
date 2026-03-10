function leer_json_videos(nombre_fichero)

fid=fopen(nombre_fichero)

este_frame=-1;
posicion_x=[];
posicion_y=[];
time_t=[];
frame=[];

sigue=1;
while(sigue)
    linea=fgetl(fid);
    if(strfind(linea,'frame'))
        este_frame=este_frame+1
        %pause;
    end
    if(strfind(linea,'pos_x'))
        esta_posicion_x=str2double(linea(26:end-1));
    end
    if(strfind(linea,'pos_y'))
        esta_posicion_y=str2double(linea(26:end-1));
    end
    if(strfind(linea,'time_t'))
        este_time_t=str2double(linea(26:end-1));
        
        posicion_x=[posicion_x; esta_posicion_x];
        posicion_y=[posicion_y; esta_posicion_y];
        time_t=[time_t; este_time_t];
        frame=[frame; este_frame];
        
    end
    
    if(strcmp(linea,']'))
        sigue=0;
    end
        
end

nombre_fichero2=nombre_fichero(1:end-4)
nombre_fichero3=[nombre_fichero2,'mat']
save(nombre_fichero3,'posicion_x','posicion_y','time_t','frame');


fclose(fid);