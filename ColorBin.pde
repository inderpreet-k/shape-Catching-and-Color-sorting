class ColorBin {
  String colorName;
  float x, y, w, h;
  boolean isHovered = false; // Track if the bin is being hovered over
  float pulseSize = 1.0; // Pulsing effect for bin size
  float pulseSpeed = 0.05; // Speed at which it pulses
  
  ColorBin(String colorName, float x, float y, float w, float h) {
    this.colorName = colorName;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }
  
  void display() {
    // Change color of the bin when hovered over
    if (isHovered) {
      fill(lerpColor(getColor(colorName), color(255, 255, 255), 0.3)); // Lighter color on hover
      stroke(0);
      strokeWeight(2);
    } else {
      fill(getColor(colorName));
      stroke(0);
      strokeWeight(1);
    }

    // Pulsing effect: Bin size changes slightly
    float pulseEffect = sin(frameCount * pulseSpeed) * 5;
    rect(x - pulseEffect, y - pulseEffect, w + pulseEffect * 2, h + pulseEffect * 2);
    
    // Label
    fill(0);
    textSize(14);
    textAlign(CENTER, CENTER);
    text(colorName, x + w/2, y + h/2);
  }
  
  boolean contains(float mx, float my) {
    // Detect hover and set the flag
    isHovered = mx > x && mx < x + w && my > y && my < y + h;
    
    // Return true if the mouse is within the bounds of the bin
    return mx > x && mx < x + w && my > y && my < y + h;
  }
  
  // Optionally: Change color when a shape is dropped into the bin
  void onDrop() {
    if (isHovered) {
      // Play sound or change bin's color (add sound effect later)
      pulseSize = 1.2; // Increase size on drop for feedback
    }
  }

  // Reset pulse size after drop animation
  void resetPulse() {
    pulseSize = 1.0;
  }
}
