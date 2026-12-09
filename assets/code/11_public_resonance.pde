// 公共共振
ArrayList<Particle> particles = new ArrayList<Particle>();
ArrayList<Ripple> ripples = new ArrayList<Ripple>();
int nextRippleFrame = 90;

void setup() {
  size(1000, 700, P2D);
  smooth(8);
  frameRate(60);
  for (int i = 0; i < 160; i++) {
    particles.add(new Particle(random(width), random(height)));
  }
  ripples.add(new Ripple(width * 0.5f, height * 0.5f, 1));
}

void draw() {
  background(0);
  if (frameCount >= nextRippleFrame) {
    ripples.add(new Ripple(random(width * 0.15f, width * 0.85f),
      random(height * 0.15f, height * 0.85f), random(0.8f, 1.2f)));
    nextRippleFrame = frameCount + int(random(150, 240));
  }
  for (int i = ripples.size() - 1; i >= 0; i--) {
    Ripple ripple = ripples.get(i);
    ripple.radius += 3.2f;
    if (ripple.radius >= ripple.maxRadius) {
      ripples.remove(i);
    }
  }
  for (Particle particle : particles) {
    particle.update();
  }
  drawConnections();
  for (Ripple ripple : ripples) {
    ripple.display();
  }
  for (Particle particle : particles) {
    particle.display();
  }
}

void drawConnections() {
  for (int i = 0; i < particles.size(); i++) {
    Particle a = particles.get(i);
    for (int j = i + 1; j < particles.size(); j++) {
      Particle b = particles.get(j);
      float distance = PVector.dist(a.position, b.position);
      if (distance < 145) {
        float energy = max(a.energy, b.energy);
        stroke(255, (1 - distance / 145) * (55 + energy * 130));
        strokeWeight(0.45f + energy * 0.9f);
        line(a.position.x, a.position.y, b.position.x, b.position.y);
      }
    }
  }
}

void mousePressed() {
  ripples.add(new Ripple(mouseX, mouseY, 1.35f));
}

void keyPressed() {
  if (key == ' ') {
    ripples.add(new Ripple(width * 0.5f, height * 0.5f, 1.8f));
  }
  if (key == 's' || key == 'S') {
    saveFrame("public-resonance-####.png");
  }
}

class Particle {
  PVector anchor, position;
  PVector velocity = new PVector();
  float dotSize = random(1.5f, 5);
  float phase = random(TWO_PI);
  float energy;

  Particle(float x, float y) {
    anchor = new PVector(x, y);
    position = anchor.copy();
  }

  void update() {
    float time = frameCount * 0.012f;
    PVector target = new PVector(anchor.x + sin(time + phase) * 9,
      anchor.y + cos(time * 0.8f + phase) * 9);
    velocity.add(PVector.sub(target, position).mult(0.025f));
    float responseMax = 0;
    for (Ripple ripple : ripples) {
      PVector direction = PVector.sub(anchor, ripple.center);
      float distance = direction.mag();
      float offset = distance - ripple.radius;
      float response = exp(-sq(offset / 38) * 0.5f)
        * ripple.strength * ripple.life();
      if (distance > 0.001f) {
        velocity.add(direction.mult(response * cos(offset * 0.065f) * 0.85f / distance));
      }
      responseMax = max(responseMax, min(1, response));
    }
    velocity.mult(0.90f);
    velocity.limit(5);
    position.add(velocity);
    energy = max(energy * 0.94f, responseMax);
  }

  void display() {
    noStroke();
    float diameter = dotSize * (1 + energy * 0.65f);
    fill(255, 8 + energy * 20);
    circle(position.x, position.y, diameter * 5);
    fill(255, 15 + energy * 35);
    circle(position.x, position.y, diameter * 2.5f);
    fill(255, 170 + energy * 85);
    circle(position.x, position.y, diameter);
  }
}

class Ripple {
  PVector center;
  float radius, maxRadius, strength;

  Ripple(float x, float y, float strength) {
    center = new PVector(x, y);
    this.strength = strength;
    maxRadius = dist(x, y, x < width / 2.0f ? width : 0,
      y < height / 2.0f ? height : 0) + 114;
  }

  float life() {
    return max(0, 1 - radius / maxRadius);
  }

  void display() {
    noFill();
    strokeWeight(0.8f);
    stroke(255, life() * 22 * strength);
    circle(center.x, center.y, radius * 2);
    if (radius > 22) {
      stroke(255, life() * 10 * strength);
      circle(center.x, center.y, (radius - 22) * 2);
    }
  }
}
