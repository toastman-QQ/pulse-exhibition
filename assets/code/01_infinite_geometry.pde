int order = 1;      
// 最高階數 9 階 (將有 262,144 個點，運算量極大)
int maxOrder = 9;   
int N;
int totalPoints;
PVector[] path;

int counter = 0;    
float pathHue = 0;  
float maxOrderStartHue = 0; // 用於記憶最高階開始繪製時的色相

// 動畫狀態機控制變數
// 0: 遞增生長, 1: 階層間停頓(新增), 2: 滿階暫停, 3: 彩色線條擴充變寬, 4: 畫面漸白, 5: 留白細線的黑色填充, 6: 黑色線條擴充, 7: 暫停後重啟
int state = 0;      
int pauseTimer = 0; 
float fadeAlpha = 0;
float expandWeight = 0; // 用於控制線條擴充時的粗細變數

void setup() {
  size(800, 800);
  // 切換為 HSB 模式，參數分別代表：色相(360)、飽和度(100)、亮度(100)、透明度(100)
  colorMode(HSB, 360, 100, 100, 100); 
  
  // 初始化第一階的曲線路徑
  calculatePath();
  background(0); // 初始背景設為黑色
}

// 每次升階時重新計算所有頂點座標
void calculatePath() {
  N = (int) pow(2, order);
  totalPoints = N * N;
  path = new PVector[totalPoints];
  
  float len = width / (float) N;
  for (int i = 0; i < totalPoints; i++) {
    path[i] = hilbertPoint(i);
    path[i].mult(len);
    path[i].add(len / 2, len / 2); // 將頂點平移至每個網格中心
  }
}

