import java.io.File;

final int FPS = 60;
final int TOTAL_FRAMES = 9 * FPS;
final float MERGE_TIME = 5.0f;
final float BIG_STAR_RADIUS = 185;

SmallStar[] stars = new SmallStar[54];
File framesFolder;
int savedFrames = 0;
boolean exportReady = false;

void setup() {
  size(1000, 700, P2D);
  pixelDensity(1);
  smooth(4);
  frameRate(FPS);
  noStroke();
  randomSeed(2026);

  int columns = 9;
  int rows = 6;

  for (int i = 0; i < stars.length; i++) {
    float x = (i % columns + random(0.30f, 0.70f)) * width / columns;
    float y = (i / columns + random(0.30f, 0.70f)) * height / rows;
    stars[i] = new SmallStar(x, y);
  }

  framesFolder = new File(
    sketchPath("star-frames-" + System.currentTimeMillis())
  );

  if (!framesFolder.mkdirs()) {
    println("Could not create: " + framesFolder.getAbsolutePath());
    noLoop();
    return;
  }

  exportReady = true;
  println("Saving " + TOTAL_FRAMES + " PNG frames...");
}

void draw() {
  if (!exportReady) {
    return;
  }

  float time = savedFrames / float(FPS);
  float centerX = width * 0.5f;
  float centerY = height * 0.5f;
  background(8, 10, 22);

  // 每一格都用迴圈更新星星。
  for (SmallStar star : stars) {
    star.display(time, centerX, centerY);
  }

  drawBigStar(time, centerX, centerY);

  File imageFile = new File(framesFolder, nf(savedFrames + 1, 6) + ".png");
  if (!get().save(imageFile.getAbsolutePath())) {
    println("Could not save: " + imageFile.getAbsolutePath());
    noLoop();
    return;
  }

  savedFrames++;
  if (savedFrames % 60 == 0) {
    println("Saved " + savedFrames + " / " + TOTAL_FRAMES);
  }

  if (savedFrames == TOTAL_FRAMES) {
    noLoop();
    println("EXPORT COMPLETE");
    println(framesFolder.getAbsolutePath());
  }
}

class SmallStar {
  float startX, startY;
  float radius, phase;
  float orbitRadius, orbitSpeed, spinSpeed;
  float startTime, arrivalTime;
  float sway, turns;

  SmallStar(float x, float y) {
    startX = x;
    startY = y;
    radius = random(4, 17);
    phase = random(TWO_PI);

    float direction = random(1) < 0.5f ? -1 : 1;
    orbitRadius = random(9, 28);
    orbitSpeed = random(2.8f, 4.8f) * direction;
    spinSpeed = random(1.2f, 2.6f) * direction;
    startTime = random(0.9f, 1.9f);
    arrivalTime = random(4.0f, MERGE_TIME);
    sway = random(45, 125) * direction;
    turns = random(0.8f, 1.5f);
  }

  void display(float time, float centerX, float centerY) {
    if (time >= arrivalTime) {
      return;
    }

    float travel = constrain(
      (time - startTime) / (arrivalTime - startTime), 0, 1
    );
    float gather = ease(0, 1, travel);
    float orbitFade = 1 - ease(0, 0.55f, travel);

    // 開場繞圈，接著沿彎曲路徑飄向中央。
    float orbitAngle = time * orbitSpeed + phase;
    float orbitX = cos(orbitAngle) * orbitRadius * orbitFade;
    float orbitY = sin(orbitAngle) * orbitRadius * 0.75f * orbitFade;

    float dx = centerX - startX;
    float dy = centerY - startY;
    float distance = max(1, sqrt(dx * dx + dy * dy));
    float drift = sway * sin(PI * travel)
      * sin(TWO_PI * turns * travel + phase);

    float x = lerp(startX, centerX, gather) + orbitX - dy / distance * drift;
    float y = lerp(startY, centerY, gather) + orbitY + dx / distance * drift;

    float beat = sin(time * 5.5f + phase);
    float twinkle = 0.78f + 0.22f * beat;
    float opacity = 1 - ease(0.88f, 1, travel);
    float visibleRadius = radius * lerp(1, 0.55f, gather)
      * (1 + 0.26f * beat * orbitFade);

    fill(255, 178, 40, 35 * twinkle * opacity);
    circle(x, y, visibleRadius * 3.5f);

    fill(255, 220, 92, 255 * twinkle * opacity);
    drawSmallStar(x, y, visibleRadius, time * spinSpeed + phase);
  }
}

