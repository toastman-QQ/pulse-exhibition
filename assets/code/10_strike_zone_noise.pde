

boolean recording = false;
PGraphics trailLayer;

// 投球設定
int pitchCount = 30;
int pitchDuration = 200;  // 0.2秒

int startTime;
int totalPitches = 0;

// 軌跡設定
float trailWeight = 8;
float trailAlpha = 33;

// 儲存投球資料
PVector[] startPoints = new PVector[pitchCount];
PVector[] controlPoints = new PVector[pitchCount];
PVector[] endPoints = new PVector[pitchCount];

color[] pitchColors = new color[pitchCount];


void setup() {

  size(800, 800);
  smooth(8);
  frameRate(60);

  colorMode(HSB, 360, 100, 100, 255);

  // 建立永久保存軌跡的圖層
  trailLayer = createGraphics(width, height);

  trailLayer.beginDraw();
  trailLayer.clear();
  trailLayer.colorMode(HSB, 360, 100, 100, 255);
  trailLayer.endDraw();

  createPitches();

  startTime = millis();
}


// 控制錄影

void keyPressed() {

  if (key == 'r' || key == 'R') {

    recording = !recording;

    println("Recording: " + recording);
  }
}


void draw() {

  background(#17202B);

  // 更新投球進度
  updatePitches();

  // 顯示所有已完成的軌跡
  image(trailLayer, 0, 0);

  // 計算目前投球進度
  float progress = constrain(
    (millis() - startTime) / float(pitchDuration),
    0, 1
  );

  // 繪製正在進行的30條軌跡
  drawAllPitches(progress);

  // 繪製中央好球帶
  drawStrikeZone();

  // 錄影：放在draw()的最後面
  if (recording) {
    saveFrame("output6/#####.png");
  }
}


// 函數一：繪製好球帶

void drawStrikeZone() {

  float zoneW = 260;
  float zoneH = 320;

  float x = width / 2.0 - zoneW / 2;
  float y = height / 2.0 - zoneH / 2;

  noFill();
  stroke(#FFFFFF);
  strokeWeight(2);

  rectMode(CORNER);
  rect(x, y, zoneW, zoneH);

  // 九宮格輔助線
  stroke(#FFFFFF, 65);
  strokeWeight(1);

  for (int i = 1; i < 3; i++) {

    line(
      x + zoneW * i / 3,
      y,
      x + zoneW * i / 3,
      y + zoneH
    );

    line(
      x,
      y + zoneH * i / 3,
      x + zoneW,
      y + zoneH * i / 3
    );
  }
}


// 函數二：隨機產生投球起點

PVector randomStartPoint() {

  int side = int(random(4));

  // 左側
  if (side == 0) {
    return new PVector(0, random(height));
  }

  // 右側
  else if (side == 1) {
    return new PVector(width, random(height));
  }

  // 上方
  else if (side == 2) {
    return new PVector(random(width), 0);
  }

  // 下方
  else {
    return new PVector(random(width), height);
  }
}


// 函數三：同時產生30顆球

void createPitches() {

  for (int i = 0; i < pitchCount; i++) {

    // 起點：畫面四周
    startPoints[i] = randomStartPoint();

    // 終點：整個畫面隨機
    endPoints[i] = new PVector(
      random(width),
      random(height)
    );

    // 控制點：決定曲線彎曲方向
    controlPoints[i] = new PVector(
      random(width),
      random(height)
    );

    // 隨機色彩
    pitchColors[i] = color(
      random(360),
      random(65, 100),
      random(75, 100)
    );
  }
}


// 函數四：計算貝茲曲線上的位置

PVector getCurvePoint(int index, float t) {

  PVector a = startPoints[index];
  PVector b = controlPoints[index];
  PVector c = endPoints[index];

  float u = 1 - t;

  float x =
    u * u * a.x +
    2 * u * t * b.x +
    t * t * c.x;

  float y =
    u * u * a.y +
    2 * u * t * b.y +
    t * t * c.y;

  return new PVector(x, y);
}


// 函數五：繪製單一投球軌跡

void drawTrajectory(int index, float progress) {

  noFill();

  stroke(pitchColors[index], trailAlpha);
  strokeWeight(trailWeight);
  strokeCap(ROUND);

  beginShape();

  for (int j = 0; j <= 60; j++) {

    float t = progress * j / 60.0;

    PVector p = getCurvePoint(index, t);

    vertex(p.x, p.y);
  }

  endShape();
}


// 函數六：繪製所有正在投出的球

void drawAllPitches(float progress) {

  for (int i = 0; i < pitchCount; i++) {

    drawTrajectory(i, progress);
  }
}


// 函數七：永久保存完成的投球軌跡

void saveTrajectories() {

  trailLayer.beginDraw();

  trailLayer.noFill();
  trailLayer.strokeWeight(trailWeight);
  trailLayer.strokeCap(ROUND);

  for (int i = 0; i < pitchCount; i++) {

    trailLayer.stroke(
      pitchColors[i],
      trailAlpha
    );

    trailLayer.beginShape();

    for (int j = 0; j <= 60; j++) {

      float t = j / 60.0;

      PVector p = getCurvePoint(i, t);

      trailLayer.vertex(p.x, p.y);
    }

    trailLayer.endShape();
  }

  trailLayer.endDraw();

  totalPitches += pitchCount;
}


// 函數八：控制投球時間及無限循環

void updatePitches() {

  int now = millis();

  while (now - startTime >= pitchDuration) {

    // 保存上一批30條完整軌跡
    saveTrajectories();

    // 產生下一批30顆球
    createPitches();

    // 更新投球時間
    startTime += pitchDuration;
  }
}
