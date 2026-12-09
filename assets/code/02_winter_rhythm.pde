ArrayList<Particle> particles = new ArrayList<Particle>();
ArrayList<Obstacle> obstacles = new ArrayList<Obstacle>();
ArrayList<Ring> rings = new ArrayList<Ring>(); 
ArrayList<Shockwave> shockwaves = new ArrayList<Shockwave>(); // 新增：儲存方塊碰撞產生的背景擴散波

void setup() {
  size(800, 800);
  colorMode(HSB, 360, 100, 100, 100); 
  
  // 隨機為 4 個「橫列(Row)」產生截然不同的主題色系
  float[] rowHues = new float[4];
  float startingHue = random(360);
  for (int j = 0; j < 4; j++) {
    // 透過加上 j * 90 確保每個列的色相至少相差 90 度，避免色系過於相近
    rowHues[j] = (startingHue + j * 90 + random(-15, 15)) % 360; 
  }
  
  // 產生 4x4 共 16 個障礙物
  for (int i = 0; i < 4; i++) {       // i 代表欄 (直，Column)
    for (int j = 0; j < 4; j++) {     // j 代表橫列 (橫，Row)
      float obsX = i * 200 + 100;
      float obsY = j * 200 + 100;
      // 將專屬於該橫列的主題色傳入障礙物
      obstacles.add(new Obstacle(obsX, obsY, 60, rowHues[j])); 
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
      for (Obstacle obs : obstacles) {
        if (obs.isColliding(px, py)) {
          inside = true;
          break;
        }
      }
    } while (inside); 
    
    particles.add(new Particle(px, py));
  }
}

void draw() {
  noStroke();
  rectMode(CORNER);
  float timeOffset = frameCount * 0.5; 
  
  // 1. 巢狀迴圈繪製背景，並計算「碰撞擴散波」對每個方格亮度的影響
  for (int x = 0; x < width; x += 40) {
    for (int y = 0; y < height; y += 40) {
      float hueVal = (x * 0.2 + y * 0.2 - timeOffset) % 360;
      if (hueVal < 0) hueVal += 360;
      
      float baseBri = 20; // 背景原本預設的亮度 (暗色)
      float baseSat = 60; // 背景原本預設的飽和度 (稍微鮮豔)
      
      // 新增：檢查畫面上所有的碰撞擴散波
      for (Shockwave wave : shockwaves) {
        // 計算該方格中心點到波心的距離
        float d = dist(x + 20, y + 20, wave.x, wave.y);
        // 算出該方格與波的圓周半徑的差距
        float diff = abs(d - wave.radius);
        
        // 若差距小於波的影響厚度，代表波浪剛好經過這個方格
        if (diff < wave.thickness) {
          // 越靠近波的圓周，亮度加成越高 (最高加 80)。波的 alpha 越低，亮度加成也跟著變弱
          float boost = map(diff, 0, wave.thickness, 1.0 * (wave.alpha / 100.0), 0);
          baseBri += boost * 80;
          baseSat -= boost * 5;
        }
      }
      
      baseBri = min(baseBri, 100); // 確保方格亮度累加後不會超過最大值 100
      baseSat = max(baseSat, 0);
      
      fill(hueVal, baseSat, baseBri); 
      rect(x, y, 40, 40);
    }
  }
  
  for (Obstacle obs : obstacles) {
    obs.update(obstacles); 
    obs.display();
  }
  
  for(Particle p : particles){
    p.update();
    p.display();
  }
  
  for (int i = rings.size() - 1; i >= 0; i--) {
    Ring r = rings.get(i);
    r.update();
    r.display();
    if (r.alpha <= 0) {
      rings.remove(i);
    }
  }
  
  // 更新並移除已消失的背景擴散波
  for (int i = shockwaves.size() - 1; i >= 0; i--) {
    Shockwave wave = shockwaves.get(i);
    wave.update();
    if (wave.alpha <= 0) {
      shockwaves.remove(i);
    }
  }
}

void mousePressed() {
  boolean clickedObstacle = false;
  for (Obstacle obs : obstacles) {
    if (obs.isColliding(mouseX, mouseY)) {
      clickedObstacle = true;
      if (obs.isMoving) {
        obs.isMoving = false;
        obs.vx = 0;
      } else {
        obs.isMoving = true;
        obs.vx = random(1) > 0.5 ? 4 : -4; 
      }
      break; 
    }
  }

  float timeOffset = frameCount * 2;
  float targetHue = (mouseX * 0.2 + mouseY * 0.2 - timeOffset) % 360;
  if (targetHue < 0) targetHue += 360;
  rings.add(new Ring(mouseX, mouseY, targetHue));
}

