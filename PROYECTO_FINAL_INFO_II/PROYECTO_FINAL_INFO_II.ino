int boton_amarillo=9, boton_azul=7, boton_rojo=5, boton_verde=3;
int led_amarillo=8, led_azul=6, led_rojo=4, led_verde=2;
int buzzer=10;
bool estadoAnteriorBoton_Amarillo = HIGH;
bool estadoAnteriorBoton_Azul = HIGH;
bool estadoAnteriorBoton_Rojo = HIGH;
bool estadoAnteriorBoton_Verde = HIGH;
//ACA EMPEZAMOS CON EL NODO
struct Nodo{
  uint8_t color;
  Nodo* siguiente;
};
Nodo* cabeza = nullptr;
const unsigned long TIEMPO_LIMITE_RESPUESTA = 5000;
unsigned long momento_pulsacion = 0, inicio_reaccion, tiempo;
float tiempo_en_segundos;

void setup() {
  Serial.begin(9600);
  pinMode(led_amarillo,OUTPUT);
  pinMode(led_azul,OUTPUT);
  pinMode(led_rojo,OUTPUT);
  pinMode(led_verde,OUTPUT);
  pinMode(buzzer,OUTPUT);
  pinMode(boton_amarillo,INPUT);
  pinMode(boton_azul,INPUT);
  pinMode(boton_rojo,INPUT);
  pinMode(boton_verde,INPUT);
  randomSeed(analogRead(A0));
}

void jugar_simon_dice(Nodo*& cabeza);

