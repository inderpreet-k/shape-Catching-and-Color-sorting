class CollectedShape {
  String shapeType;
  String colorName;
  float x, y;
  float size;
  boolean isDragged = false;
  float rotation = 0; // Rotation for the shape
  float scale = 1; // Scale for the shape
  float scaleTarget = 1; // Target scale to animate towards
  float scaleSpeed = 0.05; // Speed at which the shape scales

  CollectedShape(FallingShape shape) {
    this.shapeType = shape.shapeType;
    this.colorName = shape.colorName;
    this.x = shape.x;
    this.y = shape.y;
    this.size = shape.size;
    this.rotation = random(TWO_PI); // Random initial rotation
    this.scale = random(0.8, 1.2); // Random starting scale
    this.scaleTarget = scale; // Set target scale to current scale
  }

  void display() {
    pushMatrix();
    translate(x, y);
    rotate(rotation);  // Apply rotation

    // Smooth scaling animation
    if (abs(scale - scaleTarget) > 0.01) {
      scale += (scaleTarget - scale) * scaleSpeed;
    }

    fill(getColor(colorName));
    drawShape(shapeType, 0, 0, size * scale);  // Draw the shape with scale

    if (isDragged) {
      // Optional: Add a glow effect while dragging
      stroke(255, 255, 0);  // Glow effect color
      strokeWeight(3);
      noFill();
      drawShape(shapeType, 0, 0, size * scale);  // Outline the shape while dragging
    }
    popMatrix();
  }

  boolean contains(float mx, float my) {
    if (shapeType.equals("Circle")) {
      return dist(mx, my, x, y) < size * scale / 2;
    } else {
      return mx > x - size * scale / 2 && mx < x + size * scale / 2 && 
             my > y - size * scale / 2 && my < y + size * scale / 2;
    }
  }

  void onDrag() {
    // Example of smooth movement while dragging
    if (isDragged) {
      x += (mouseX - x) * 0.1;  // Smooth movement towards mouse
      y += (mouseY - y) * 0.1;
    }
  }

  void startDrag() {
    isDragged = true;
    scaleTarget = random(1.5, 2.0);  // Enlarge the shape when picked up
  }

  void stopDrag() {
    isDragged = false;
    scaleTarget = random(0.8, 1.2);  // Shrink back to normal size
  }
}
