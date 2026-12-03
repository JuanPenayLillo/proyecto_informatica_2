#include <BotonLed.h>

const uint8_t AMARILLO = 0, AZUL = 1, ROJO = 2, VERDE = 3;

BotonLed botones[4] = {
  BotonLed(9, 8),   // amarillo (boton, led)
  BotonLed(7, 6),   // azul
  BotonLed(5, 4),   // rojo
  BotonLed(3, 2)    // verde
};

const int buzzer=10;
//ACA EMPEZAMOS CON EL NODO PARA LA SECUENCIA
struct Nodo{
  uint8_t color;
  Nodo* siguiente;
};
Nodo* cabeza = nullptr;
const unsigned long TIEMPO_LIMITE_RESPUESTA = 5000;
unsigned long momento_pulsacion = 0, inicio_reaccion, tiempo;

void encender_todos() {
  for (int i = 0; i < 4; i++) botones[i].encender();
}

void apagar_todos() {
  for (int i = 0; i < 4; i++) botones[i].apagar();
}

void encender_led_y_buzzer(uint8_t color, int duracion_ms) {
  digitalWrite(buzzer, HIGH);
  botones[color].parpadear(duracion_ms);
  digitalWrite(buzzer, LOW);
}

void animacion_escalonada() {
  for (int i = 0; i < 4; i++) {
    botones[i].encender();
    delay(30);
  }
  digitalWrite(buzzer, HIGH);
  delay(200);
  for (int i = 0; i < 4; i++) {
    botones[i].apagar();
    delay(30);
  }
  digitalWrite(buzzer, LOW);
  delay(150);
}

void animacion_error() {
  for (int k = 0; k < 3; k++) {
    digitalWrite(buzzer, HIGH);
    encender_todos();
    delay(200);
    digitalWrite(buzzer, LOW);
    apagar_todos();
    delay(150);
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

void borrar_secuencia() {
  while (cabeza != nullptr) {
    Nodo* temp = cabeza;
    cabeza = cabeza->siguiente;
    delete temp;
  }
}

void reproducir_secuencia() {
  delay(400);
  for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
    encender_led_y_buzzer(actual->color, 350);
    delay(200);
  }
}

int leer_boton() {
  int pulsado = -1;
  unsigned long inicio_espera = millis();
  while (pulsado == -1) {
    for (int i = 0; i < 4 && pulsado == -1; i++) {
      if (botones[i].estaPresionado()) pulsado = i;
    }
    if (pulsado == -1 && millis() - inicio_espera > TIEMPO_LIMITE_RESPUESTA) {
      return -1;
    }
  }
  momento_pulsacion = millis();// LED y buzzer encendidos mientras se mantiene apretado
  botones[pulsado].encender();
  digitalWrite(buzzer, HIGH);
  while (botones[pulsado].estaPresionado()) {}
  delay(60);   // antirrebote
  botones[pulsado].apagar();
  digitalWrite(buzzer, LOW);
  return pulsado;
}

void jugar_simon_dice() {
  int nivel = 0;
  bool vivo = true;

  Serial.write('J');
  while (botones[0].estaPresionado()) {}
  delay(250);

  while (vivo) {
    agregar_nodo(random(0, 4));
    Serial.write('M');
    reproducir_secuencia();
    Serial.write('T');

    Nodo* actual = cabeza;
    for (int i = 0; i <= nivel && vivo; i++) {
      if (leer_boton() == actual->color) {
        actual = actual->siguiente;
      } else {
        vivo = false;
      }
    }
    if (vivo) {
      nivel++;
      delay(300);
    }
  }

  Serial.write('X');
  for (int k = 0; k < 3; k++) animacion_escalonada();
  borrar_secuencia();
  while (Serial.available() > 0) Serial.read();
}

void reaccion() {
  delay(1000 + random(0, 1000));
  uint8_t objetivo = random(0, 4);
  botones[objetivo].encender();
  inicio_reaccion = millis();

  int pulsado = leer_boton();

  if (pulsado == objetivo) {
    tiempo = momento_pulsacion - inicio_reaccion;
    Serial.println(tiempo);
    for (int k = 0; k < 3; k++) animacion_escalonada();
  } else {
    animacion_error();
  }
}

void leer_puerto_serial() {
  if (Serial.available() <= 0) return;
  char comando = Serial.read();

  int color = -1;
  if (comando == 'a') color = AMARILLO;
  if (comando == 'z') color = AZUL;
  if (comando == 'r') color = ROJO;
  if (comando == 'v') color = VERDE;

  if (color != -1) {
    botones[color].encender();
    digitalWrite(buzzer, HIGH);
    delay(100);
  }
  if (comando == 's') {
    encender_led_y_buzzer(AMARILLO, 180);
    jugar_simon_dice();
    delay(100);
  }
  if (comando == 'p') {
    encender_led_y_buzzer(AZUL, 180);
    reaccion();
    delay(100);
  }
}

void setup() {
  Serial.begin(9600);
  pinMode(buzzer,OUTPUT);
  for(int i = 0; i < 4; i++){
    botones[i].iniciar();
  }
  randomSeed(analogRead(A0));
}


void loop(){
  for(int i = 0; i < 4; i++){
    botones[i].copiarBotonAlLed();
  }
  leer_puerto_serial();

  bool alguno = false;
  for(int i = 0; i < 4; i++){
    if(botones[i].estaPresionado()){
      alguno = true;
    }
  }
  digitalWrite(buzzer, alguno ? HIGH : LOW);

  //ACA EMPEZAMOS CON LA COMUNICACION SERIAL
  if (botones[AMARILLO].seAcabaDePresionar()) {
    Serial.write('A');
    botones[AMARILLO].parpadear(180);
    Serial.write('K');
    delay(20);
  }
  if (botones[AZUL].seAcabaDePresionar()) {
    Serial.write('Z');
    botones[AZUL].parpadear(180);
    digitalWrite(buzzer, LOW);
    Serial.write('L');
    delay(20);
  }
  if (botones[ROJO].seAcabaDePresionar()) {
    Serial.write('R');
    delay(20);
  }
  if (botones[VERDE].seAcabaDePresionar()) {
    Serial.write('V');
    delay(20);
  }
}