void draw() {
  // ================= 狀態 0：遞增生長與分裂 =================
  if (state == 0) {
    noFill(); 
    // 依據目前的階數動態調整線條粗細
    strokeWeight(width / (float) N * 0.4); 
    strokeCap(PROJECT); // 讓轉角保持直角的幾何感
    
    // 紀錄最高階數剛開始畫的第一個點的色相，以便擴充階段能夠完美重現漸層
    if (order == maxOrder && counter == 0) {
      maxOrderStartHue = pathHue;
    }
    
    // 調整低階線條移動速度 (使用跳幀技巧讓速度低於每幀 1 條線)
    int speed = 1; 
    if (order == 1) {
      speed = (frameCount % 15 == 0) ? 1 : 0; // 1階極慢
    } else if (order == 2) {
      speed = (frameCount % 4 == 0) ? 1 : 0;  // 2階微慢
    } else if (order == 3) speed = 1;  
    else if (order == 4) speed = 4;
    else if (order == 5) speed = 16;
    else if (order == 6) speed = 64;
    else if (order == 7) speed = 256;
    else if (order == 8) speed = 1024;
    else if (order >= 9) speed = 2048; // 9階數量龐大，維持極高速度

    // 逐幀推進繪製進度 (若 speed 為 0 則不繪製，達成降速效果)
    for (int i = 0; i < speed; i++) {
      if (counter < totalPoints - 1) {
        // 設定邊框顏色與高飽和度、高亮度
        stroke(pathHue, 80, 100); 
        line(path[counter].x, path[counter].y, path[counter+1].x, path[counter+1].y);
        
        counter++;
        // 讓色相自動從 0 重新開始循環，產生平滑的顏色漸變
        pathHue = (pathHue + 0.1) % 360; 
      } else {
        // 當前階數畫完時
        if (order < maxOrder) {
          state = 1;       // 切換至新增的「階層間停頓」狀態
          pauseTimer = 35; // 停頓約 0.6 秒，讓觀看者看清楚完整圖形
        } else {
          // 若已達到最高階，切換至滿階暫停
          state = 2;
          pauseTimer = 40; 
          // 初始化擴充變數，準備進入狀態 3
          expandWeight = width / (float) N * 0.4; 
        }
        break; 
      }
    }
  } 
  
  // ================= 狀態 1：每一階完成時的短暫停頓 (新增) =================
  else if (state == 1) {
    pauseTimer--;
    if (pauseTimer <= 0) {
      order++;
      counter = 0;
      calculatePath();
      background(0); // 清除背景，準備繪製下一階
      state = 0;     // 回到遞增生長狀態
    }
  }
  
  // ================= 狀態 2：滿階暫停 =================
  else if (state == 2) {
    pauseTimer--;
    if (pauseTimer <= 0) {
      state = 3; // 暫停結束，進入線條擴充狀態
    }
  } 
  
  // ================= 狀態 3：彩色線條擴充變寬 =================
  else if (state == 3) {
    background(0); // 每幀清空背景，確保線條變寬的過程乾淨俐落
    
    // 將線條慢慢變寬 (以網格比例決定擴張速度)
    expandWeight += (width / (float) N) * 0.08; 
    strokeWeight(expandWeight);
    strokeCap(PROJECT);
    
    // 重新繪製整條 9 階曲線，並套用變寬的線寬
    float tempHue = maxOrderStartHue;
    for (int i = 0; i < totalPoints - 1; i++) {
      stroke(tempHue, 80, 100);
      line(path[i].x, path[i].y, path[i+1].x, path[i+1].y);
      tempHue = (tempHue + 0.1) % 360;
    }
    
    // 當線條寬度超過網格寬度(甚至略大於網格以確保沒有縫隙)，進入淡化狀態
    if (expandWeight >= width / (float) N + 1.5) {
      state = 4;
      fadeAlpha = 0;
    }
  } 
  
  // ================= 狀態 4：最後再淡化為白色 =================
  else if (state == 4) {
    noStroke();
    // 使用帶有透明度的白色矩形疊加，產生平滑淡化至全白的效果
    fill(0, 0, 100, 8); 
    rect(0, 0, width, height);
    
    fadeAlpha += 2;
    if (fadeAlpha >= 100) {
      background(0, 0, 100); // 確保畫面最終變為純白
      state = 5; 
      counter = 0;
      // 為黑色線條設定初始寬度 (留有一點點白邊)
      expandWeight = width / (float) N * 0.92;
    }
  } 
  
  // ================= 狀態 5：留下白色細線的黑色高階填充 =================
  else if (state == 5) {
    noFill();
    strokeWeight(expandWeight); 
    strokeCap(PROJECT);
    stroke(0, 0, 0); // 設定為純黑色

    int speed = 400; // 黑色線條穩定的吞噬速度
    
    for (int i = 0; i < speed; i++) {
      if (counter < totalPoints - 1) {
        line(path[counter].x, path[counter].y, path[counter+1].x, path[counter+1].y);
        counter++;
      } else {
        // 黑色線條（帶白邊）畫完時，進入狀態 6 準備將黑色擴充
        state = 6;
        break;
      }
    }
  }
  
  // ================= 狀態 6：黑色線擴充變為背景全黑 =================
  else if (state == 6) {
    background(0, 0, 100); // 將背景塗白，準備用更粗的黑線吃掉白邊
    
    // 將黑色線擴充，直到填滿整個畫面變為全黑
    expandWeight += (width / (float) N) * 0.08;
    strokeWeight(expandWeight);
    strokeCap(PROJECT);
    stroke(0);
    
    for (int i = 0; i < totalPoints - 1; i++) {
      line(path[i].x, path[i].y, path[i+1].x, path[i+1].y);
    }
    
    // 當黑色線條寬到足以完全填滿縫隙時
    if (expandWeight >= width / (float) N + 1.5) {
      background(0); // 確保絕對的純黑
      state = 7;
      pauseTimer = 60; // 暫停 1 秒鐘，增加視覺節奏感
    }
  }
  
  // ================= 狀態 7：暫停後重啟下一次循環 =================
  else if (state == 7) {
    pauseTimer--;
    if (pauseTimer <= 0) {
      // 重置所有變數，回到狀態 0 重新開始生長循環
      state = 0;
      order = 1;
      counter = 0;
      calculatePath();
    }
  }
}

// --- 希爾伯特曲線的數學座標演算函數 (維持不變) ---
PVector hilbertPoint(int i) {
  PVector[] points = {
    new PVector(0, 0),
    new PVector(0, 1),
    new PVector(1, 1),
    new PVector(1, 0)
  };
  
  int index = i & 3;
  PVector v = points[index].copy();
  
  for (int j = 1; j < order; j++) {
    i = i >>> 2;
    index = i & 3;
    float len = pow(2, j);
    if (index == 0) {
      float temp = v.x;
      v.x = v.y;
      v.y = temp;
    } else if (index == 1) {
      v.y += len;
    } else if (index == 2) {
      v.x += len;
      v.y += len;
    } else if (index == 3) {
      float temp = len - 1 - v.x;
      v.x = len - 1 - v.y;
      v.y = temp;
      v.x += len;
    }
  }
  return v;
}
