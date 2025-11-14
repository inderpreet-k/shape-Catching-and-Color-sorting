// FallingShape.pde - Shapes that fall from the top
class FallingShape extends GameObject {
  String shapeType;
  String colorName;
  float size;
  float speed;
  float rotation;
  float rotationSpeed;
  
  FallingShape() {
    x = random(width);
    y = -50;
    size = random(30, 50);
    speed = gameSpeed; // Use the global speed directly
    shapeType = shapes[(int)random(shapes.length)];
    colorName = colors[(int)random(colors.length)];
    rotation = random(TWO_PI);
    rotationSpeed = random(-0.05, 0.05);
  }
  
  void update() {
    y += speed;
    rotation += rotationSpeed;
  }
  
  void display() {
    pushMatrix();
    translate(x, y);
    rotate(rotation);
    fill(getColor(colorName));
    drawShape(shapeType, 0, 0, size);
    popMatrix();
  }
  
  boolean collidesWith(Kid kid) {
    // Simple collision detection
    return y + size/2 > kid.y - 20 && 
           y - size/2 < kid.y + 20 && 
           x > kid.x - kid.basketWidth/2 && 
           x < kid.x + kid.basketWidth/2;
  }
}
