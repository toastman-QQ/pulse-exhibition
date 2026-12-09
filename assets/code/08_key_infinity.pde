boolean recording = false;

int layers = 26;
int amount = 28;

float twist = 5.0;
float maxRadius = 630;

// 整體旋轉
float rotation = 0;
float speed = -0.0005;

// 時間與振動速度
float time = 0;
float timeSpeed = 1.0;

// 共振強度
float strength = 0.8;

// 泛音殘影強度
float echo = 0.5;
int echoCount = 3;

// 聲波設定
int waveCount = 7;
float waveSpeed = 0.28;
float waveRadius = 570;

// 一維陣列
float[] radius = new float[layers + 1];
float[] offset = new float[layers + 1];
float[] phaseOffset = new float[layers];

// 二維陣列
// 儲存每個琴鍵的振動程度
float[][] vibration = new float[layers][amount];

// 儲存每個琴鍵的角度偏移
float[][] displacement = new float[layers][amount];

// 黑鍵排列：兩個黑鍵、三個黑鍵
boolean[] blackPattern = {
  true, true, false,
  true, true, true, false
};


void setup() {

  size(800, 800);
  frameRate(60);
  smooth(4);
  noStroke();

  // 建立螺旋半徑與角度
  for (int i = 0; i <= layers; i++) {

    float p = float(i) / layers;

    radius[i] = maxRadius * pow(p, 2.2);
    offset[i] = p * twist;
  }

  // 設定每一圈的相位差
  for (int i = 0; i < layers; i++) {

    phaseOffset[i] = i * 0.65;
  }
}


void draw() {

  background(0);

  pushMatrix();

  translate(width / 2, height / 2);

  // 整體逆時針旋轉
  rotate(rotation);

  // 更新琴鍵振動
  updateVibration();

  // 從外圈向內圈繪製
  for (int i = layers - 1; i >= 0; i--) {

    // 繪製泛音殘影
    for (int j = 0; j < amount; j++) {

      drawEcho(i, j);
    }

    // 繪製白鍵
    for (int j = 0; j < amount; j++) {

      drawWhiteKey(i, j);
    }

    // 繪製黑鍵
    for (int j = 0; j < amount; j++) {

      if (blackPattern[j % 7]) {

        drawBlackKey(i, j);
      }
    }
  }

  // 繪製向外擴散的聲波
  drawSoundWaves();

  popMatrix();

  // 更新旋轉
  rotation += speed;

  // 更新時間
  time += timeSpeed / 60.0;

  // 儲存動畫影格
  if (recording) {

    saveFrame("output8/######.png");
  }
}


// 函數一：更新琴鍵振動

void updateVibration() {

  for (int i = 0; i < layers; i++) {

    for (int j = 0; j < amount; j++) {

      // 基礎聲波
      float wave = sin(
        time * 5
        - phaseOffset[i]
        + j * 0.23
      );

      // 共振效果
      float resonance = pow(
        (1 + sin(
          time * 8
          - i * 0.45
          + j * 0.8
        )) / 2,
        5
      );

      // 儲存琴鍵振動程度
      vibration[i][j] = constrain(
        strength * (
          0.28 * (wave + 1)
          + 0.28 * resonance
        ),
        0,
        0.85
      );

      // 琴鍵左右扭曲
      displacement[i][j] = sin(
        time * 4
        - i * 0.6
        + j * 0.3
      ) * 0.055 * strength;
    }
  }
}


// 函數二：繪製白鍵

void drawWhiteKey(int i, int j) {

  float unit = TWO_PI / amount;

  float a1 = unit * j;
  float a2 = unit * (j + 1);

  // 琴鍵之間的細縫
  float gap = unit * 0.035;

  float r1 = radius[i];
  float r2 = radius[i + 1];

  float length = r2 - r1;

  // 根據振動程度改變琴鍵長度
  r2 = r1 + length *
    (1 - vibration[i][j]);

  noStroke();
  fill(255);

  drawKey(
    i,
    a1 + gap,
    a2 - gap,
    r1,
    r2,
    displacement[i][j]
  );
}


