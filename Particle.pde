// Particle.pde - A class to handle the particle effects when shapes collide
class Particle {
  float x, y; // Position
  float speedX, speedY; // Speed in X and Y directions
  float size; // Size of the particle
  int lifeSpan; // How long the particle will live
  int particleColor; // Color of the particle (renamed to avoid conflict)
  
  Particle(float x, float y, float size, float angle) {
    this.x = x;
    this.y = y;
    this.size = size;
    this.lifeSpan = 255; // Start with full visibility
    this.particleColor = color(random(255), random(255), random(255)); // Random color
    
    // Speed is based on the angle of movement
    float speed = random(2, 5); // Random speed for variation
    this.speedX = cos(angle) * speed;
    this.speedY = sin(angle) * speed;
  }

  void update() {
    // Move the particle
    x += speedX;
    y += speedY;

    // Gradually decrease lifespan (fades over time)
    lifeSpan -= 5;
    if (lifeSpan < 0) {
      lifeSpan = 0; // Particle is dead, should be removed later
    }
  }

  void display() {
    // Draw the particle
    fill(particleColor, lifeSpan); // Particle color with fading effect
    noStroke();
    ellipse(x, y, size, size); // Draw as a small circle
  }

  boolean isDead() {
    return lifeSpan == 0;
  }
}
