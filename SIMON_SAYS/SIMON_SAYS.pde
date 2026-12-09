import processing.serial.*;
Serial puertoSerial;

//VARIABLES PARA CALCULAR DIMENSIONES
int ancho_pantalla = 960;
int alto_pantalla = 540;
float tamano_fuente = alto_pantalla * 0.05;
PFont fuentePersonalizada;
float separacion = ancho_pantalla * 0.03;
float ancho_boton = (ancho_pantalla / 2) - separacion;
float alto_boton = (alto_pantalla / 2) - separacion;
float primer_posicionx = (ancho_pantalla / 4) - (ancho_boton / 2);
float primer_posiciony = (alto_pantalla / 4) - (alto_boton / 2);
float segunda_posicionx = 3 * (ancho_pantalla / 4) - (ancho_boton / 2);
float segunda_posiciony = 3 * (alto_pantalla / 4) - (alto_boton / 2);

//VARIABLES DE COMUNICACION SERIAL
int boton_serial = 0;
int tiempo_encendido_serial = 0;
boolean juego_activo = false;
int estado_juego = 0;
int nivel_juego = 0;
int tiempo_fin_juego = 0;
String linea_serial = "";

//VARIABLES PARA MOSTRAR JUEGO REACCION
boolean mostrando_reaccion = false;
float tiempo_reaccion_seg = 0;
int tiempo_fin_reaccion = 0;

//VARIABLES PARA MOSTRAR TUTORIAL
boolean mostrando_tutorial = false;
int pagina_tutorial = 1;
int tiempo_cambio_tutorial = 0;
int duracion_pagina_tutorial = 9000;

//VARIABLES PARA MOSTRAR PANTALLA DONDE PEDIMOS NOMBRE DEL JUGADOR
boolean pidiendo_nombre = false;
int juego_pendiente = 0;
String nombre_ingresado = "";
String nombre_jugador = "";
int modo_actual = 0;

//VARIABLES PARA MOSTRAR EL TOP
boolean mostrando_top = false;
boolean ignorar_release = false;
int MAX_TOP = 10;
int tiempo_abrir_top = 0;

//VARIABLES PARA GRAFICA DE ULTIMAS 10 PARTIDAS DE REACCION
boolean mostrando_grafica_reaccion = false;
int tiempo_fin_grafica_reaccion = 0;
int duracion_grafica_reaccion = 7000;
boolean abrir_grafica_al_cerrar_cartel = false;
String ultimo_jugador_reaccion = "";
float ultimo_valor_reaccion = 0;

//ARREGLOS DINAMICOS PARA LOS TOP
ArrayList<Jugada> top_memoria = new ArrayList<Jugada>();
ArrayList<Jugada> top_reaccion = new ArrayList<Jugada>();

// ESTRUCTURA DONDE SE GUARDA EL NOMBRE CON EL NIVEL ALCANZADO O TIEMPO DE REACCION EN LOS TOP
class Jugada {
  String nombre;
  float valor;
  Jugada(String n, float v) {
    nombre = n;
    valor = v;
  }
}

void settings() {
  size(ancho_pantalla, alto_pantalla);
}

void setup() {
  println("El programa ha comenzado!");
  fuentePersonalizada = createFont("fuente.ttf", int(tamano_fuente));
  printArray(Serial.list());
  puertoSerial = new Serial(this, "COM3", 9600);
}

