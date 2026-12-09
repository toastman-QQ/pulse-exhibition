
// Fracture — 裂痕
// false：動畫預覽
// true：輸出影片影格
boolean exportVideo = true;

void setup() {
  size(600, 600);
  smooth(8);
  frameRate(60);
}

void draw() {
  background(21, 20, 23);

  float t = ((frameCount - 1) / 60.0) % 15;

  // 控制破碎及修復的程度
  float damage = transition(2, 6, t)
    * (1 - transition(8, 13, t));

  float healing = transition(8, 13, t);

  translate(width/2, height/2);

  // 雙層迴圈：建立幾何圖形
  for (int y = -8; y <= 8; y++) {
    for (int x = -8; x <= 8; x++) {

      float r = sqrt(x*x + y*y);

      if (r > 8.5) {
        continue;
      }

      float a = atan2(y, x);

      // 每個碎片具有固定的差異
      float seed = sin(x*12.9898 + y*78.233)
        * 43758.5453;

      float n = seed - floor(seed);

      // 判斷裂痕的位置
      boolean crack =
        abs(x - 0.65*y - 0.7*sin(y*0.9)) < 1;

      // 控制碎片向外散開
      float shift = damage * (20 + 85*n);

      float px = x*24 + cos(a)*shift;
      float py = y*24 + sin(a)*shift;

      pushMatrix();

      translate(px, py);

      // 破碎時產生旋轉
      rotate(damage*(n-0.5)*2.3
        + 0.03*sin(t*2+r));

      // 色彩由米灰色轉為暗紅色
      float k = constrain(
        damage*0.8 + (crack ? 0.65 : 0.08),
        0, 1);

      color normal = color(195, 187, 174);
      color injured = color(142, 37, 48);

      fill(lerpColor(normal, injured, k));
      noStroke();

      // 碎片大小變化
      float s = 20 - damage*8*n;

      rectMode(CENTER);
      rect(0, 0, s, s);

      popMatrix();
    }
  }

  // 金色修復線條
  noFill();
  strokeWeight(1.6);
  stroke(225, 190, 125, healing*230);

  beginShape();

  for (int y = -8; y <= 8; y++) {

    float x = 0.65*y + 0.7*sin(y*0.9);

    vertex(x*24, y*24);
  }

  endShape();

  // 迴圈：繪製象徵修復的縫合線
  for (int i = -5; i <= 5; i++) {

    float y = i*30;

    float x = 0.65*y
      + 0.7*sin(y/24*0.9)*24;

    line(x-12, y+7, x+12, y-7);
  }

  // 影片輸出功能
  if (exportVideo) {

    saveFrame("output/####.png");

    if (frameCount >= 900) {
      exit();
    }
  }
}

// 控制動畫的平滑過渡
float transition(float start, float end, float t) {

  float k = constrain(
    (t-start)/(end-start), 0, 1);

  return k*k*(3-2*k);
}