// 供滑鼠點擊使用的實體發光線條圓環
class Ring {
  float x, y, radius, alpha, hue;
  
  Ring(float startX, float startY, float currentHue) {
    x = startX; y = startY; hue = currentHue;
    radius = 0; alpha = 100;
  }
  
  void update() {
    radius += 13;   
    alpha -= 1.5;     
  }
  
  void display() {
    noFill(); 
    strokeWeight(4); 
    stroke(hue, 60, 90, alpha); 
    circle(x, y, radius);
  }
}

// 新增：供方塊碰撞使用的無形背景擴散波藍圖
class Shockwave {
  float x, y, radius, alpha, thickness;
  
  Shockwave(float startX, float startY) {
    x = startX;
    y = startY;
    radius = 0;
    alpha = 100;
    thickness = 60; // 擴散波的影響厚度，約為 1.5 個方格的寬度
  }
  
  void update() {
    radius += 15; // 擴散波向外傳遞的速度
    alpha -= 4;   // 擴散波能量逐漸減弱的速度
  }
}

class Obstacle {
  float x, y, size;
  float vx;              
  boolean isMoving;      
  float baseHue;         // 儲存該方塊所屬橫列的主題色
  float hueVal;          // 儲存方塊當下的顏色色相
  
  Obstacle(float startX, float startY, float s, float h) {
    x = startX; y = startY; size = s;
    vx = 0;
    isMoving = false;
    baseHue = h;
    hueVal = h;
  }
  
  // 定義變色函式：依據所屬的主題系列產生微小的偏差變色
  void changeColorWithinTheme() {
    hueVal = (baseHue + random(-50, 50) + 360) % 360;
  }
  
  void update(ArrayList<Obstacle> others) {
    if (isMoving) {
      x += vx;
      
      // 畫面邊界碰撞反彈與同色系變色
      if (x - size / 2 < 0) {
        x = size / 2;
        vx *= -1;
        changeColorWithinTheme(); 
        shockwaves.add(new Shockwave(x, y)); // 撞擊邊緣產生背景擴散波
      } else if (x + size / 2 > width) {
        x = width - size / 2;
        vx *= -1;
        changeColorWithinTheme(); 
        shockwaves.add(new Shockwave(x, y)); // 撞擊邊緣產生背景擴散波
      }
      
      for (Obstacle other : others) {
        if (other != this) {
          boolean overlapX = abs(x - other.x) < size;
          boolean overlapY = abs(y - other.y) < size;
          
          if (overlapX && overlapY) {
            float tempVx = this.vx;
            this.vx = other.vx;
            other.vx = tempVx;
            
            this.isMoving = (this.vx != 0);
            other.isMoving = (other.vx != 0);
            
            // 撞擊其他矩形時，雙方各自在其所屬的主題列色系內變色
            this.changeColorWithinTheme();
            other.changeColorWithinTheme();
            
            // 在兩個方塊碰撞的中心點產生一個擴散波
            float midX = (x + other.x) / 2;
            float midY = (y + other.y) / 2;
            shockwaves.add(new Shockwave(midX, midY));
            
            float overlap = size - abs(x - other.x);
            if (x < other.x) {
              x -= overlap / 2;
              other.x += overlap / 2;
            } else {
              x += overlap / 2;
              other.x -= overlap / 2;
            }
          }
        }
      }
    }
  }
  
  void display() {
    noStroke();
    rectMode(CENTER);
    
    // 繪製明亮的純色方塊：色相為自帶屬性，高飽和(80)，高亮度(100)
    fill(hueVal, 80, 100);
    rect(x, y, size, size);
  }
  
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
    
    // 單純的重力與隨機左右細微擾動
    vx += random(-0.1, 0.1); 
    vy += 0.05; // 穩定重力
    
    if(mousePressed && dist < 200){
      vx -= dx * 0.01;
      vy -= dy * 0.01;
    }
    
    boolean stuck = false;
    for (Obstacle obs : obstacles) {
      if (obs.isColliding(x, y)) {
        x += (x > obs.x) ? 3 : -3;
        y += (y > obs.y) ? 3 : -3;
        stuck = true;
        break;
      }
    }
    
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
    
    // 空氣阻力
    vx *= 0.95; vy *= 0.95; 
    
    if(x < 0) x = width; if(x > width) x = 0;
    if(y < 0) y = height; if(y > height) y = 0;
  }
  
  void display() {
    noStroke();
    fill(0, 0, 100, 80); 
    circle(x, y, 3);
  }
}