void loop(){
  digitalWrite(led_amarillo, digitalRead(boton_amarillo));
  digitalWrite(led_azul, digitalRead(boton_azul));
  digitalWrite(led_rojo, digitalRead(boton_rojo));
  digitalWrite(led_verde, digitalRead(boton_verde));
  leer_puerto_serial();
  if(digitalRead(boton_amarillo) == HIGH || digitalRead(boton_azul) == HIGH || digitalRead(boton_rojo) == HIGH || digitalRead(boton_verde) == HIGH){
    digitalWrite(buzzer, HIGH);
  } else {
    digitalWrite(buzzer, LOW);
  }

  //ACA EMPEZAMOS CON LA COMUNICACION SERIAL
  bool estadoActualBoton_Amarillo = digitalRead(boton_amarillo);
   if (estadoActualBoton_Amarillo == HIGH && estadoAnteriorBoton_Amarillo == LOW) {
   Serial.write('A');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AMARILLO
   digitalWrite(led_amarillo,HIGH);
   delay(180);
   digitalWrite(led_amarillo,LOW);
   jugar_simon_dice(cabeza); //LLAMAMOS PARA JUGAR
   delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Amarillo = estadoActualBoton_Amarillo;

  bool estadoActualBoton_Azul = digitalRead(boton_azul);
   if (estadoActualBoton_Azul == HIGH && estadoAnteriorBoton_Azul == LOW) {
   Serial.write('Z');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AZUL
   digitalWrite(led_azul,HIGH);
   delay(180);
   digitalWrite(led_azul,LOW);
   digitalWrite(buzzer,LOW);
   tiempo=reaccion();
   tiempo_en_segundos=tiempo/1000.00;
   //Serial.println(tiempo);
   Serial.println(tiempo_en_segundos, 3);
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Azul = estadoActualBoton_Azul;

  bool estadoActualBoton_Rojo = digitalRead(boton_rojo);
   if (estadoActualBoton_Rojo == HIGH && estadoAnteriorBoton_Rojo == LOW) {
   Serial.write('R');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON ROJO
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Rojo = estadoActualBoton_Rojo;

  bool estadoActualBoton_Verde = digitalRead(boton_verde);
   if (estadoActualBoton_Verde == HIGH && estadoAnteriorBoton_Verde == LOW) {
   Serial.write('V');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON VERDE
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Verde = estadoActualBoton_Verde;
}

void leer_puerto_serial(){
  if (Serial.available()>0){
    char comando=Serial.read();
    if (comando ==  'a'){
    digitalWrite(led_amarillo,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(100);
    }
    if (comando ==  'z'){
    digitalWrite(led_azul,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(100);
    }
    if (comando ==  'r'){
    digitalWrite(led_rojo,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(100);
    }
    if (comando ==  'v'){
    digitalWrite(led_verde,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(100);
    }
    if (comando ==  's'){
    digitalWrite(led_amarillo,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(180);
    digitalWrite(led_amarillo,LOW);
    digitalWrite(buzzer, LOW);
    jugar_simon_dice(cabeza);
    delay(100);
    }
    if (comando ==  'p'){
    digitalWrite(led_azul,HIGH);
    digitalWrite(buzzer, HIGH);
    delay(180);
    digitalWrite(led_azul,LOW);
    digitalWrite(buzzer, LOW);
    reaccion();
    delay(100);
    }
  }
}

void agregar_nodo(uint8_t color){
  Nodo* nuevo = new Nodo;
  nuevo->color = color;
  nuevo->siguiente=nullptr;
  if (cabeza == nullptr) {
    cabeza = nuevo;
    return;
  }

  Nodo* actual = cabeza;
  while (actual->siguiente != nullptr) {
    actual = actual->siguiente;
  }
  actual->siguiente = nuevo;
}
char letra_de_color(uint8_t color) {
  if (color == 0) return 'A'; // amarillo
  if (color == 1) return 'Z'; // azul
  if (color == 2) return 'R'; // rojo
  if (color == 3) return 'V'; // verde (color 3)
}

void encender_led_y_buzzer(uint8_t color, int duracion_ms) {
  int pinLed = -1;

  if (color == 0) {
    pinLed = led_amarillo;
  } else if (color == 1) {
    pinLed = led_azul;
  } else if (color == 2) {
    pinLed = led_rojo;
  } else if (color == 3) {
    pinLed = led_verde;
  }

  if (pinLed != -1) {
    digitalWrite(pinLed, HIGH);
    digitalWrite(buzzer, HIGH);
    delay(duracion_ms);
    digitalWrite(pinLed, LOW);
    digitalWrite(buzzer, LOW);
  }
}

void reproducir_secuencia(Nodo* cabeza) {
  Nodo* actual = cabeza;
  delay(400);

  while (actual != nullptr) {
    encender_led_y_buzzer(actual->color, 350);
    delay(200);
    actual = actual->siguiente;
  }
}

int leer_boton() {
  int boton_pulsado = -1;
  int pinBoton = -1;
  int pinLed = -1;
  unsigned long inicio_espera = millis();

  do {
    if (digitalRead(boton_amarillo) == HIGH) {
      boton_pulsado = 0;
      pinBoton = boton_amarillo;
      pinLed = led_amarillo;
    } else if (digitalRead(boton_azul) == HIGH) {
      boton_pulsado = 1;
      pinBoton = boton_azul;
      pinLed = led_azul;
    } else if (digitalRead(boton_rojo) == HIGH) {
      boton_pulsado = 2;
      pinBoton = boton_rojo;
      pinLed = led_rojo;
    } else if (digitalRead(boton_verde) == HIGH) {
      boton_pulsado = 3;
      pinBoton = boton_verde;
      pinLed = led_verde;
    }
    if(boton_pulsado == -1 && millis() - inicio_espera> TIEMPO_LIMITE_RESPUESTA){
      return -1;
    }
    momento_pulsacion=millis();
  } while (boton_pulsado == -1);

  // Encender LED y buzzer mientras lo mantiene apretado
  digitalWrite(pinLed, HIGH);
  digitalWrite(buzzer, HIGH);

  // Esperar a que suelte el botón y evitar rebote
  while (digitalRead(pinBoton) == HIGH) {}
  delay(60);

  digitalWrite(pinLed, LOW);
  digitalWrite(buzzer, LOW);

  tiempo = momento_pulsacion - inicio_reaccion;

  return boton_pulsado;
}
void jugar_simon_dice(Nodo*& cabeza){
  int nivel=0, vivo=1, i, boton_pulsado, bandera_poner_color=0;
  uint8_t color_bandera=0;
  Nodo* actual = cabeza;
  Serial.write('J');
  while (digitalRead(boton_amarillo) == HIGH) {}

  delay(250);
  do{
    color_bandera=random(0,4);
    agregar_nodo(color_bandera);
    Serial.write('M');
    reproducir_secuencia(cabeza);
    actual= cabeza;
    for(i=0;i<=nivel;i++){
      boton_pulsado=leer_boton();
      if(boton_pulsado==actual->color){
        actual=actual->siguiente;
      }else{
        vivo=0;
        i=nivel;
      }
    }
    if(vivo==1){
      nivel++;
      delay(300);
    }
  }while(vivo==1);
  Serial.write('X');
  for (int k = 0; k < 3; k++) {
    digitalWrite(led_amarillo, HIGH);
    delay(30);
    digitalWrite(led_azul, HIGH);
    delay(30);
    digitalWrite(led_rojo, HIGH);
    delay(30);
    digitalWrite(led_verde, HIGH);
    delay(30);
    digitalWrite(buzzer, HIGH);
    delay(200);
    digitalWrite(led_amarillo, LOW);
    delay(30);
    digitalWrite(led_azul, LOW);
    delay(30);
    digitalWrite(led_rojo, LOW);
    delay(30);
    digitalWrite(led_verde, LOW);
    delay(30);
    digitalWrite(buzzer, LOW);
    delay(150);
    while (cabeza != nullptr) {
      Nodo* temp = cabeza;
      cabeza = cabeza->siguiente;
      delete temp;
    }
    while (Serial.available()>0){
      Serial.read();
    }
  }
}

unsigned long reaccion(){
  int CORRECTO, dilei;
  uint8_t bandera_led_reaccion, boton_reaccion;
  dilei=1000+random(0,1000);
  delay(dilei);
  bandera_led_reaccion=random(0,4);
  //char letra_de_color(bandera_led_reaccion);
  if(bandera_led_reaccion==0){
    digitalWrite(led_amarillo,HIGH);
  }
  if(bandera_led_reaccion==1){
    digitalWrite(led_azul,HIGH);
  }
  if(bandera_led_reaccion==2){
    digitalWrite(led_rojo,HIGH);
  }
  if(bandera_led_reaccion==3){
    digitalWrite(led_verde,HIGH);
  }
  inicio_reaccion = millis(); // <<< NUEVO: el cronometro arranca justo cuando el LED ya esta prendido
  boton_reaccion=leer_boton();
  tiempo = momento_pulsacion - inicio_reaccion;
  Serial.println(tiempo);
  if(boton_reaccion==bandera_led_reaccion){
    CORRECTO=1;
    for (int k = 0; k < 3; k++) {
    digitalWrite(led_amarillo, HIGH);
    delay(30);
    digitalWrite(led_azul, HIGH);
    delay(30);
    digitalWrite(led_rojo, HIGH);
    delay(30);
    digitalWrite(led_verde, HIGH);
    delay(30);
    digitalWrite(buzzer, HIGH);
    delay(200);
    digitalWrite(led_amarillo, LOW);
    delay(30);
    digitalWrite(led_azul, LOW);
    delay(30);
    digitalWrite(led_rojo, LOW);
    delay(30);
    digitalWrite(led_verde, LOW);
    delay(30);
    digitalWrite(buzzer, LOW);
    delay(150);
    }
  }else{
    CORRECTO=0;
    for (int k = 0; k < 3; k++) {
    digitalWrite(buzzer, HIGH);
    delay(200);
    digitalWrite(buzzer, LOW);
    delay(150);
    }
  }
  if(CORRECTO==1){
    return tiempo;//ACA QUIERO QUE DEVUELVA EL TIEMPO QUE TARDO EN REACCIONAR LA PERSONA
  }else{
    return 0;
  }
}