// 函數三：繪製黑鍵

void drawBlackKey(int i, int j) {

  float unit = TWO_PI / amount;

  float center = unit * (j + 1);

  // 黑鍵寬度
  float keyWidth = unit * 0.27;

  float r1 = radius[i];
  float r2 = radius[i + 1];

  // 黑鍵長度為白鍵原始長度的62%
  float length = (r2 - r1) * 0.62;

  // 黑鍵跟隨白鍵振動
  length *= 1 - vibration[i][j] * 0.7;

  // 取相鄰兩個白鍵的平均偏移
  float shift = (
    displacement[i][j]
    + displacement[i][(j + 1) % amount]
  ) / 2;

  noStroke();
  fill(0);

  drawKey(
    i,
    center - keyWidth,
    center + keyWidth,
    r1,
    r1 + length,
    shift
  );
}


// 函數四：繪製泛音殘影

void drawEcho(int i, int j) {

  float unit = TWO_PI / amount;

  float a1 = unit * j;
  float a2 = unit * (j + 1);

  float gap = unit * 0.035;

  float r1 = radius[i];
  float r2 = radius[i + 1];

  float length = r2 - r1;

  // 由遠至近繪製多層殘影
  for (int h = echoCount; h >= 1; h--) {

    float echoR1 =
      r1 + h * length * 0.09;

    float echoR2 =
      r1
      + length * (1 - vibration[i][j])
      + h * length * 0.12;

    // 避免殘影內外半徑顛倒
    echoR2 = max(echoR1, echoR2);

    float shift =
      displacement[i][j] + h * 0.035;

    // 越遠的殘影越透明
    float alpha = 255 * echo * 0.13 / h;

    noStroke();
    fill(255, alpha);

    drawKey(
      i,
      a1 + gap,
      a2 - gap,
      echoR1,
      echoR2,
      shift
    );
  }
}


// 函數五：繪製螺旋琴鍵形狀

void drawKey(
  int i,
  float a1,
  float a2,
  float r1,
  float r2,
  float shift
) {

  beginShape();

  // 外側弧線
  for (int k = 0; k <= 12; k++) {

    float a = lerp(
      a1,
      a2,
      k / 12.0
    );

    a += offset[i + 1] + shift;

    vertex(
      cos(a) * r2,
      sin(a) * r2
    );
  }

  // 內側弧線
  for (int k = 12; k >= 0; k--) {

    float a = lerp(
      a1,
      a2,
      k / 12.0
    );

    a += offset[i] + shift;

    vertex(
      cos(a) * r1,
      sin(a) * r1
    );
  }

  endShape(CLOSE);
}


// 函數六：繪製聲波

void drawSoundWaves() {

  noFill();

  for (int h = 0; h < waveCount; h++) {

    // 每一道聲波具有不同的相位
    float progress = (
      time * waveSpeed
      + float(h) / waveCount
    ) % 1.0;

    // 聲波從中心向外擴散
    float rad = 12 + progress * waveRadius;

    // 聲波越遠越透明
    float alpha =
      (1 - progress) * 115 * strength;

    stroke(180, constrain(alpha, 0, 255));
    strokeWeight(1.5);

    beginShape();

    for (int k = 0; k <= 240; k++) {

      float a = map(
        k,
        0,
        240,
        0,
        TWO_PI
      );

      // 第一層聲波振動
      float wave1 =
        strength
        * (1 - progress)
        * 10
        * sin(
          a * 18
          - time * 9
          + h
        );

      // 第二層聲波振動
      float wave2 =
        strength
        * 5
        * sin(
          a * 7
          + time * 3
        );

      // 疊加兩種不同頻率的聲波
      float rr = rad + wave1 + wave2;

      vertex(
        cos(a) * rr,
        sin(a) * rr
      );
    }

    endShape(CLOSE);
  }

  noStroke();
}


// 按下R鍵開始或停止錄影

void keyPressed() {

  if (key == 'r' || key == 'R') {

    recording = !recording;

    if (recording) {

      println("開始錄影");

    } else {

      println("停止錄影");
    }
  }
}
