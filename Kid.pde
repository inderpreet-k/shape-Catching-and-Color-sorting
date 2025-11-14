// Kid.pde - Player character
class Kid extends GameObject {
  float basketWidth = 80;
  float basketHeight = 20;
  
  Kid(float x, float y) {
    this.x = x;
    this.y = y;
  }
  
  void update() {
    x = constrain(mouseX, basketWidth/2, width - basketWidth/2);
  }
  
  void display() {
    // Basket
    fill(139, 69, 19); // Brown
    rect(x - basketWidth/2, y - 20, basketWidth, basketHeight);
    
    // Kid's head
    fill(255, 200, 150); // Skin tone
    ellipse(x, y - 40, 40, 40);
    
    // Body
    fill(0, 0, 255); // Blue shirt
    rect(x - 15, y - 20, 30, 40);
  }
}
