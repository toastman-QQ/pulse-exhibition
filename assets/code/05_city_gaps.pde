void setup() {
  size(600, 600);
  noLoop();
}

void draw() {
  background(240, 235, 220);

  drawBars();

  drawShapes();

  drawCircles();

  drawLines();
}

void drawBars() {
  noStroke();

  fill(190, 55, 45);
  rect(40, 150, 35, 300);

  fill(40, 85, 145);
  rect(100, 70, 55, 420);

  fill(225, 175, 55);
  rect(190, 190, 30, 270);

  fill(35);
  rect(260, 40, 45, 400);

  fill(190, 55, 45);
  rect(350, 120, 60, 350);

  fill(40, 85, 145);
  rect(460, 180, 35, 280);

  fill(225, 175, 55);
  rect(530, 80, 30, 390);
}

void drawShapes() {
  noStroke();

  fill(225, 175, 55, 210);
  ellipse(170, 250, 170, 170);

  fill(190, 55, 45, 190);
  ellipse(260, 300, 150, 150);

  fill(40, 85, 145, 180);
  ellipse(340, 260, 130, 130);

  fill(35, 35, 35, 190);
  rect(80, 450, 180, 45);

  fill(190, 55, 45, 180);
  rect(300, 500, 200, 35);
}

void drawCircles() {
  noFill();

  stroke(35);
  strokeWeight(5);
  ellipse(450, 120, 100, 100);

  stroke(190, 55, 45);
  strokeWeight(10);
  ellipse(450, 120, 65, 65);

  stroke(225, 175, 55);
  strokeWeight(7);
  ellipse(130, 520, 90, 90);

  noStroke();
  fill(40, 85, 145);
  ellipse(520, 350, 35, 35);
}

void drawLines() {
  strokeWeight(4);

  stroke(35);
  line(0, 100, 600, 500);

  stroke(190, 55, 45);
  line(0, 400, 600, 150);

  stroke(40, 85, 145);
  line(50, 550, 500, 50);

  stroke(225, 175, 55);
  line(250, 0, 550, 600);
}
