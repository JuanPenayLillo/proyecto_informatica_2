#include <BotonLed.h>

const uint8_t AMARILLO = 0, AZUL = 1, ROJO = 2, VERDE = 3;

BotonLed botones[4] = {
  BotonLed(9, 8),   // amarillo (boton, led)
  BotonLed(7, 6),   // azul (boton, led)
  BotonLed(5, 4),   // rojo (boton, led)
  BotonLed(3, 2)    // verde (boton, led)
};

const int buzzer = 10;
const unsigned long TIEMPO_LIMITE_RESPUESTA = 5000;

class Cronometro {
  private:
    unsigned long inicioMs;
    unsigned long acumuladoMs;
    bool corriendo;

  public:
    Cronometro() {
      inicioMs = 0;
      acumuladoMs = 0;
      corriendo = false;
    }

    void iniciar() {
      if (!corriendo) {
        inicioMs = millis();
        corriendo = true;
      }
    }

    void detener() {
      if (corriendo) {
        acumuladoMs += (millis() - inicioMs);
        corriendo = false;
      }
    }

    void resetear() {
      inicioMs = 0;
      acumuladoMs = 0;
      corriendo = false;
    }

    unsigned long transcurridoMs() const {
      if (corriendo) {
        return acumuladoMs + (millis() - inicioMs);
      }
      return acumuladoMs;
    }
};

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

// Cada nodo guarda el color de la secuencia y lo que tardo el jugador en pulsarlo
class Secuencia {
  private:
    struct Nodo {
      uint8_t color;
      unsigned long tiempoMs;   // tiempo que tardo en tocar este boton (0 = todavia sin registrar)
      Nodo* siguiente;
    };
    Nodo* cabeza;
    unsigned long sumaTiemposMs;   // suma de todas las reacciones de la partida
    unsigned int cantidadTiempos;  // cuantas reacciones se registraron en la partida

  public:
    Secuencia() {
      cabeza = nullptr;
      sumaTiemposMs = 0;
      cantidadTiempos = 0;
    }

    ~Secuencia() {
      limpiar();
    }

    void agregarColor(uint8_t color) {
      Nodo* nuevo = new Nodo;
      nuevo->color = color;
      nuevo->tiempoMs = 0;
      nuevo->siguiente = nullptr;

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

    void limpiar() {
      while (cabeza != nullptr) {
        Nodo* temp = cabeza;
        cabeza = cabeza->siguiente;
        delete temp;
      }
      sumaTiemposMs = 0;
      cantidadTiempos = 0;
    }

    int obtenerColorEn(int indice) const {
      int pos = 0;
      for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
        if (pos == indice) {
          return actual->color;
        }
        pos++;
      }
      return -1;
    }

    // Guarda en el nodo el tiempo de reaccion y lo suma al acumulado de la partida
    void registrarTiempoEn(int indice, unsigned long tiempoMs) {
      int pos = 0;
      for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
        if (pos == indice) {
          actual->tiempoMs = tiempoMs;
          sumaTiemposMs += tiempoMs;
          cantidadTiempos++;
          return;
        }
        pos++;
      }
    }

    long obtenerTiempoEn(int indice) const {
      int pos = 0;
      for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
        if (pos == indice) {
          return actual->tiempoMs;
        }
        pos++;
      }
      return -1;
    }

    unsigned int cantidadRegistros() const {
      return cantidadTiempos;
    }

    // Promedio de todas las reacciones de la partida (en ms)
    unsigned long promedioMs() const {
      if (cantidadTiempos == 0) return 0;
      return sumaTiemposMs / cantidadTiempos;
    }

    // Promedio de las reacciones de la secuencia actual (un tiempo por cada paso)
    unsigned long promedioSecuenciaMs() const {
      unsigned long suma = 0;
      unsigned int cantidad = 0;
      for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
        suma += actual->tiempoMs;
        cantidad++;
      }
      if (cantidad == 0) return 0;
      return suma / cantidad;
    }

    void reproducir() const {
      delay(400);
      for (Nodo* actual = cabeza; actual != nullptr; actual = actual->siguiente) {
        encender_led_y_buzzer(actual->color, 350);
        delay(200);
      }
    }
};

Secuencia secuenciaJuego;
Cronometro cronoReaccion;
Cronometro cronoEspera;

// Espera un boton. Si recibe un cronometro, lo detiene en el instante exacto de la pulsacion
int leer_boton(Cronometro* cronoMedicion = nullptr) {
  int pulsado = -1;
  cronoEspera.resetear();
  cronoEspera.iniciar();

  while (pulsado == -1) {
    for (int i = 0; i < 4 && pulsado == -1; i++) {
      if (botones[i].estaPresionado()) pulsado = i;
    }
    if (pulsado == -1 && cronoEspera.transcurridoMs() > TIEMPO_LIMITE_RESPUESTA) {
      cronoEspera.detener();
      return -1;
    }
  }

  if (cronoMedicion != nullptr) {
    cronoMedicion->detener();
  }
  cronoEspera.detener();

  // LED y buzzer encendidos mientras se mantiene apretado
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
  secuenciaJuego.limpiar();

  Serial.write('J');
  while (botones[0].estaPresionado()) {}
  delay(250);

  while (vivo) {
    secuenciaJuego.agregarColor(random(0, 4));
    Serial.write('M');
    secuenciaJuego.reproducir();
    Serial.write('T');

    for (int i = 0; i <= nivel && vivo; i++) {
      int esperado = secuenciaJuego.obtenerColorEn(i);

      // Se mide desde que se espera el boton hasta que se pulsa
      cronoReaccion.resetear();
      cronoReaccion.iniciar();
      int pulsado = leer_boton(&cronoReaccion);

      if (pulsado != esperado) {
        vivo = false;
      } else {
        secuenciaJuego.registrarTiempoEn(i, cronoReaccion.transcurridoMs());
      }
    }

    if (vivo) {
      // 'N' + numero: promedio (ms) de la secuencia que acaba de completar
      Serial.write('N');
      Serial.println(secuenciaJuego.promedioSecuenciaMs());
      nivel++;
      delay(300);
    }
  }

  // Primero el promedio (una linea con numero) y despues el fin de juego
  if (secuenciaJuego.cantidadRegistros() > 0) {
    Serial.println(secuenciaJuego.promedioMs());
  }
  Serial.write('X');

  for (int k = 0; k < 3; k++) animacion_escalonada();
  secuenciaJuego.limpiar();
  while (Serial.available() > 0) Serial.read();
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
}

void setup() {
  Serial.begin(9600);
  pinMode(buzzer, OUTPUT);
  for (int i = 0; i < 4; i++) {
    botones[i].iniciar();
  }
  randomSeed(analogRead(A0));
}

void loop() {
  for (int i = 0; i < 4; i++) {
    botones[i].copiarBotonAlLed();
  }
  leer_puerto_serial();

  bool alguno = false;
  for (int i = 0; i < 4; i++) {
    if (botones[i].estaPresionado()) {
      alguno = true;
    }
  }
  digitalWrite(buzzer, alguno ? HIGH : LOW);

  // COMUNICACION SERIAL POR PULSACION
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
