// UIComponents.pde - All UI elements (buttons, sliders, etc.)

// Button class
class Button {
  float x, y, w, h;
  String label;
  
  Button(float x, float y, float w, float h, String label) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.label = label;
  }
  
  void display() {
    // Draw button
    fill(isMouseOver() ? color(180) : color(220));
    rect(x, y, w, h, 10);
    
    // Draw label
    fill(0);
    textSize(18);
    textAlign(CENTER, CENTER);
    text(label, x + w/2, y + h/2);
  }
  
  boolean isMouseOver() {
    return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  }
}

// Shape selection button
class ShapeButton {
  float x, y, size;
  String shape, colorName;
  
  ShapeButton(String shape, String colorName, float x, float y, float size) {
    this.shape = shape;
    this.colorName = colorName;
    this.x = x;
    this.y = y;
    this.size = size;
  }
  
  void display() {
    // Draw shape
    fill(getColor(colorName));
    drawShape(shape, x + size/2, y + size/2, size);
    
 /*   // Highlight if selected
    if (shape.equals(targetShape)) {
      noFill();
      stroke(0);
      strokeWeight(3);
      ellipse(x + size/2, y + size/2, size + 20, size + 20);
    } */
  }
  
  boolean isMouseOver() {
    return dist(mouseX, mouseY, x + size/2, y + size/2) < size/2 + 10;
  }
}

// Theme selection button
class ThemeButton {
  float x, y, w, h;
  String themeName;
  
  ThemeButton(String themeName, float x, float y, float w, float h) {
    this.themeName = themeName;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }
  
  void display() {
    // Draw the appropriate background image
    if (themeName.equals("Jungle")) {
      image(jungleBg, x, y, w, h);
    } else if (themeName.equals("Space")) {
      image(spaceBg, x, y, w, h);
    } else if (themeName.equals("Fairy")) {
      image(fairyBg, x, y, w, h);
    }
    
    // Simple selection indicator (gold border)
    if (themeName.equals(selectedTheme)) {
      noFill();
      noStroke(); // Gold color
      strokeWeight(4);
      rect(x, y, w, h);
    }
  }
  
  boolean isMouseOver() {
    return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  }
}
// Dropdown menu
class Dropdown {
  float x, y, w, h;
  String label;
  String[] options;
  String selected;
  boolean isOpen = false;
  
  Dropdown(float x, float y, float w, float h, String label, String[] options) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.label = label;
    this.options = options;
    this.selected = options[0];
  }
  
  void display() {
    // Draw main button
    fill(isOpen ? color(180) : color(220));
    rect(x, y, w, h, 5);
    
    // Draw label and selected option
    fill(0);
    textSize(16);
    textAlign(LEFT, CENTER);
    text(label + selected, x + 10, y + h/2);
    
    // Draw dropdown arrow
    triangle(x + w - 20, y + h/2 - 5, 
             x + w - 10, y + h/2 - 5, 
             x + w - 15, y + h/2 + 5);
    
    // Draw options if open
    if (isOpen) {
      fill(220);
      rect(x, y + h, w, options.length * h);
      
      for (int i = 0; i < options.length; i++) {
        if (options[i].equals(selected)) {
          fill(180);
        } else {
          fill(220);
        }
        rect(x, y + h + i*h, w, h);
        
        fill(0);
        text(options[i], x + 10, y + h + i*h + h/2);
      }
    }
  }
  
  void checkClick() {
    // Check if main button was clicked
    if (mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h) {
      isOpen = !isOpen;
      return;
    }
    
    // Check if an option was selected
    if (isOpen && mouseX > x && mouseX < x + w) {
      for (int i = 0; i < options.length; i++) {
        if (mouseY > y + h + i*h && mouseY < y + h + (i+1)*h) {
          selected = options[i];
          isOpen = false;
          
          // Update game settings based on selection
          if (label.equals("Difficulty: ")) {
            selectedDifficulty = selected;
          } else if (label.equals("Time: ")) {
            gameTimeOption = i;
          }
          break;
        }
      }
    }
  }
}

// Slider control
// Update the Slider class to handle the new range:
class Slider {
  float x, y, w, h;
  float minVal, maxVal;
  float value;
  boolean dragging = false;
  
  Slider(float x, float y, float w, float h, float minVal, float maxVal, float initVal) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.minVal = minVal;
    this.maxVal = maxVal;
    this.value = initVal;
    gameSpeed = initVal; // Set initial game speed
  }
  
  void display() {
    // Draw track
    fill(200);
    rect(x, y, w, h);
    
    // Draw handle
    float handleX = map(value, minVal, maxVal, x, x + w);
    fill(dragging ? color(100) : color(150));
    ellipse(handleX, y + h/2, h * 2, h * 2);
    
    // Draw current value
    fill(0);
    textSize(14);
    textAlign(LEFT, CENTER);
    text("Speed: " + nf(value, 1, 1), x, y - 20);
  }
  
  void checkClick() {
    if (mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h) {
      dragging = true;
      value = constrain(map(mouseX, x, x + w, minVal, maxVal), minVal, maxVal);
      gameSpeed = value; // Update global speed
    }
  }
  
  void drag() {
    if (dragging) {
      value = constrain(map(mouseX, x, x + w, minVal, maxVal), minVal, maxVal);
      gameSpeed = value; // Update global speed continuously while dragging
    }
  }
  
  void release() {
    dragging = false;
  }
  
  float getValue() {
    return value;
  }
}
