int boton_amarillo=9, boton_azul=7, boton_rojo=5, boton_verde=3;
int led_amarillo=8, led_azul=6, led_rojo=4, led_verde=2;
int buzzer=10;
bool estadoAnteriorBoton_Amarillo = HIGH;
bool estadoAnteriorBoton_Azul = HIGH;
bool estadoAnteriorBoton_Rojo = HIGH;
bool estadoAnteriorBoton_Verde = HIGH;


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
}

void loop(){
  digitalWrite(led_amarillo, digitalRead(boton_amarillo));
  digitalWrite(led_azul, digitalRead(boton_azul));
  digitalWrite(led_rojo, digitalRead(boton_rojo));
  digitalWrite(led_verde, digitalRead(boton_verde));
  if(digitalRead(boton_amarillo) == HIGH || digitalRead(boton_azul) == HIGH || digitalRead(boton_rojo) == HIGH || digitalRead(boton_verde) == HIGH){
    digitalWrite(buzzer, HIGH);
  } else {
    digitalWrite(buzzer, LOW);
  }

  //ACA EMPEZAMOS CON LA COMUNICACION SERIAL
  bool estadoActualBoton_Amarillo = digitalRead(boton_amarillo);
   if (estadoActualBoton_Amarillo == HIGH && estadoAnteriorBoton_Amarillo == LOW) {
   Serial.write('A');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AMARILLO
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Amarillo = estadoActualBoton_Amarillo;

  bool estadoActualBoton_Azul = digitalRead(boton_azul);
   if (estadoActualBoton_Azul == HIGH && estadoAnteriorBoton_Azul == LOW) {
   Serial.write('Z');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AMARILLO
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Azul = estadoActualBoton_Azul;

  bool estadoActualBoton_Rojo = digitalRead(boton_rojo);
   if (estadoActualBoton_Rojo == HIGH && estadoAnteriorBoton_Rojo == LOW) {
   Serial.write('R');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AMARILLO
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Rojo = estadoActualBoton_Rojo;

  bool estadoActualBoton_Verde = digitalRead(boton_verde);
   if (estadoActualBoton_Verde == HIGH && estadoAnteriorBoton_Verde == LOW) {
   Serial.write('V');//PONE EN EL PUERTO SERIAL A PARA INDICAR QUE SE PULSO EL BOTON AMARILLO
    delay(20); // Pequeña pausa antirrebote casera
  }
  estadoAnteriorBoton_Verde = estadoActualBoton_Verde;
}