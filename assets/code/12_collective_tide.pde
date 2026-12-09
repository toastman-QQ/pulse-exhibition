// 集體思潮
final int CYCLE_FRAMES = 900;
final int SOFT_LAYERS = 24;
final float WAVE_HEIGHT = 220;
final float WAVE_SPAN = 760;
int startFrame;

void setup() {
  size(1000, 700, P2D);
  smooth(4);
  frameRate(60);
  startFrame = frameCount;
}

void draw() {
  float progress = ((frameCount - startFrame) % CYCLE_FRAMES) / float(CYCLE_FRAMES - 1);
  background(3, 9, 24);
  float centerX = lerp(width * 0.12f, width * 0.92f, progress);
  float gathering = smoothStep(0.12f, 0.66f, progress);
  float visibility = smoothStep(0, 0.10f, progress)
    * (1 - smoothStep(0.84f, 1, progress));
  float time = progress * 10;

  drawWave(centerX - 34, height * 0.57f, WAVE_SPAN * 1.12f,
    WAVE_HEIGHT * 1.12f, time, 0.2f, color(15, 43, 125), visibility);
  drawWave(centerX + 28, height * 0.53f - lerp(100, 20, gathering),
    WAVE_SPAN, WAVE_HEIGHT * lerp(0.48f, 0.78f, gathering),
    time, lerp(1.6f, 0.45f, gathering), color(23, 87, 170), visibility * 0.88f);
  drawWave(centerX - 18, height * 0.54f + lerp(104, 33, gathering),
    WAVE_SPAN * 0.94f, WAVE_HEIGHT * lerp(0.42f, 0.72f, gathering),
    time, lerp(-1.1f, 0.05f, gathering), color(27, 110, 186), visibility * 0.72f);
  drawWave(centerX + 40, height * 0.49f, WAVE_SPAN * 0.88f,
    WAVE_HEIGHT * 0.30f, time, 0.42f, color(88, 188, 225),
    visibility * gathering * 0.66f);
}

void drawWave(float centerX, float centerY, float span, float thickness,
              float time, float phase, color waveColor, float visibility) {
  noStroke();
  for (int layer = 0; layer < SOFT_LAYERS; layer++) {
    float depth = layer / float(SOFT_LAYERS - 1);
    float layerSpan = span * lerp(1.22f, 0.86f, depth);
    float layerThickness = thickness * lerp(1.36f, 0.26f, depth);
    fill(waveColor, lerp(5, 27, depth) * visibility);
    beginShape();
    for (int i = 0; i <= 100; i++) {
      waveVertex(i / 100.0f, -1, centerX, centerY, layerSpan, layerThickness, time, phase);
    }
    for (int i = 100; i >= 0; i--) {
      waveVertex(i / 100.0f, 1, centerX, centerY, layerSpan, layerThickness, time, phase);
    }
    endShape(CLOSE);
  }
}

void waveVertex(float u, int side, float centerX, float centerY,
                float span, float thickness, float time, float phase) {
  float x = centerX + (u - 0.5f) * span;
  float envelope = pow(max(0, sin(PI * u)), 0.85f);
  float rise = sin(x * 0.010f - time * 1.15f + phase) * 68;
  float swell = sin(x * 0.005f - time * 0.57f + phase) * 34;
  float y = centerY + (rise + swell) * envelope;
  float body = thickness * envelope
    * (0.45f + 0.12f * sin(TWO_PI * u - time + phase));
  vertex(x, y + side * body);
}

float smoothStep(float start, float end, float value) {
  float t = constrain((value - start) / (end - start), 0, 1);
  return t * t * (3 - 2 * t);
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    startFrame = frameCount;
  }
}
