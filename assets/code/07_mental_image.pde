float t = 0;
float chaos = 0;
int mode = 0;

void setup() {
  size(600, 600);
  smooth();
  colorMode(HSB, 360, 100, 100);
  frameRate(60);
}

void draw() {

  background(275, 85, 15);

  translate(width/2, height/2);

  float target = map(mouseX, 0, width, 10, 100);
  chaos = lerp(chaos, target, 0.04);

  float speed = mousePressed ? 0.09 : 0.025;

  t += speed;

  int lines = 25;
  float spacing = 25;

  for (int i = -lines; i <= lines; i++) {

    float base = i * spacing;

    float hue = (i * 18 + t * 40 + 180) % 360;

    stroke(hue, 95, 100);
    strokeWeight(2.5);
    noFill();

    beginShape();

    for (int j = -30; j <= 30; j++) {

      float y = j * spacing;

      float wave =
        sin(y * 0.025 + t * 2 + i) *
        cos(base * 0.025 - t);

      float twist =
        sin(y * 0.045 - t * 3 + i * 0.5);

      float x = base
        + wave * chaos
        + twist * chaos * 0.4;

      if (mode == 1) {
        x += sin(y * 0.07 + t * 4) * 35;
      }

      if (mode == 2) {
        x += cos(y * 0.035 + i + t * 5) * 65;
      }

      curveVertex(x, y);
    }

    endShape();
  }

  for (int i = -lines; i <= lines; i++) {

    float base = i * spacing;

    float hue = (i * 22 + 60 - t * 50 + 360) % 360;

    stroke(hue, 100, 100);
    strokeWeight(2);

    beginShape();

    for (int j = -30; j <= 30; j++) {

      float x = j * spacing;

      float wave =
        cos(x * 0.025 - t * 2 + i) *
        sin(base * 0.025 + t);

      float twist =
        cos(x * 0.05 + t * 3);

      float y = base
        + wave * chaos
        + twist * chaos * 0.4;

      if (mode == 1) {
        y += cos(x * 0.07 + t * 4) * 35;
      }

      if (mode == 2) {
        y += sin(x * 0.035 + i - t * 5) * 65;
      }

      curveVertex(x, y);
    }

    endShape();
  }

  for (int r = 8; r > 0; r--) {

    float hue = (r * 42 + t * 60) % 360;

    fill(hue, 100, 100);
    noStroke();

    float size = r * 9 + sin(t * 3 + r) * 8;

    ellipse(
      sin(t + r) * 8,
      cos(t + r) * 8,
      size,
      size
    );
  }

  resetMatrix();

  fill(0, 0, 100);
  textSize(16);

  text("OVERLOAD", 20, 30);
  text("MOVE : DISTORT", 20, 55);
  text("HOLD : CHAOS", 20, 80);
  text("CLICK : CHANGE MODE", 20, 105);

  if (mode == 0) {
    text("STATE : OVERTHINKING", 20, 770);
  } 
  else if (mode == 1) {
    text("STATE : DISTORTION", 20, 770);
  } 
  else {
    text("STATE : MENTAL CHAOS", 20, 770);
  }
}

void mousePressed() {
  mode++;

  if (mode > 2) {
    mode = 0;
  }
}
