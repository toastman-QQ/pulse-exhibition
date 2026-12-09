ArrayList<BgRect> bgRects = new ArrayList<BgRect>();
ArrayList<GiantStar> giantStars = new ArrayList<GiantStar>();
ArrayList<StarParticle> particles = new ArrayList<StarParticle>();

float globalHue = 0; 
int clickCount = 0; // 新增：點擊計數器

void setup() {
  size(1000, 1000); 
  // 設定為 HSB 模式：色相(360)、飽和度(100)、亮度(100)、透明度(100)[cite: 4]
  colorMode(HSB, 360, 100, 100, 100); 
  rectMode(CENTER); 
}

void draw() {
  // 讓眼睛舒服且不搶主角風采的背景底色[cite: 4]
  background(globalHue, 60, 20); 
  
  if (frameCount % 3 == 0) {
    bgRects.add(new BgRect());
  }
  
  // 色相不斷循環 (0~360) 遞進[cite: 4]
  globalHue = (globalHue + 1) % 360; 
  
  for (int i = bgRects.size() - 1; i >= 0; i--) {
    BgRect r = bgRects.get(i);
    r.update();
    r.display(globalHue);
    if (r.isOffScreen()) {
      bgRects.remove(i);
    }
  }
  
  for (int i = giantStars.size() - 1; i >= 0; i--) {
    GiantStar gs = giantStars.get(i);
    gs.update();
    gs.display();
    
    if (gs.reachedTarget) {
      // 根據星星的屬性決定要炸出幾圈星環
      int rings = gs.isSuperGiant ? 3 : 1; 
      explodeStars(gs.targetX, gs.targetY, rings); 
      giantStars.remove(i);                 
    }
  }
  
  // 逐幀改變變數以產生動畫[cite: 4]
  for (int i = particles.size() - 1; i >= 0; i--) {
    StarParticle sp = particles.get(i);
    sp.update();
    sp.display();
    
    if (sp.alpha <= 0) {
      particles.remove(i);
    }
  }
}

void mousePressed() {
  clickCount++; // 每次點擊增加計數
  
  if (clickCount >= 5) {
    // 點擊滿 5 次，產生超巨型星星 (isSuperGiant = true)
    giantStars.add(new GiantStar(mouseX, mouseY, true));
    clickCount = 0; // 重新累計
  } else {
    // 否則產生一般巨型星星 (isSuperGiant = false)
    giantStars.add(new GiantStar(mouseX, mouseY, false));
  }
}

// 根據傳入的環數 (numRings) 產生擴散星星
void explodeStars(float x, float y, int numRings) {
  for (int ring = 1; ring <= numRings; ring++) {
    int numStars = ring * 6;     
    float expandSpeed = ring * 3; 
    
    float orbitSpeed = (ring % 2 == 0 ? 0.02 : -0.02) * (4 - ring);
    
    for (int i = 0; i < numStars; i++) {
      float orbitAngle = TWO_PI / numStars * i;
      particles.add(new StarParticle(x, y, orbitAngle, expandSpeed, orbitSpeed));
    }
  }
}

void drawStar(float x, float y, float radius1, float radius2, int npoints) {
  float angle = TWO_PI / npoints;
  float halfAngle = angle / 2.0;
  beginShape();
  for (float a = 0; a < TWO_PI; a += angle) {
    float sx = x + cos(a) * radius2;
    float sy = y + sin(a) * radius2;
    vertex(sx, sy);
    sx = x + cos(a + halfAngle) * radius1;
    sy = y + sin(a + halfAngle) * radius1;
    vertex(sx, sy);
  }
  endShape(CLOSE);
}

// ================= 物件導向類別定義 =================

class BgRect {
  float x, y, w, h, vx;
  
  BgRect() {
    x = width / 2;           
    y = random(height);      
    w = random(20, 80);      
    h = random(100, 500);    
    
    if (random(1) > 0.5) {
      vx = random(3, 8);
    } else {
      vx = -random(3, 8);
    }
  }
  
  void update() { x += vx; }
  
  void display(float currentHue) {
    noStroke();
    fill(currentHue, 80, 90, 40); 
    rect(x, y, w, h);
  }
  
  boolean isOffScreen() { return (x < -w || x > width + w); }
}

class GiantStar {
  float x, y, targetX, targetY, vx, vy;
  float angle = 0;
  float rotSpeed = 0.05; 
  boolean reachedTarget = false;
  float speed;      
  boolean isSuperGiant; // 新增：判斷是否為超巨型星星
  float innerRadius, outerRadius; // 星星大小參數
  
  GiantStar(float tx, float ty, boolean superGiant) {
    targetX = tx;
    targetY = ty;
    isSuperGiant = superGiant;
    
    // 根據是否為超巨型星星設定不同參數
    if (isSuperGiant) {
      speed = 5;             // 速度較慢，更有壓迫感
      innerRadius = 80;      // 體積放大兩倍
      outerRadius = 200;
    } else {
      speed = 8;             // 一般速度
      innerRadius = 40;      // 預設大小
      outerRadius = 100;
    }
    
    float spawnAngle = radians(-45); 
    float dist = width * 1.2; 
    x = targetX + dist * cos(spawnAngle);
    y = targetY + dist * sin(spawnAngle);
    
    float d = dist(x, y, targetX, targetY);
    vx = (targetX - x) / d * speed;
    vy = (targetY - y) / d * speed;
  }
  
  void update() {
    x += vx;
    y += vy;
    angle -= rotSpeed; 
    
    if (dist(x, y, targetX, targetY) < speed) {
      reachedTarget = true;
    }
  }
  
  void display() {
    pushMatrix();
    translate(x, y);
    rotate(angle);
    fill(0, 0, 100);     
    stroke(0);           
    strokeWeight(3);
    // 使用變數繪製星星大小
    drawStar(0, 0, innerRadius, outerRadius, 5); 
    popMatrix();
  }
}

class StarParticle {
  float cx, cy;          
  float radius = 0;      
  float orbitAngle;      
  float expandSpeed;     
  float orbitSpeed;      
  
  float selfAngle = 0;   
  float selfRotSpeed;    
  float alpha = 100; 
  
  StarParticle(float centerX, float centerY, float oAngle, float eSpeed, float oSpeed) {
    cx = centerX;
    cy = centerY;
    orbitAngle = oAngle;
    expandSpeed = eSpeed;
    orbitSpeed = oSpeed;
    selfRotSpeed = random(-0.2, 0.2); 
  }
  
  void update() {
    radius += expandSpeed;       // 逐幀增加半徑[cite: 4]
    orbitAngle += orbitSpeed;    // 逐幀改變公轉角度[cite: 4]
    selfAngle += selfRotSpeed;   
    alpha -= 1.2;                // 隨時間逐漸淡出[cite: 4]
  }
  
  void display() {
    float x = cx + cos(orbitAngle) * radius;
    float y = cy + sin(orbitAngle) * radius;
    
    pushMatrix();
    translate(x, y);
    rotate(selfAngle); 
    noStroke();
    fill(0, 0, 100, alpha); 
    drawStar(0, 0, 10, 25, 5); 
    popMatrix();
  }
}