void draw() {
  int boton_posicion = 0;
  int boton_a_dibujar;

  background(0, 0, 0);
  leer_puerto_serial();
  
  //MOSTRAMOS PANTALLA DONDE SE PIDE NOMBRE EN CASO DE QUE SEA NECESARIO
  if (pidiendo_nombre) {
    pantalla_nombre();
    return;
  }

  //MOSTRAMOS TOP EN CASO QUE SEA POSIBLE
  if (mostrando_top && !juego_activo) {
    pantalla_top();
    return;
  }

  //MOSTRAMOS TUTORIAL CUANDO SEA NECESARIO
  if (mostrando_tutorial && !juego_activo) {
    como_jugar();
    return;
  }

  //MOSTRAMOS GRAFICA DE EVOLUCION DE LOS ULTIMOS 10 JUEGOS DE REACCION CUANDO SE PIDA
  if (mostrando_grafica_reaccion && !juego_activo) {
    grafica_reaccion();
    return;
  }

  //VERIFICAMOS DONDE ESTA UBICADO EL MOUSE Y QUE BOTON SE PULSA FISICAMENTE PAR ASIGNARLO A BOTON A DIBUJAR
  //Y GENERAR EL EFECTO DE QUE SE ENCIENDE EN LA PANTALLA
  boton_posicion = donde_esta_el_mouse();
  if (boton_serial != 0) {
    boton_a_dibujar = boton_serial;
  } else if (juego_activo) {
    boton_a_dibujar = 0;
  } else {
    boton_a_dibujar = boton_posicion;
  }

  //SE GENERA EL EFECTO DE QUE SE ENCIENDE EL BOTON
  dibujar_botones(boton_a_dibujar);

  //SE DIBUJA MENU PRINCIPAL EN CASO DE QUE NO SE ESTE JUGANDO
  if (!juego_activo) {
    textFont(fuentePersonalizada);
    textAlign(CENTER, CENTER);
    text("MEMORIA", primer_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
    text("REACCIÓN", segunda_posicionx + (ancho_boton / 2), primer_posiciony + (alto_boton / 2));
    text("TOPS", primer_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
    text("COMO JUGAR", segunda_posicionx + (ancho_boton / 2), segunda_posiciony + (alto_boton / 2));
  } else {
    //SI SE ESTA JUGANDO SE MUESTRA ESE JUEGO
    dibujar_estado_juego();
  }

  //SE MUESTRA EL TIEMPO DE REACCION LUEGO DE JUGAR
  if (mostrando_reaccion && !juego_activo) {
    dibujar_cartel_reaccion();
  }

  //SE PERMITE SELECCIONAR OPCION CON EL MOUSE
  if (!juego_activo && mousePressed) {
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

//FUNCION QUE GENERA EL EFECTO DE ENCENDIDO
void dibujar_botones(int boton_a_dibujar) {
  if (boton_a_dibujar == 1) {
    fill(255, 255, 0);
  } else {
    fill(128, 128, 0);
  }
  stroke(255, 255, 255);
  rect(primer_posicionx, primer_posiciony, ancho_boton, alto_boton);

  if (boton_a_dibujar == 2) {
    fill(0, 0, 255);
  } else {
    fill(0, 0, 128);
  }
  stroke(255, 255, 255);
  rect(segunda_posicionx, primer_posiciony, ancho_boton, alto_boton);

  if (boton_a_dibujar == 3) {
    fill(255, 0, 0);
  } else {
    fill(128, 0, 0);
  }
  stroke(255, 255, 255);
  rect(primer_posicionx, segunda_posiciony, ancho_boton, alto_boton);

  if (boton_a_dibujar == 4) {
    fill(0, 255, 0);
  } else {
    fill(0, 128, 0);
  }
  stroke(255, 255, 255);
  rect(segunda_posicionx, segunda_posiciony, ancho_boton, alto_boton);

  fill(128, 128, 128);
}

//PANTALLA DE JUEGO DONDE SE UTILIZAN LOS SIGUIENTES PRINCIPIOS
// estado_juego=1 se muestra la secuencia de memoria; estado_juego=2; esperando que el jugador la repita
// estado_juego=3 el jugador perdio y se le dice hasta que nivel alcanzo
void dibujar_estado_juego() {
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
    linea2 = "NIVEL ALCANZADO: " + (nivel_juego - 1);
  }
  
  //SE CALCULA TAMAÑO DEL RECUADRO PARA FACILITAR LA LECTURA DE LO QUE SE MUESTRA
  float panel_ancho = ancho_pantalla * 0.5;
  float panel_alto = alto_pantalla * 0.22;
  float panel_x = (ancho_pantalla - panel_ancho) / 2;
  float panel_y = (alto_pantalla - panel_alto) / 2;
  fill(0, 0, 0, 220);
  stroke(255, 255, 255);
  rect(panel_x, panel_y, panel_ancho, panel_alto, 10);

  //SE MUESTRA
  fill(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);
  text(linea1, ancho_pantalla / 2, alto_pantalla / 2 - tamano_fuente * 0.7);
  text(linea2, ancho_pantalla / 2, alto_pantalla / 2 + tamano_fuente * 0.7);
}

//FUNCION DONDE SE MUESTRAN LOS RESULTADOS DE LA REACCION DEL JUGADOR
void dibujar_cartel_reaccion() {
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

//TUTORIAL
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

//FUNCION QUE DETECTA POSICION DEL MOUSE PARA GENERAR EL EFECTO DE ENCENDIDO
int donde_esta_el_mouse() {
  int donde = 0;
  if ((mouseX > primer_posicionx && mouseX < primer_posicionx + ancho_boton && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton) || boton_serial == 1) {
    donde = 1;
  }
  if (mouseX > segunda_posicionx && mouseX < segunda_posicionx + ancho_boton && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton) {
    donde = 2;
  }
  if (mouseX > primer_posicionx && mouseX < primer_posicionx + ancho_boton && mouseY > segunda_posiciony && mouseY < segunda_posiciony + alto_boton) {
    donde = 3;
  }
  if (mouseX > segunda_posicionx && mouseX < segunda_posicionx + ancho_boton && mouseY > segunda_posiciony && mouseY < segunda_posiciony + alto_boton) {
    donde = 4;
  }
  return donde;
}

//FUNCION QUE DETECTA CUANDO SE PULSA EL BOTON AMARILLO EN EL MENU PRINCIPAL
void opcion_amarillo(int boton_a_dibujar) {
  println("CLICK EN AMARILLO");
  dibujar_botones(boton_a_dibujar);
  boolean click_en_memoria = mousePressed
    && mouseX > primer_posicionx && mouseX < primer_posicionx + ancho_boton
    && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton;
  if (click_en_memoria) {
    println("INICIANDO SIMON DICE CON EL MOUSE");
    pedir_nombre(1);
  }
  delay(100);
}

//FUNCION QUE DETECTA CUANDO SE PULSA EL BOTON AZUL EN EL MENU PRINCIPAL
void opcion_azul(int boton_a_dibujar) {
  boolean click_en_reaccion = mousePressed
    && mouseX > segunda_posicionx && mouseX < segunda_posicionx + ancho_boton
    && mouseY > primer_posiciony && mouseY < primer_posiciony + alto_boton;
  if (click_en_reaccion) {
    println("INICIANDO REACCION CON EL MOUSE");
    pedir_nombre(2);
  }
  delay(100);
}

//FUNCION QUE DETECTA CUANDO SE PULSA EL BOTON ROJO EN EL MENU PRINCIPAL
void opcion_rojo(int boton_a_dibujar) {
  println("CLICK EN ROJO");
  dibujar_botones(boton_a_dibujar);
  puertoSerial.write('r');
  abrir_top();
  delay(100);
}

//FUNCION QUE DETECTA CUANDO SE PULSA EL BOTON VERDE EN EL MENU PRINCIPAL
void opcion_verde(int boton_a_dibujar) {
  println("CLICK EN VERDE");
  dibujar_botones(boton_a_dibujar);
  puertoSerial.write('v');
  mostrando_tutorial = true;
  pagina_tutorial = 1;
  tiempo_cambio_tutorial = millis();
  delay(100);
}

int duracion_encendido() {
  if (juego_activo) {
    return 350;
  }
  return 250;
}

//SE GUARDA EL TIEMPO DE REACCION DEL JUGADOR
void procesar_linea_reaccion() {
  String limpia = linea_serial.trim();
  float valor = float(limpia);
  if (Float.isNaN(valor)) {
    return;
  }
  if (limpia.indexOf('.') == -1) {
    valor = valor / 1000.0;
  }

  tiempo_reaccion_seg = valor;
  mostrando_reaccion = true;
  tiempo_fin_reaccion = millis() + 4000;
  abrir_grafica_al_cerrar_cartel = true;
  println("TIEMPO DE REACCION: " + valor + " s");

  if (modo_actual == 2 && nombre_jugador.length() > 0) {
    guardar_jugada("top_reaccion.txt", nombre_jugador, valor, true);
    guardar_ultima_partida_reaccion("ultimas_10_partidas.txt", nombre_jugador, valor, 10);
    ultimo_jugador_reaccion = nombre_jugador;
    ultimo_valor_reaccion = valor;
    nombre_jugador = "";
    modo_actual = 0;
  }
}

//FUNCION QUE PERMITE LA LECTURA DEL PUERTO SERIAL PARA PODER USAR EL PROGRAMA FISICAMENTE
void leer_puerto_serial() {
  if (puertoSerial == null) return;
  char comando = 'x';
  while (puertoSerial.available() > 0) {
    comando = (char) puertoSerial.read();

    if (comando == 'A') {
      boton_serial = 1;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("AMARILLO");
    }
    if (comando == 'Z') {
      boton_serial = 2;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("AZUL");
    }
    if (comando == 'R') {
      boton_serial = 3;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("ROJO");
      if (!juego_activo && !pidiendo_nombre) {
        if (mostrando_top) {
          if (millis() - tiempo_abrir_top_guardado() > 600) {
            mostrando_top = false;
          }
        } else {
          abrir_top();
        }
      }
    }
    if (comando == 'V') {
      boton_serial = 4;
      tiempo_encendido_serial = millis() + duracion_encendido();
      println("VERDE");
      if (mostrando_top) {
        mostrando_top = false;
      } else if (!juego_activo && !pidiendo_nombre) {
        if (!mostrando_tutorial) {
          mostrando_tutorial = true;
          pagina_tutorial = 1;
          tiempo_cambio_tutorial = millis();
        } else {
          pagina_tutorial++;
          tiempo_cambio_tutorial = millis();
          if (pagina_tutorial > 4) {
            mostrando_tutorial = false;
            pagina_tutorial = 1;
          }
        }
      }
    }

    if (comando == 'K' && !juego_activo && !pidiendo_nombre) {
      pedir_nombre(1);
    }
    if (comando == 'L' && !juego_activo && !pidiendo_nombre) {
      pedir_nombre(2);
    }

    if (comando == 'J') {
      juego_activo = true;
      estado_juego = 1;
      nivel_juego = 0;
      boton_serial = 0;
      println("INICIO DEL SIMON DICE");
    }
    if (comando == 'M' && juego_activo) {
      estado_juego = 1;
      nivel_juego++;
    }
    if (comando == 'T' && juego_activo) {
      estado_juego = 2;
    }
    if (comando == 'X' && juego_activo) {
      estado_juego = 3;
      tiempo_fin_juego = millis() + 3000;
      println("GAME OVER");
      if (modo_actual == 1 && nombre_jugador.length() > 0) {
        int puntaje = nivel_juego - 1;
        if (puntaje > 0) {
          guardar_jugada("top_memoria.txt", nombre_jugador, puntaje, false);
        }
        nombre_jugador = "";
        modo_actual = 0;
      }
    }

    if ((comando >= '0' && comando <= '9') || comando == '.') {
      linea_serial += comando;
    }
    if (comando == '\n' && linea_serial.length() > 0) {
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
    if (abrir_grafica_al_cerrar_cartel) {
      abrir_grafica_al_cerrar_cartel = false;
      mostrando_grafica_reaccion = true;
      tiempo_fin_grafica_reaccion = millis() + duracion_grafica_reaccion;
    }
  }
  if (mostrando_grafica_reaccion && millis() > tiempo_fin_grafica_reaccion) {
    mostrando_grafica_reaccion = false;
  }
}

int tiempo_abrir_top_guardado() {
  return tiempo_abrir_top;
}

// JUGADOR ESCRIBE SU NOMBRE
void pedir_nombre(int juego) {
  pidiendo_nombre = true;
  mostrando_top = false;
  mostrando_tutorial = false;
  mostrando_grafica_reaccion = false;
  juego_pendiente = juego;
  nombre_ingresado = "";
}

void confirmar_nombre() {
  nombre_jugador = nombre_ingresado.trim();
  modo_actual = juego_pendiente;
  pidiendo_nombre = false;
  if (juego_pendiente == 1) {
    puertoSerial.write('s');
  } else if (juego_pendiente == 2) {
    puertoSerial.write('p');
  }
}

//PANTALLA PARA INGRESAR EL NOMBRE DEL JUGADOR
void pantalla_nombre() {
  background(0, 0, 0);
  fill(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);
  text("INGRESA TU NOMBRE", ancho_pantalla / 2, alto_pantalla * 0.2);
  if (juego_pendiente == 1) {
    text("MODO MEMORIA", ancho_pantalla / 2, alto_pantalla * 0.3);
  } else {
    text("MODO REACCIÓN", ancho_pantalla / 2, alto_pantalla * 0.3);
  }

  float caja_ancho = ancho_pantalla * 0.5;
  float caja_alto = alto_pantalla * 0.14;
  float caja_x = (ancho_pantalla - caja_ancho) / 2;
  float caja_y = alto_pantalla * 0.45;
  noFill();
  stroke(255, 255, 255);
  rect(caja_x, caja_y, caja_ancho, caja_alto, 10);

  String cursor = ((millis() / 500) % 2 == 0) ? "_" : "";
  fill(255, 255, 255);
  text(nombre_ingresado + cursor, ancho_pantalla / 2, caja_y + caja_alto / 2);

  text("ENTER: JUGAR     ESC: VOLVER", ancho_pantalla / 2, alto_pantalla * 0.8);
}

//FUNCION QUE VERIFICA COMO INTERACTUA EL USURARIO CON EL MOUSE CUANDO SE LO PIDE
void keyPressed() {
  if (pidiendo_nombre) {
    if (key == ESC) {
      key = 0;
      pidiendo_nombre = false;
    } else if (key == ENTER || key == RETURN) {
      if (nombre_ingresado.trim().length() > 0) {
        confirmar_nombre();
      }
    } else if (key == BACKSPACE) {
      if (nombre_ingresado.length() > 0) {
        nombre_ingresado = nombre_ingresado.substring(0, nombre_ingresado.length() - 1);
      }
    } else if (key != CODED && (Character.isLetterOrDigit(key) || key == ' ')) {
      if (nombre_ingresado.length() < 10) {
        nombre_ingresado += Character.toUpperCase(key);
      }
    }
  } else if (mostrando_top) {
    if (key == ESC) {
      key = 0;
    }
    mostrando_top = false;
  } else if (mostrando_grafica_reaccion) {
    if (key == ESC) {
      key = 0;
    }
    mostrando_grafica_reaccion = false;
  }
}

void mouseReleased() {
  if (mostrando_grafica_reaccion) {
    mostrando_grafica_reaccion = false;
    return;
  }
  if (mostrando_top) {
    if (ignorar_release) {
      ignorar_release = false;
    } else {
      mostrando_top = false;
    }
  }
}

//  TOP
ArrayList<Jugada> cargar_top(String archivo) {
  ArrayList<Jugada> lista = new ArrayList<Jugada>();
  String ruta = dataPath(archivo);
  if (!new File(ruta).exists()) {
    return lista;
  }
  String[] lineas = loadStrings(ruta);
  if (lineas == null) {
    return lista;
  }
  for (int i = 0; i < lineas.length; i++) {
    String[] partes = split(lineas[i], ';');
    if (partes.length == 2) {
      float valor = float(partes[1].trim().replace(',', '.'));
      if (!Float.isNaN(valor)) {
        lista.add(new Jugada(partes[0].trim(), valor));
      }
    }
  }
  return lista;
}

void ordenar_top(ArrayList<Jugada> lista, boolean menor_es_mejor) {
  for (int i = 0; i < lista.size() - 1; i++) {
    for (int j = 0; j < lista.size() - 1 - i; j++) {
      Jugada a = lista.get(j);
      Jugada b = lista.get(j + 1);
      boolean intercambiar;
      if (menor_es_mejor) {
        intercambiar = a.valor > b.valor;
      } else {
        intercambiar = a.valor < b.valor;
      }
      if (intercambiar) {
        lista.set(j, b);
        lista.set(j + 1, a);
      }
    }
  }
}

void guardar_jugada(String archivo, String nombre, float valor, boolean menor_es_mejor) {
  ArrayList<Jugada> lista = cargar_top(archivo);
  lista.add(new Jugada(nombre, valor));
  ordenar_top(lista, menor_es_mejor);

  while (lista.size() > MAX_TOP) {
    lista.remove(lista.size() - 1);
  }

  String[] lineas = new String[lista.size()];
  for (int i = 0; i < lista.size(); i++) {
    Jugada j = lista.get(i);
    if (menor_es_mejor) {
      lineas[i] = j.nombre + ";" + str(j.valor);
    } else {
      lineas[i] = j.nombre + ";" + str(int(j.valor));
    }
  }
  saveStrings(dataPath(archivo), lineas);
  println("JUGADA GUARDADA EN " + archivo + ": " + nombre + " -> " + valor);
}

//FUNCION QUE ABRE EL ARCHIVO TOP MEMORIA Y REACCION PARA ORDENARLO Y MOSTRARLO
void abrir_top() {
  top_memoria = cargar_top("top_memoria.txt");
  ordenar_top(top_memoria, false);
  top_reaccion = cargar_top("top_reaccion.txt");
  ordenar_top(top_reaccion, true);
  mostrando_top = true;
  tiempo_abrir_top = millis();
  ignorar_release = mousePressed;
}

//PANTALLA QUE MUESTRA AMBOS TOP
//MEMORIA A LA IZQUIERDA, REACCION A LA DERECHA
void pantalla_top() {
  background(0, 0, 0);
  fill(255, 255, 255);
  stroke(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);

  text("TOPS", ancho_pantalla / 2, alto_pantalla * 0.06);

  float col1 = ancho_pantalla * 0.25;
  float col2 = ancho_pantalla * 0.75;
  text("MEMORIA", col1, alto_pantalla * 0.16);
  text("REACCIÓN", col2, alto_pantalla * 0.16);
  line(ancho_pantalla / 2, alto_pantalla * 0.12, ancho_pantalla / 2, alto_pantalla * 0.9);

  dibujar_columna_top(top_memoria, col1, false);
  dibujar_columna_top(top_reaccion, col2, true);

  textAlign(CENTER, CENTER);
  text("CLICK O TECLA PARA VOLVER", ancho_pantalla / 2, alto_pantalla * 0.95);
}

void dibujar_columna_top(ArrayList<Jugada> lista, float centro_x, boolean es_reaccion) {
  float ancho_col = ancho_pantalla * 0.42;
  float x_izq = centro_x - ancho_col / 2;
  float x_der = centro_x + ancho_col / 2;
  float y_inicio = alto_pantalla * 0.26;
  float paso = alto_pantalla * 0.065;

  if (lista.size() == 0) {
    textAlign(CENTER, CENTER);
    text("SIN DATOS", centro_x, y_inicio);
    return;
  }

  for (int i = 0; i < lista.size() && i < MAX_TOP; i++) {
    Jugada j = lista.get(i);
    float y = y_inicio + i * paso;

    textAlign(LEFT, CENTER);
    text((i + 1) + ". " + j.nombre, x_izq, y);

    textAlign(RIGHT, CENTER);
    if (es_reaccion) {
      text(nf(j.valor, 1, 3) + " s", x_der, y);
    } else {
      text(str(int(j.valor)), x_der, y);
    }
  }
}

//CALCULO NUMERICO: GRAFICA ULTIMAS 10 PARTIDAS DE REACCION
void guardar_ultima_partida_reaccion(String archivo, String nombre, float valor, int maxPartidas) {
  ArrayList<Jugada> lista = cargar_top(archivo);
  lista.add(new Jugada(nombre, valor));

  while (lista.size() > maxPartidas) {
    lista.remove(0);
  }

  String[] lineas = new String[lista.size()];
  for (int i = 0; i < lista.size(); i++) {
    Jugada j = lista.get(i);
    lineas[i] = j.nombre + ";" + str(j.valor);
  }
  saveStrings(dataPath(archivo), lineas);
  println("ULTIMAS 10 ACTUALIZADO (" + lista.size() + " partidas)");
}

void grafica_reaccion() {
  background(0, 0, 0);
  fill(255, 255, 255);
  stroke(255, 255, 255);
  textFont(fuentePersonalizada);
  textAlign(CENTER, CENTER);

  text("EVOLUCION REACCION (ULTIMAS 10)", ancho_pantalla / 2, alto_pantalla * 0.07);

  ArrayList<Jugada> partidas = cargar_top("ultimas_10_partidas.txt");
  int n = partidas.size();

  if (n == 0) {
    text("SIN PARTIDAS REGISTRADAS", ancho_pantalla / 2, alto_pantalla / 2);
    text("CLICK O TECLA PARA VOLVER", ancho_pantalla / 2, alto_pantalla * 0.93);
    return;
  }

  float suma = 0;
  float minVal = partidas.get(0).valor;
  float maxVal = partidas.get(0).valor;

  for (int i = 0; i < n; i++) {
    float v = partidas.get(i).valor;
    suma += v;
    if (v < minVal) minVal = v;
    if (v > maxVal) maxVal = v;
  }
  float promedio = suma / n;

  if (promedio < minVal) minVal = promedio;
  if (promedio > maxVal) maxVal = promedio;
  float margen = (maxVal - minVal) * 0.15;
  if (margen < 0.02) margen = 0.05;
  float yMinVal = max(0, minVal - margen);
  float yMaxVal = maxVal + margen;

  float xIzq = ancho_pantalla * 0.14;
  float xDer = ancho_pantalla * 0.90;
  float yArriba = alto_pantalla * 0.18;
  float yAbajo = alto_pantalla * 0.74;

  stroke(180);
  strokeWeight(2);
  line(xIzq, yArriba, xIzq, yAbajo);
  line(xIzq, yAbajo, xDer, yAbajo);

  textSize(max(12, tamano_fuente * 0.45));
  fill(200);
  textAlign(RIGHT, CENTER);
  text(nf(yMaxVal, 1, 2) + "s", xIzq - 8, yArriba);
  text(nf(yMinVal, 1, 2) + "s", xIzq - 8, yAbajo);

  float yProm = map(promedio, yMinVal, yMaxVal, yAbajo, yArriba);
  stroke(0, 220, 255);
  strokeWeight(2);
  line(xIzq, yProm, xDer, yProm);

  fill(0, 220, 255);
  textAlign(LEFT, BOTTOM);
  text("PROM: " + nf(promedio, 1, 3) + "s", xIzq + 8, yProm - 4);

  float[] px = new float[n];
  float[] py = new float[n];
  for (int i = 0; i < n; i++) {
    if (n == 1) {
      px[i] = (xIzq + xDer) / 2.0;
    } else {
      px[i] = map(i, 0, n - 1, xIzq + 20, xDer - 20);
    }
    py[i] = map(partidas.get(i).valor, yMinVal, yMaxVal, yAbajo, yArriba);
  }

  stroke(255, 220, 0);
  strokeWeight(3);
  for (int i = 0; i < n - 1; i++) {
    line(px[i], py[i], px[i + 1], py[i + 1]);
  }

  for (int i = 0; i < n; i++) {
    boolean esUltimo = (i == n - 1);
    if (esUltimo) {
      fill(255, 60, 60);
      stroke(255);
      strokeWeight(2);
      ellipse(px[i], py[i], 14, 14);
    } else {
      fill(255, 220, 0);
      noStroke();
      ellipse(px[i], py[i], 8, 8);
    }

    fill(esUltimo ? color(255, 100, 100) : color(200));
    textAlign(CENTER, TOP);
    text("#" + (i + 1), px[i], yAbajo + 6);
  }

  Jugada actual = partidas.get(n - 1);
  String comparacion = (actual.valor <= promedio)
    ? "MEJOR QUE EL PROMEDIO (MAS RAPIDO)"
    : "POR ENCIMA DEL PROMEDIO (MAS LENTO)";

  fill(255);
  textAlign(CENTER, CENTER);
  textSize(max(14, tamano_fuente * 0.55));
  text("JUGADOR: " + actual.nombre + "  |  TIEMPO: " + nf(actual.valor, 1, 3) + "s  |  " + comparacion,
       ancho_pantalla / 2, alto_pantalla * 0.84);

  fill(180);
  text("CLICK O TECLA PARA VOLVER", ancho_pantalla / 2, alto_pantalla * 0.94);
}
