
// Erosion — 侵蝕

// false：動畫預覽
// true：輸出影片影格
boolean exportVideo = true;

// 粒子數量
int num = 2000;

// 宣告粒子陣列
float[] x = new float[num];
float[] y = new float[num];
float[] s = new float[num];
float[] speed = new float[num];
float[] phase = new float[num];
float[] tone = new float[num];

void setup() {
  size(600, 600);
  smooth(8);
  frameRate(60);

  randomSeed(81);

  // 初始化陣列
  for (int i = 0; i < num; i++) {

    float a = random(TWO_PI);
    float r = sqrt(random(1));

    x[i] = cos(a) * 180 * r;
    y[i] = sin(a) * 205 * r;

    s[i] = random(1.5, 4.5);
    speed[i] = random(18, 40);
    phase[i] = random(TWO_PI);
    tone[i] = random(120, 190);
  }
}

void draw() {
  background(16, 22, 25);

  translate(width/2, height/2);

  // 15秒為一個動畫週期
  float t = ((frameCount-1)/60.0) % 15;

  // 燃燒界線由上往下移動
  float burn = -240
    + 480 * constrain((t-2)/11.0, 0, 1);

  noStroke();

  // 逐一讀取粒子陣列
  for (int i = 0; i < num; i++) {

    // 產生不規則的燃燒界線
    float edge = burn
      + 16*sin(x[i]*0.035+t*0.8);

    float d = edge - y[i];

    // 粒子的微幅律動
    float px = x[i]
      + 3*sin(t*1.7+phase[i]);

    float py = y[i]
      + 3*cos(t*1.5+phase[i]);

    float size = s[i];

    // 階段一：尚未受到侵蝕
    if (d < -12) {

      fill(104, tone[i], 158, 210);

    }

    // 階段二：正在燃燒
    else if (d < 12) {

      fill(255, 155, 77, 240);
      size *= 1.35;

    }

    // 階段三：化為灰燼與煙霧
    else {

      float age = (d-12)/43.6;

      // 灰燼左右飄散
      px += sin(age*1.7+phase[i])
        * age * 10 + age*7;

      // 煙霧向上飄移
      py -= age * speed[i];

      // 粒子逐漸擴散
      size *= 1 + age*0.22;

      // 透明度逐漸降低
      float alpha = max(0, 165-age*23);

      fill(169, 174, 177, alpha);
    }

    ellipse(px, py, size, size);
  }

  // 影片輸出功能
  if (exportVideo) {

    saveFrame("output/####.png");

    if (frameCount >= 900) {
      exit();
    }
  }
}
