
void setup() {
  size(600, 600);
  smooth(8);
  frameRate(60);
}

void draw() {
  background(19, 14, 29);

  float t = frameCount / 60.0;
  float p = beat(t);

  translate(width/2, height/2);

  waves(t);
  flower(t, p);

  // 中心跳動的圓形
  noStroke();
  fill(255, 180, 199, 210);
  ellipse(0, 0, 24 + 32*p, 24 + 32*p);

  // 儲存每一張動畫影格
  saveFrame("output/####.png");

  // 輸出900張圖片後自動停止
  if (frameCount >= 900) {
    exit();
  }
}

// 函式一：控制心跳節奏
float beat(float t) {
  float q = t % 1.2;

  return exp(-sq((q-0.18)/0.075))
    + 0.55*exp(-sq((q-0.39)/0.09));
}

// 函式二：繪製向外擴散的波紋
void waves(float t) {
  noFill();
  strokeWeight(1.3);

  for (int i = 0; i < 5; i++) {
    float u = (t/1.2 + i/5.0) % 1;

    stroke(220, 115, 160, 100*(1-u));

    float r = 65 + 205*u;

    ellipse(0, 0, 2*r, 2*r);
  }
}

// 函式三：繪製抽象花瓣曲線
void flower(float t, float p) {
  noFill();
  strokeWeight(1.5);

  for (int i = 0; i < 24; i++) {
    float k = i/23.0;

    stroke(lerpColor(
      color(123, 82, 156, 125),
      color(246, 112, 145, 205), k));

    beginShape();

    for (int j = 0; j <= 180; j++) {
      float a = TWO_PI*j/180.0;

      float r = (43 + i*4.2)*(1+0.24*p)
        + (11+i*0.65)*sin(5*a+t*0.7+i*0.12);

      float angle = a + i*0.035 + t*0.12;

      vertex(r*cos(angle), r*sin(angle));
    }

    endShape(CLOSE);
  }
}
