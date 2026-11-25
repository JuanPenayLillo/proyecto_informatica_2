import processing.serial.*;
Serial puertoSerial;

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
int boton_serial = 0;
int tiempo_encendido_serial = 0;
boolean juego_activo = false; 
int estado_juego = 0;         
int nivel_juego = 0;         
int tiempo_fin_juego = 0;   
String linea_serial = "";
boolean mostrando_reaccion = false;
float tiempo_reaccion_seg = 0;      
int tiempo_fin_reaccion = 0;  
boolean mostrando_tutorial = false;
int pagina_tutorial = 1;
int tiempo_cambio_tutorial = 0;
int duracion_pagina_tutorial = 5000;
  
void settings (){
  size(ancho_pantalla,alto_pantalla);
  }

void setup() {
  println("El programa ha comenzado!");
  fuentePersonalizada = createFont("fuente.ttf", int(tamano_fuente));
  printArray(Serial.list());
  puertoSerial = new Serial(this, "COM3",9600);
}

void draw() {
  int boton_posicion = 0;
  int boton_a_dibujar;

  background(0, 0, 0);
  leer_puerto_serial();

  if (mostrando_tutorial && !juego_activo) {
    como_jugar();
    return;
  }

  boton_posicion = donde_esta_el_mouse();
  if (boton_serial != 0) {
    boton_a_dibujar = boton_serial;
  } else if (juego_activo) {
    boton_a_dibujar = 0;
  } else {
    boton_a_dibujar = boton_posicion;
  }

  dibujar_botones(boton_a_dibujar);

  if (!juego_activo) {
    textFont(fuentePersonalizada);
    textAlign(CENTER, CENTER);
    text("MEMORIA", primer_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
    text("REACCIÓN", segunda_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
    text("TOP N.F", primer_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
    text("COMO JUGAR", segunda_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
  } else {
    dibujar_estado_juego();
  }

  if (mostrando_reaccion && !juego_activo) {
    dibujar_cartel_reaccion();
  }

  if (!juego_activo && (mousePressed || puertoSerial.available() > 0)) {
    switch (donde_esta_el_mouse()) {
      case 1:
        opcion_amarillo(boton_a_dibujar);
        break;
      case 2:
        opcion_azul(boton_a_dibujar);
        break;
      case 3:
        opcion_rojo(boton_a_dibujar);
        break;
      case 4:
        opcion_verde(boton_a_dibujar);
        break;
    }
    delay(200);
  }
}
void dibujar_botones(int boton_a_dibujar){
  if(boton_a_dibujar==1){
    fill (255,255,0);
  }else{
    fill (128,128,0);
  }
  stroke(255,255,255);
  rect (primer_posicionx, primer_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_a_dibujar==2){
    fill (0,0,255); 
  }else{
    fill (0,0,128);
  }
  stroke(255,255,255);
  rect (segunda_posicionx, primer_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_a_dibujar==3){
    fill (255,0,0);
  }else{
    fill (128,0,0);
  }
  stroke(255,255,255);
  rect (primer_posicionx, segunda_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
  if(boton_a_dibujar==4){
    fill (0,255,0); 
  }else{
    fill (0,128,0); 
  }
  stroke(255,255,255);
  rect (segunda_posicionx, segunda_posiciony, ancho_boton, alto_boton);
  fill(128,128,128);
}
void dibujar_estado_juego(){
  String linea1 = "";
  String linea2 = "";

  if (estado_juego == 1) {
    linea1 = "MIRA LA SECUENCIA";
    linea2 = "NIVEL " + nivel_juego;
  } else if (estado_juego == 2) {
    linea1 = "TU TURNO";
    linea2 = "NIVEL " + nivel_juego;
  } else if (estado_juego == 3) {
    linea1 = "PERDISTE";
    // Si fallo en la ronda N, completo N-1 rondas
    linea2 = "NIVEL ALCANZADO: " + (nivel_juego - 1);
  }
  float panel_ancho = ancho_pantalla * 0.5;
  float panel_alto = alto_pantalla * 0.22;
  float panel_x = (ancho_pantalla - panel_ancho) / 2;
  float panel_y = (alto_pantalla - panel_alto) / 2;
  fill(0, 0, 0, 220);
  stroke(255, 255, 255);
  rect(panel_x, panel_y, panel_ancho, panel_alto, 10);

  // Texto en blanco, dos lineas
  fill(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);
  text(linea1, ancho_pantalla / 2, alto_pantalla / 2 - tamano_fuente * 0.7);
  text(linea2, ancho_pantalla / 2, alto_pantalla / 2 + tamano_fuente * 0.7);
}
void dibujar_cartel_reaccion(){
  // Mismo panel oscuro centrado que usa el cartel del Simon Dice
  float panel_ancho = ancho_pantalla * 0.70;
  float panel_alto = alto_pantalla * 0.22;
  float panel_x = (ancho_pantalla - panel_ancho) / 2;
  float panel_y = (alto_pantalla - panel_alto) / 2;
  fill(0, 0, 0, 220);
  stroke(255, 255, 255);
  rect(panel_x, panel_y, panel_ancho, panel_alto, 10);
  fill(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);
  text("TU TIEMPO DE REACCION", ancho_pantalla / 2, alto_pantalla / 2 - tamano_fuente * 0.7);
  text(nf(tiempo_reaccion_seg, 1, 3) + " SEGUNDOS", ancho_pantalla / 2, alto_pantalla / 2 + tamano_fuente * 0.7);
}

void como_jugar() {
  background(0, 0, 0);
  fill(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);

  switch (pagina_tutorial) {
    case 1:
      text("MEMORIA", ancho_pantalla / 2, alto_pantalla / 8);
      text("Este modo es el clasico SIMON SAYS\nen el deberas repetir la secuencia\nque se vera en los leds", ancho_pantalla / 2, alto_pantalla / 2);
      break;
    case 2:
      text("REACCIÓN", ancho_pantalla / 2, alto_pantalla / 8);
      text("Este modo es para medir en\nsegundos cuanto tardas en\nreaccionar a un led que se enciende.\nUno al azar se encendera\ny deberas presionar lo mas rapido\nque puedas su boton\ncorrespondiente", ancho_pantalla / 2, alto_pantalla / 2);
      break;
    case 3:
      text("TOP", ancho_pantalla / 2, alto_pantalla / 8);
      text("Aca podras ver los mejores\npuntajes obtenidos en cualquiera\nde los 2 modos.\nHace tu mejor intento para\ningresar a los top!!!", ancho_pantalla / 2, alto_pantalla / 2);
      break;
    case 4:
      text("CREDITOS", ancho_pantalla / 2, alto_pantalla / 8);
      text("HECHO POR:\nPEDRO RECABBAREN\nY\nJUAN IGNACIO PEÑA Y LILLO", ancho_pantalla / 2, alto_pantalla / 2);
      break;
  }

  if (millis() - tiempo_cambio_tutorial >= duracion_pagina_tutorial) {
    tiempo_cambio_tutorial = millis();
    pagina_tutorial++;
    if (pagina_tutorial > 4) {
      mostrando_tutorial = false;
      pagina_tutorial = 1;
    }
  }
}
int donde_esta_el_mouse(){
  int donde=0;
  if((mouseX>primer_posicionx && mouseX<primer_posicionx+ancho_boton && mouseY>primer_posiciony && mouseY<primer_posiciony+alto_boton) || boton_serial==1){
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

void opcion_amarillo(int boton_a_dibujar){
  println("CLICK EN AMARILLO");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_a_dibujar);
  boolean click_en_memoria = mousePressed
    && mouseX > primer_posicionx && mouseX < primer_posicionx + ancho_boton
    && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton;
  if (click_en_memoria) {
    println("INICIANDO SIMON DICE CON EL MOUSE");//DESPUES BORRAR
    puertoSerial.write('s');
  } else {
    puertoSerial.write('a'); // comportamiento que ya tenias
  }
  delay(100);
}
void opcion_azul(int boton_a_dibujar){
  boolean click_en_memoria = mousePressed
    && mouseX > segunda_posicionx && mouseX < segunda_posicionx + ancho_boton
    && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton;
  if (click_en_memoria) {
    println("INICIANDO REACCION CON EL MOUSE");//DESPUES BORRAR
    puertoSerial.write('p');
  } else {
    puertoSerial.write('z');
  }
  delay(100);
}
void opcion_rojo(int boton_a_dibujar){
  println("CLICK EN ROJO");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_a_dibujar);
  puertoSerial.write('r');
  delay(100);
}
void opcion_verde(int boton_a_dibujar){
  println("CLICK EN VERDE");//ahora tengo que desarrollar esta funcion que va a hacer
  dibujar_botones(boton_a_dibujar);
  puertoSerial.write('v');
  mostrando_tutorial = true;
  pagina_tutorial = 1;
  tiempo_cambio_tutorial = millis();
  delay(100);
}
int duracion_encendido(){
  if (juego_activo) {
    return 350;
  }
  return 250;
}
void procesar_linea_reaccion(){
  float valor = float(linea_serial);
  if (Float.isNaN(valor)) {
    return;
  }
  if (linea_serial.indexOf('.') == -1) {
    valor = valor / 1000.0; 
  }
  tiempo_reaccion_seg = valor;
  mostrando_reaccion = true;
  tiempo_fin_reaccion = millis() + 4000;
  println("TIEMPO DE REACCION: " + valor + " s");//DESPUES BORRAR
}

void leer_puerto_serial(){
  char comando='x';
  while(puertoSerial.available()>0){
    comando = (char) puertoSerial.read();
    if(comando == 'A'){
      boton_serial=1;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("AMARILLO");//DESPUES BORRAR
    }
    if(comando == 'Z'){
      boton_serial=2;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("AZUL");//DESPUES BORRAR
    }
    if(comando == 'R'){
      boton_serial=3;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("ROJO");//DESPUES BORRAR
    }
    if(comando == 'V'){
      boton_serial=4;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("VERDE");//DESPUES BORRAR
      if (!juego_activo) {
        if (!mostrando_tutorial) {
          mostrando_tutorial = true;
          pagina_tutorial = 1;
          tiempo_cambio_tutorial = millis();
        }else{
          pagina_tutorial++;
          tiempo_cambio_tutorial = millis();
          if (pagina_tutorial > 4) {
            mostrando_tutorial = false;
            pagina_tutorial = 1;
          }
        }
      }
    }
    if(comando == 'J'){  
      juego_activo = true;
      estado_juego = 1;
      nivel_juego = 0;
      boton_serial = 0;
      println("INICIO DEL SIMON DICE");//DESPUES BORRAR
    }
    if(comando == 'M' && juego_activo){ 
      estado_juego = 1;
      nivel_juego++;
    }
    if(comando == 'T' && juego_activo){ 
      estado_juego = 2;
    }
    if(comando == 'X' && juego_activo){  
      estado_juego = 3;
      tiempo_fin_juego = millis() + 3000; 
      println("GAME OVER");
    }
    if((comando >= '0' && comando <= '9') || comando == '.'){
      linea_serial += comando;
    }
    if(comando == '\n' && linea_serial.length() > 0){
      procesar_linea_reaccion();
      linea_serial = "";
    }
   }
   if (boton_serial != 0 && millis() > tiempo_encendido_serial) {
    boton_serial = 0;
  }
  if (juego_activo && estado_juego == 3 && millis() > tiempo_fin_juego) {
    juego_activo = false;
    estado_juego = 0;
  }
  if (mostrando_reaccion && millis() > tiempo_fin_reaccion) {
    mostrando_reaccion = false;
  }
}