void drawSmallStar(float x, float y, float radius, float rotation) {
  beginShape();
  for (int i = 0; i < 10; i++) {
    float angle = -HALF_PI + rotation + i * TWO_PI / 10;
    float pointRadius = i % 2 == 0 ? radius : radius * 0.46f;
    vertex(x + cos(angle) * pointRadius, y + sin(angle) * pointRadius);
  }
  endShape(CLOSE);
}

void drawBigStar(float time, float centerX, float centerY) {
  float formation = ease(MERGE_TIME - 0.55f, MERGE_TIME, time);
  if (formation <= 0) {
    return;
  }

  float age = max(0, time - MERGE_TIME);
  float jolt = sin(age * 34) * (1 - ease(0, 0.30f, age));
  float impact = ease(0, 0.08f, age) * (1 - ease(0.08f, 0.35f, age));

  float radius = lerp(18, BIG_STAR_RADIUS, formation) * (1 + 0.08f * impact);
  float x = centerX + jolt * 8;
  float y = centerY - jolt * 4;
  float rotation = jolt * 0.035f;

  // 合體後光暈持續亮著，亮度只做小幅變化。
  float pulse = 0.5f + 0.5f * sin(age * 3.0f);
  float glowStrength = formation * (0.85f + 0.15f * pulse + 0.5f * impact);

  for (int layer = 48; layer >= 1; layer--) {
    float fraction = layer / 48.0f;
    float alpha = 20 * sq(1 - fraction) * glowStrength;
    fill(255, 176, 48, alpha);
    circle(x, y, radius * 3.2f * fraction);
  }

  if (time >= MERGE_TIME && age < 0.9f) {
    drawSparks(centerX, centerY, age);
  }

  // 星星本體在合體後維持亮度。
  color warmGold = color(246, 176, 55);
  color creamGold = color(255, 249, 218);

  for (int layer = 0; layer < 28; layer++) {
    float ratio = layer / 27.0f;
    float layerScale = lerp(1, 0.16f, ratio);
    fill(lerpColor(warmGold, creamGold, ease(0, 1, ratio)),
      255 * formation);
    drawRoundedStar(x, y, radius * layerScale, rotation);
  }
}

void drawRoundedStar(float x, float y, float radius, float rotation) {
  beginShape();
  for (int i = 0; i < 10; i++) {
    float angle = -HALF_PI + rotation + i * TWO_PI / 10;
    float pointRadius = i % 2 == 0 ? radius : radius * 0.61f;
    float neighborRadius = i % 2 == 0 ? radius * 0.61f : radius;
    float tipX = x + cos(angle) * pointRadius;
    float tipY = y + sin(angle) * pointRadius;
    float previousAngle = angle - TWO_PI / 10;
    float nextAngle = angle + TWO_PI / 10;

    float inX = lerp(tipX, x + cos(previousAngle) * neighborRadius, 0.22f);
    float inY = lerp(tipY, y + sin(previousAngle) * neighborRadius, 0.22f);
    float outX = lerp(tipX, x + cos(nextAngle) * neighborRadius, 0.22f);
    float outY = lerp(tipY, y + sin(nextAngle) * neighborRadius, 0.22f);

    vertex(inX, inY);
    quadraticVertex(tipX, tipY, outX, outY);
  }
  endShape(CLOSE);
}

void drawSparks(float x, float y, float age) {
  float spread = ease(0, 0.9f, age);
  float fade = ease(0, 0.09f, age) * (1 - ease(0.22f, 0.9f, age));
  int sparkCount = 28;

  for (int i = 0; i < sparkCount; i++) {
    float angle = i * TWO_PI / sparkCount + 0.15f * sin(i * 4.3f);
    float distance = BIG_STAR_RADIUS * 0.88f
      + spread * (95 + 55 * sin(i * 2.4f + 1));
    float sparkX = x + cos(angle) * distance;
    float sparkY = y + sin(angle) * distance;
    float sparkSize = (2.5f + 1.5f * sin(i * 3.1f)) * (1 - 0.5f * spread);

    fill(255, 215, 109, 220 * fade);
    circle(sparkX, sparkY, sparkSize);
  }
}

float ease(float start, float end, float value) {
  float t = constrain((value - start) / (end - start), 0, 1);
  return t * t * (3 - 2 * t);
}
