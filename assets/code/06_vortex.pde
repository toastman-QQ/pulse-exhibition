float angle = 0;
float pulse = 0;
int mode = 0;

void setup() {
  size(600, 600);
  smooth();
  noStroke();
}

void draw() {
  background(0);

  translate(width/2, height/2);

  float speed = 0.008;

  if (mousePressed) {
    speed = 0.04;
  }

  angle += speed;
  pulse += 0.04;

  rotate(angle);

  int rings = 18;
  int count = 48;

  float mx = mouseX - width/2;
  float my = mouseY - height/2;

  for (int r = 0; r < rings; r++) {

    float radius = 20 + r * 21;

    for (int i = 0; i < count; i++) {

      float a = TWO_PI / count * i;

      float distortion =
        sin(a * 6 + pulse + r * 0.3) * 12;

      float x = cos(a) * (radius + distortion);
      float y = sin(a) * (radius + distortion);

      float mouseDistance =
        dist(x, y, mx, my);

      if (mouseDistance < 180) {
        float force = map(
          mouseDistance, 0, 180, 35, 0
        );

        x += cos(a) * force;
        y += sin(a) * force;
      }

      if (mode == 1) {
        x += sin(a * 8 + pulse) * 20;
        y += cos(a * 8 + pulse) * 20;
      }

      float s = 14 + sin(pulse + r * 0.4) * 5;

      if ((r + i) % 2 == 0) {
        fill(255);
      } else {
        fill(0);
      }

      ellipse(x, y, s, s);
    }
  }

  fill(255);
  ellipse(0, 0, 30, 30);

  fill(0);
  ellipse(0, 0, 13, 13);

  resetMatrix();
  fill(255);
  textSize(15);
  textAlign(LEFT);
  text("MOVE : DISTORT", 20, 30);
  text("HOLD : SPEED UP", 20, 55);
  text("CLICK : CHANGE MODE", 20, 80);
}

void mousePressed() {
  mode = 1 - mode;
}
