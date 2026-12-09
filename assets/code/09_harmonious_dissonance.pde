
import java.io.File;

boolean recording = true;

int recordFrame = 0;
String outputPath;

// 網格數量
int rows = 40;
int cols = 40;

// 音源數量
int sourceCount = 2;

// 線條位置陣列
float[][] x = new float[rows][cols];
float[][] y = new float[rows][cols];

// 線條角度與長度
float[][] angle = new float[rows][cols];
float[][] length = new float[rows][cols];

// 線條顏色與透明度
color[][] lineColor = new color[rows][cols];
float[][] alpha = new float[rows][cols];

// 聲波干涉陣列
float[][] interference = new float[rows][cols];

// 音源位置陣列
float[] sourceX = new float[sourceCount];
float[] sourceY = new float[sourceCount];

// 音源振動頻率
float[] frequency = {
  6.0, 6.5
};

// 聲波空間頻率
float waveNumber = 0.072;

// 線條扭曲程度
float distortion = 1.8;

// 線條長度
float minLength = 3;
float maxLength = 20;

// 線條粗細
float lineWeight = 2.2;

// 時間與動畫速度
float t = 0;
float speed = 1.0;

// 背景顏色
color navy = #101C30;


void setup() {

  size(800, 800);
  frameRate(60);
  strokeCap(ROUND);

  // 建立錄影資料夾
  outputPath = sketchPath("output10");

  File folder = new File(outputPath);

  if (!folder.exists()) {
    folder.mkdirs();
  }

  println("儲存位置：" + outputPath);

  // 初始化線條網格
  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {

      x[i][j] = j * 20 + 10;
      y[i][j] = i * 20 + 10;

      angle[i][j] = 0;
      length[i][j] = minLength;

      interference[i][j] = 0;
      alpha[i][j] = 255;
    }
  }
}


void draw() {

  background(navy);

  updateSources();
  updateInterference();
  drawField();

  // 連續拍攝每一幀
  if (recording) {

    // 避免覆蓋原有圖片
    while (new File(
      outputPath,
      nf(recordFrame, 6) + ".png"
    ).exists()) {

      recordFrame++;
    }

    saveFrame(
      outputPath + "/" +
      nf(recordFrame, 6) + ".png"
    );

    recordFrame++;

    // 每60張顯示一次進度
    if (recordFrame % 60 == 0) {
      println("目前影格編號：" + recordFrame);
    }
  }

  // 更新時間
  t += speed / 60.0;
}


// 函數一：更新音源位置

void updateSources() {

  // 第一個音源
  sourceX[0] =
    250 + sin(t) * 81.25;

  sourceY[0] =
    400 + cos(t * 0.8) * 128.57;

  // 第二個音源
  sourceX[1] =
    550 + cos(t * 0.7) * 81.25;

  sourceY[1] =
    400 + sin(t * 0.9) * 128.57;
}


// 函數二：計算聲波干涉

void updateInterference() {

  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {

      // 計算與第一個音源的距離
      float d1 = dist(
        x[i][j],
        y[i][j],
        sourceX[0],
        sourceY[0]
      );

      // 計算與第二個音源的距離
      float d2 = dist(
        x[i][j],
        y[i][j],
        sourceX[1],
        sourceY[1]
      );

      // 第一個音源的聲波
      float wave1 = sin(
        d1 * waveNumber
        - t * frequency[0]
      );

      // 第二個音源的聲波
      float wave2 = sin(
        d2 * waveNumber
        - t * frequency[1]
      );

      // 聲波疊加
      float v = (wave1 + wave2) / 2.0;

      interference[i][j] = v;

      // 干涉振幅
      float amplitude = abs(v);

      // 線條角度
      angle[i][j] = atan2(
        y[i][j] - sourceY[0],
        x[i][j] - sourceX[0]
      ) + v * distortion;

      // 線條長度
      length[i][j] = lerp(
        minLength,
        maxLength,
        amplitude
      );

      // 線條顏色
      float r = 150 + wave1 * 65;
      float g = 175 + wave2 * 35;
      float b = 210;

      lineColor[i][j] = color(r, g, b);

      // 線條透明度
      alpha[i][j] =
        255 * (0.18 + amplitude * 0.82);
    }
  }
}


// 函數三：繪製所有線條

void drawField() {

  strokeWeight(lineWeight);

  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {

      pushMatrix();

      translate(x[i][j], y[i][j]);

      rotate(angle[i][j]);

      stroke(
        lineColor[i][j],
        alpha[i][j]
      );

      float len = length[i][j];

      line(
        -len / 2, 0,
         len / 2, 0
      );

      popMatrix();
    }
  }
}


// 按下 R 鍵開始或停止連續拍攝

void keyPressed() {

  if (key == 'r' || key == 'R') {

    recording = !recording;

    if (recording) {

      println("開始連續拍攝");
      println("儲存位置：" + outputPath);

    } else {

      println("停止連續拍攝");
      println("下一個影格編號：" + recordFrame);
    }
  }
}
