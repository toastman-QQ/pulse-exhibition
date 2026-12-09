ArrayList<Particle> particles = new ArrayList<Particle>();
ArrayList<Obstacle> obstacles = new ArrayList<Obstacle>();
ArrayList<Ring> rings = new ArrayList<Ring>(); 

void setup() {
  size(800, 800);
  colorMode(HSB, 360, 100, 100, 100); // 更改色彩模式為 HSB
  
  // 產生 4x4 共 16 個障礙物
  for (int i = 0; i < 4; i++) {
    for (int j = 0; j < 4; j++) {
      float obsX = i * 200 + 100;
      float obsY = j * 200 + 100;
      obstacles.add(new Obstacle(obsX, obsY, 60)); 
    }
  }
  
  // 初始生成 2000 個粒子，同時避開障礙物內部空間
  for(int i = 0; i < 2000; i++){
    float px, py;
    boolean inside;
    do {
      px = random(width);
      py = random(height);
      inside = false;
      // 檢查此隨機座標是否落在任何障礙物內
      for (Obstacle obs : obstacles) {
        if (obs.isColliding(px, py)) {
          inside = true;
          break;
        }
      }
    } while (inside); // 若在內部，則重新取亂數
    
    particles.add(new Particle(px, py));
  }
}

void draw() {
  // 巢狀迴圈繪製左上到右下顏色變化的方格背景
  noStroke();
  rectMode(CORNER);
  float timeOffset = frameCount * 0.5; // 控制顏色移動的速度
  for (int x = 0; x < width; x += 40) {
    for (int y = 0; y < height; y += 40) {
      // 結合 x, y 座標與時間來產生對角線推移的色相
      float hueVal = (x * 0.2 + y * 0.2 - timeOffset) % 360;
      if (hueVal < 0) hueVal += 360;
      // 將飽和度設為 60，亮度設為 20(深色底)，讓眼睛舒服
      fill(hueVal, 60, 20); 
      rect(x, y, 40, 40);
    }
  }
  // 繪製所有障礙物
  for (Obstacle obs : obstacles) {
    obs.display();
  }
  // 更新並繪製所有粒子
  for(Particle p : particles){
    p.update();
    p.display();
  }
  // 更新並繪製所有擴散圓環 (逐幀改變變數以產生動畫)
  for (int i = rings.size() - 1; i >= 0; i--) {
    Ring r = rings.get(i);
    r.update();
    r.display();
    if (r.alpha <= 0) {
      rings.remove(i);
    }
  }
}
// 當滑鼠點擊時觸發
void mousePressed() {
  float timeOffset = frameCount * 2;
  float targetHue = (mouseX * 0.2 + mouseY * 0.2 - timeOffset) % 360;
  if (targetHue < 0) targetHue += 360;
  // 在滑鼠位置產生一個新的擴散圓環，並傳入計算好的色相
  rings.add(new Ring(mouseX, mouseY, targetHue));
}
// 擴散圓環的物件藍圖
class Ring {
  float x, y, radius, alpha, hue;
  
  Ring(float startX, float startY, float currentHue) {
    x = startX; y = startY; hue = currentHue;
    radius = 0; alpha = 100;
  }
  
  void update() {
    radius += 13;   // 圓環向外擴散的速度
    alpha -= 1.5;   // 圓環淡出的速度
  }
  
  void display() {
    noFill(); 
    strokeWeight(4); 
    // 使用與背景相同的色相，但將亮度調高至 90，產生明亮感
    stroke(hue, 60, 90, alpha); 
    circle(x, y, radius);
  }
}
// 障礙物類別
class Obstacle {
  float x, y, size;
  
  Obstacle(float startX, float startY, float s) {
    x = startX; y = startY; size = s;
  }
  
  void display() {
    // 取得目前的動態時間差
    float timeOffset = frameCount * 0.5;
    // 計算該障礙物所在位置當下的背景色相
    float targetHue = (x * 0.2 + y * 0.2 - timeOffset) % 360;
    if (targetHue < 0) targetHue += 360;
    
    noStroke();
    rectMode(CENTER);
    
    // 將方塊拆分成多層逐漸縮小的同心正方形來產生漸層
    int steps = 15;
    for (int i = 0; i < steps; i++) {
      float currentSize = map(i, 0, steps - 1, size, 0);
      float ratio = (float)i / (steps - 1);  // 0 代表最外緣，1 代表最中心
      // 使用 HSB 色彩模式來讓顏色規律且平滑地變化[cite: 1]
      // 最外圍是白色 (飽和度 0，亮度 100)
      // 最內部是背景的明亮版 (飽和度 60，亮度從背景的 20 提升到較亮的 80)
      float currentSat = map(ratio, 0, 1, 0, 60);
      float currentBri = map(ratio, 0, 1, 100, 80);
      
      fill(targetHue, currentSat, currentBri);
      rect(x, y, currentSize, currentSize);
    }
  }
  // 檢查座標是否落入障礙物範圍內
  boolean isColliding(float px, float py) {
    float halfSize = size / 2;
    return px > x - halfSize && px < x + halfSize && py > y - halfSize && py < y + halfSize;
  }
}

class Particle {
  float x, y, vx, vy;
  
  Particle(float startX, float startY){
    x = startX; y = startY;
  }
  
  void update() {
    float dx = mouseX - x;
    float dy = mouseY - y;
    float dist = dist(mouseX, mouseY, x, y);
    // 系統本身的混沌自然力場
    vx += noise(x * 0.01, y * 0.01) * 0.005 - 0.0005;
    vy += noise(x * 0.01 + 100, y * 0.01) * 0.005 - 0.0005;
    
    // 加入 mousePressed 判斷，若滑鼠靠近且點擊，粒子將受到強烈的排斥擾動
    if(mousePressed && dist < 200){
      vx -= dx * 0.01;
      vy -= dy * 0.01;
    }
    
    // 碰撞偵測預判與防呆機制
    // 防呆：檢查粒子目前是否已經卡在方塊內，若有則強制往外推擠
    boolean stuck = false;
    for (Obstacle obs : obstacles) {
      if (obs.isColliding(x, y)) {
        x += (x > obs.x) ? 3 : -3;
        y += (y > obs.y) ? 3 : -3;
        stuck = true;
        break;
      }
    }
    
    // 若沒有卡住，才進行下一步的碰撞預判與移動
    if (!stuck) {
      float nextX = x + vx;
      float nextY = y + vy;
      boolean collided = false;
      
      for (Obstacle obs : obstacles) {
        if (obs.isColliding(nextX, nextY)) {
          collided = true;
          break;
        }
      }
      
      if (collided) {
        vx *= -0.5;
        vy *= -0.5;
      } else {
        x += vx; 
        y += vy;
      }
    }
    
    // 加上空氣阻力限制速度
    vx *= 0.98; vy *= 0.98;
    
    // 如果超出邊界，則從另一端重新出現
    if(x < 0) x = width; if(x > width) x = 0;
    if(y < 0) y = height; if(y > height) y = 0;
  }
  
  void display() {
    noStroke();
    fill(0, 0, 100, 80); 
    circle(x, y, 3);
  }
}
