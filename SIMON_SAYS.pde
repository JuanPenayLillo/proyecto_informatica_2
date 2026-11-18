int ancho_pantalla=960;
int alto_pantalla=540;
float tamano_fuente= alto_pantalla*0.05;
PFont fuentePersonalizada;
float separacion= ancho_pantalla*0.03;
float ancho_boton=(ancho_pantalla/2)-separacion;
float alto_boton=(alto_pantalla/2)-separacion;
float primer_posicionx=(ancho_pantalla/4)-(ancho_boton/2), primer_posiciony=(alto_pantalla/4)-(alto_boton/2);
float segunda_posicionx=3*(ancho_pantalla/4)-(ancho_boton/2);
float segunda_posiciony=3*(alto_pantalla/4)-(alto_boton/2);
  
void settings (){
  size(ancho_pantalla,alto_pantalla);
  }

void setup() {
  println("El programa ha comenzado!");
  fuentePersonalizada = createFont("fuente.ttf", int(tamano_fuente));
}

void draw () {
  int boton_posicion=0;
  background(0,0,0);
  boton_posicion=donde_esta_el_mouse();
  dibujar_botones(boton_posicion);
  textFont(fuentePersonalizada);
  textAlign(CENTER,CENTER);
  text("MEMORIA",primer_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
  textFont(fuentePersonalizada);
  textAlign(CENTER,CENTER);
  text("REACCION",segunda_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
   textFont(fuentePersonalizada);
  textAlign(CENTER,CENTER);
  text("TOP",primer_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
  textFont(fuentePersonalizada);
  textAlign(CENTER,CENTER);
  text("SALIR",segunda_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
  
  //ACA EMPIEZO A DESARROLLAR LOS CASOS DONDE SE PULSA EL CLICK
  
  if(mousePressed){
    switch(donde_esta_el_mouse()){
      case 1:
      opcion_amarillo(boton_posicion);
      break;
      case 2:
      opcion_azul(boton_posicion);
      break;
      case 3:
      opcion_rojo(boton_posicion);
      break;
      case 4:
      opcion_verde(boton_posicion);
      break;
    }
    delay(200);
  }
}
void dibujar_botones(int boton_posicion){
  if(boton_posicion==1){
    fill (255,255,0); //primer boton amarillo encencido
  }else{
    fill (128,128,0); //primer boton amarillo apagado
  }
  stroke(255,255,255);
  rect (primer_posicionx, primer_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_posicion==2){
    fill (0,0,255); //primer boton azul encencido
  }else{
    fill (0,0,128); //primer boton azul apagado
  }
  stroke(255,255,255);
  rect (segunda_posicionx, primer_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_posicion==3){
    fill (255,0,0); //primer boton rojo encencido
  }else{
    fill (128,0,0); //primer boton rojo apagado
  }
  stroke(255,255,255);
  rect (primer_posicionx, segunda_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_posicion==4){
    fill (0,255,0); //primer boton verde encencido
  }else{
    fill (0,128,0); //primer boton verde apagado
  }
  stroke(255,255,255);
  rect (segunda_posicionx, segunda_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
}

int donde_esta_el_mouse(){
  int donde=0;
  if(mouseX>primer_posicionx && mouseX<primer_posicionx+ancho_boton && mouseY>primer_posiciony && mouseY<primer_posiciony+alto_boton){
    donde=1;
  }
  if(mouseX>segunda_posicionx && mouseX<segunda_posicionx+ancho_boton && mouseY>primer_posiciony && mouseY<primer_posiciony+alto_boton){
    donde=2;
  }
  if(mouseX>primer_posicionx && mouseX<primer_posicionx+ancho_boton && mouseY>segunda_posiciony && mouseY<segunda_posiciony+alto_boton){
    donde=3;
  }
  if(mouseX>segunda_posicionx && mouseX<segunda_posicionx+ancho_boton && mouseY>segunda_posiciony && mouseY<segunda_posiciony+alto_boton){
    donde=4;
  }
  return donde;
}

void opcion_amarillo(int boton_posicion){
  println("CLICK EN AMARILLO");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_posicion);
}
void opcion_azul(int boton_posicion){
  println("CLICK EN AZUL");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_posicion);
}
void opcion_rojo(int boton_posicion){
  println("CLICK EN ROJO");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_posicion);
}
void opcion_verde(int boton_posicion){
  println("CLICK EN VERDE");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_posicion);
}
