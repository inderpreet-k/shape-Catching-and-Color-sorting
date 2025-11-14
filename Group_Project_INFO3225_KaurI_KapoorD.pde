// Main game file - ShapeSafari.pde
// Game states
import java.util.Stack;
import processing.pdf.*;

final int SHAPE_SELECT = 0;
final int THEME_SETUP = 1;
final int GAME_PLAY = 2;
final int SORTING_GAME = 3;
final int GAME_OVER = 4;
int gameState = SHAPE_SELECT;

// Game settings
String[] shapes = {"Circle", "Square", "Triangle", "Star"};
String[] colors = {"Red", "Blue", "Green", "Yellow", "Orange"};
String targetShape = "";
String targetColor = "";
String selectedTheme = "Jungle";
String selectedDifficulty = "Easy";
int gameTimeOption = 0; // 0=unlimited, 1=2min, 2=5min
int remainingTime = 0;
int gameStartTime = 0;
boolean timeLimited = false;

// Game objects
ArrayList<FallingShape> fallingShapes = new ArrayList<FallingShape>();
ArrayList<CollectedShape> collectedShapes = new ArrayList<CollectedShape>();
ArrayList<ColorBin> colorBins = new ArrayList<ColorBin>();
Kid player;
int score = 0;
float gameSpeed = 1.0;
int spawnRate = 100;
int spawnCounter = 0;
int maxShapes = 2; // Default for easy
int shapeCount = 0;
boolean gameActive = false;
// Add these with your other game variables

int dynamicShapeCount = 8;
int dynamicSpeedLevel = 3;
int dynamicMaxShapes = 2;  // Start with 2 shapes max
int shapesToRelease = 2;   // Actually release 2 shapes initially

int lastDifficultyIncrease = 0;
int currentDynamicShapes = 2; // Start with 2 shapes
int currentDynamicSpeed = 3;  // Start with speed 3
ArrayList<Integer> shapeReleaseTimes = new ArrayList<Integer>();
int lastShapeIncreaseTime = 0;
int shapesToMaintain = 2;  // Start with 2 shapes
int currentSpeedLevel = 3; // Start with speed 3


// UI components
Button nextButton, prevButton, playButton;
Slider speedSlider;
Dropdown difficultyDropdown, timeDropdown;
ThemeButton[] themeButtons = new ThemeButton[3];
ShapeButton[] shapeButtons = new ShapeButton[5];
PImage jungleBg, spaceBg, fairyBg;

// For algorithms and data structures
Stack<GameState> gameStateStack = new Stack<GameState>();
ArrayList<MovementRecord> movementRecords = new ArrayList<MovementRecord>();

void setup() {
  size(1000, 800);
  smooth();
  
  // Load theme backgrounds
  jungleBg = loadImage("jungle_bg.jpg");
  spaceBg = loadImage("space_bg.jpg");
  fairyBg = loadImage("fairy_bg.jpg");
  jungleBg.resize(width, height);
  spaceBg.resize(width, height);
  fairyBg.resize(width, height);
  
  // Initialize UI components
  initUI();
  
  // Create player
  player = new Kid(width/2, height-50);
  
  // Create color bins for sorting game
  float binWidth = width/colors.length;
  for (int i = 0; i < colors.length; i++) {
    colorBins.add(new ColorBin(colors[i], i*binWidth, height-50, binWidth, 50));
  }
  
  // Start with shape selection screen
  changeState(SHAPE_SELECT);
}

void draw() {
  switch(gameState) {
    case SHAPE_SELECT:
      drawShapeSelection();
      break;
    case THEME_SETUP:
      drawThemeSetup();
      break;
    case GAME_PLAY:
      drawGamePlay();
      break;
    case SORTING_GAME:
      drawSortingGame();
      break;
    case GAME_OVER:
      drawGameOver();
      break;
  }
}

// State management
void changeState(int newState) {
  gameStateStack.push(new GameState(gameState, millis()));
  gameState = newState;
  
  if (newState == GAME_PLAY) {
    startGame();
  } 
  else if (newState == SORTING_GAME) {
    prepareSortingGame();
    generateSessionReport(); // ADD THIS LINE
  }
  else if (newState == GAME_OVER) {
    generateSessionReport(); // ADD THIS LINE
  }
}

void undoState() {
  if (!gameStateStack.isEmpty()) {
    GameState prevState = gameStateStack.pop();
    gameState = prevState.state;
    
    // Special handling when going back from game play
    if (gameState == THEME_SETUP) {
      resetGame();
    }
  }
}

// Game initialization
void startGame() {
  score = 0;
  fallingShapes.clear();
  collectedShapes.clear();
  gameActive = true;
  gameStartTime = millis();
  shapeCount = 0;
  
  // Reset dynamic progression variables
  lastShapeIncreaseTime = millis();
  shapesToMaintain = 2;
  currentSpeedLevel = 3;
  gameSpeed = 3;
  
   for (int i = 0; i < 2; i++) {
    shapeReleaseTimes.add(millis() + i * 500); // Stagger slightly
  }
  
  switch(selectedDifficulty) {
    case "Easy":
      maxShapes = 2;
      spawnRate = 120;
      break;
    case "Medium":
      maxShapes = 4;
      spawnRate = 80;
      break;
    case "Hard":
      maxShapes = 7;
      spawnRate = 60;
      break;
    case "Dynamic":
      maxShapes = 8; // Set high maximum
      spawnRate = 100;
      break;
  }
  
  // Set time limit if selected
  if (gameTimeOption == 1) {
    remainingTime = 120; // 2 minutes
    timeLimited = true;
  } else if (gameTimeOption == 2) {
    remainingTime = 300; // 5 minutes
    timeLimited = true;
  } else {
    timeLimited = false;
  }
}

void resetGame() {
  gameActive = false;
  fallingShapes.clear();
  collectedShapes.clear();
  score = 0;
}

// Drawing functions for each state
void drawShapeSelection() {
  background(#FFD166); // Bright yellow background
  
  // Title
  fill(#ff0000); // Bright pink text
  textSize(60);
  textAlign(CENTER, TOP);
  text("Shape Safari", width/2, 40);
  
  // Instructions
  textSize(36);
  text("Choose a shape to catch: " + targetShape, width/2, 130);
  
  // Draw shape buttons
  for (ShapeButton btn : shapeButtons) {
  if (btn != null) {
    btn.display();
  }
}
  
  // Difficulty selection
  fill(#ff0000); 
  textSize(36);
  text("Choose difficulty: " +selectedDifficulty, width/2, 420);
  difficultyDropdown.display();
  
  // Next button
  nextButton.display();
  
 /* // Show selected shape
  if (!targetShape.equals("")) {
    textSize(32);
    text("Selected: " + targetShape, width/2, 350);
  }*/
}

void drawThemeSetup() {
  background(#06D6A0);
  
  // Title
  fill(#EF476F); // Bright pink text
  textSize(48);
  textAlign(CENTER, TOP);
  text("Shape Safari", width/2, 50);
  
  // Theme selection
  textSize(24);
  text("Choose a theme: " +selectedTheme, width/2, 120);
  for (ThemeButton btn : themeButtons) {
    btn.display();
  }
  
  // Time options
  textSize(24);
  text("Game time: ", width/2, 350);
  timeDropdown.display();
  
  // Speed control (only for non-dynamic difficulty)
  if (!selectedDifficulty.equals("Dynamic")) {
    textSize(24);
    text("Adjust speed:", width/2, 600);
    speedSlider.display();
    text(nf(speedSlider.getValue(), 1, 1), speedSlider.x + speedSlider.w + 50, speedSlider.y + speedSlider.h/2 + 5);
  }
  
  // Navigation buttons
  prevButton.display();
  playButton.display();
}

void drawGamePlay() {
  // Draw background
  switch(selectedTheme) {
    case "Jungle": image(jungleBg, 0, 0); break;
    case "Space": image(spaceBg, 0, 0); break;
    case "Fairy": image(fairyBg, 0, 0); break;
  }

  // Update player
  player.update();
  player.display();

  // DYNAMIC DIFFICULTY PROGRESSION
  if (selectedDifficulty.equals("Dynamic") && gameActive) {
    // Increase difficulty every 7 seconds
    if (millis() - lastShapeIncreaseTime > 7000) {
      lastShapeIncreaseTime = millis();
      
      if (shapesToMaintain < 8) {
        shapesToMaintain++; // Add one more shape
        println("Increased to " + shapesToMaintain + " shapes");
      }
      
      if (currentSpeedLevel < 10) {
        currentSpeedLevel++; // Increase speed
        gameSpeed = currentSpeedLevel;
        if (speedSlider != null) speedSlider.value = gameSpeed;
      }
    }
    
    // SPAWNING LOGIC - SIMPLIFIED AND RELIABLE
    if (fallingShapes.size() < shapesToMaintain && spawnCounter >= spawnRate) {
      fallingShapes.add(new FallingShape());
      spawnCounter = 0;
    }
  } 
  // REGULAR DIFFICULTY MODES
  else if (gameActive) {
    if (spawnCounter >= spawnRate && fallingShapes.size() < maxShapes) {
      fallingShapes.add(new FallingShape());
      spawnCounter = 0;
    }
  }
  spawnCounter++;

  // UPDATE AND DRAW SHAPES
  for (int i = fallingShapes.size()-1; i >= 0; i--) {
    FallingShape shape = fallingShapes.get(i);
    shape.update();
    shape.display();
    
movementRecords.add(new MovementRecord(shape.shapeType, shape.colorName, shape.x, shape.y, frameCount, true)); // For caught shapes
// OR
movementRecords.add(new MovementRecord(shape.shapeType, shape.colorName, shape.x, shape.y, frameCount, false)); // For missed shapes

    
    // Check collisions
    // In your collision check (where you currently have):
    if (shape.collidesWith(player)) {
      if (shape.shapeType.equals(targetShape)) {
        collectedShapes.add(new CollectedShape(shape));
        score++;
        movementRecords.add(new MovementRecord(shape.shapeType, shape.colorName, shape.x, shape.y, frameCount, true)); // Caught
      } else {
        movementRecords.add(new MovementRecord(shape.shapeType, shape.colorName, shape.x, shape.y, frameCount, false)); // Missed
        gameActive = false;
        changeState(SORTING_GAME);
      }
      fallingShapes.remove(i);
    }
    
    // Remove off-screen shapes
    if (shape.y > height + 50) {
      fallingShapes.remove(i);
    }
  }

  // Time limit check
  if (timeLimited) {
    remainingTime = (gameTimeOption == 1 ? 120 : 300) - (millis() - gameStartTime)/1000;
    if (remainingTime <= 0) {
      gameActive = false;
      changeState(SORTING_GAME);
    }
  }

  // Draw UI and save data
  drawGameUI();
  if (frameCount % 120 == 0) saveMovementData();
}

void drawSortingGame() {
  for (int i = 0; i <= height; i++) {
    float inter = map(i, 0, height, 0, 1);
    stroke(lerpColor(color(255, 204, 0), color(255, 102, 204), inter));
    line(0, i, width, i);
  }

  // Restore animated bubbles
  noFill();
  for (int i = 0; i < 10; i++) {
    float size = random(20, 50);
    float x = random(width);
    float y = (frameCount * 0.5 + i * 100) % (height + 100) - 50;
    stroke(255, 200, 100, 150);
    ellipse(x, y, size, size);
  }
  textSize(36);
  textAlign(CENTER, TOP);
  text("Sort Your Shapes!", width/2, 50);
  
  // Draw color bins
  for (ColorBin bin : colorBins) {
    bin.display();
  }
  
  // Draw collected shapes
  for (CollectedShape shape : collectedShapes) {
    if (!shape.isDragged) {
      shape.display();
    }
  }
  
  // Draw dragged shape on top
  for (CollectedShape shape : collectedShapes) {
    if (shape.isDragged) {
      shape.display();
    }
  }
  
  // Instructions
  textSize(24);
  textAlign(CENTER, CENTER);
  text("Drag shapes to matching color bins", width/2, height - 100);
  
  // Check if all shapes are sorted
  if (collectedShapes.isEmpty()) {
    textSize(36);
    text("Great Job!", width/2, height/2 - 50);
    text("Click to continue", width/2, height/2 + 50);
  }
}

void drawGameOver() {
  // Dynamic gradient
  for (int i = 0; i <= height; i++) {
    float inter = map(i, 0, height, 0, 1);
    stroke(lerpColor(color(0, 102, 204), color(204, 0, 102), inter));
    line(0, i, width, i);
  }

  // Floating particles
  for (int i = 0; i < 15; i++) {
    float x = (frameCount * 2 + i * 50) % (width + 100) - 50;
    float y = (frameCount * 1 + i * 30) % height;
    float size = random(5, 15);
    fill(255, random(150, 255));
    noStroke();
    ellipse(x, y, size, size);
  }

  // Game over text
  fill(255);
  textSize(48);
  textAlign(CENTER, CENTER);
  text("Game Over", width/2, height/2 - 100);
  
  // Score display with glow effect
  fill(255, 200);
  for (int i = 5; i > 0; i--) {
    stroke(255, i * 50);
    strokeWeight(i);
    noFill();
    rect(width/2 - 150, height/2 - 30, 300, 60, 10);
  }
  fill(0);
  textSize(36);
  text("Your Score: " + score, width/2, height/2);
  
  // Buttons
  playButton.display();
  prevButton.display();
}

void drawGameUI() {
  // Target shape indicator
  fill(255, 200);
  rect(20, 20, 200, 80, 10);
  fill(0);
  textSize(24);
  textAlign(LEFT, TOP);
  text("Catch:", 30, 30);
  
  // Draw the target shape
  pushMatrix();
  translate(120, 70);
  fill(getColor(targetColor));
  drawShape(targetShape, 0, 0, 40);
  popMatrix();
  
  // Score display
  fill(255, 200);
  rect(width - 220, 20, 200, 60, 10);
  fill(0);
  text("Score: " + score, width - 200, 30);
  
  // Time display if time limited
  if (timeLimited) {
    fill(255, 200);
    rect(width/2 - 100, 20, 200, 60, 10);
    fill(0);
    textAlign(CENTER, TOP);
    text("Time: " + remainingTime + "s", width/2, 30);
    textAlign(LEFT, TOP);
  } else {
    fill(255, 200);
    rect(width/2 - 100, 20, 200, 60, 10);
    fill(0);
    textAlign(CENTER, TOP);
    text("Play until game over", width/2, 30);
    textAlign(LEFT, TOP);
  }
}

// Helper functions
void prepareSortingGame() {
  // Position collected shapes randomly for sorting game
  for (CollectedShape shape : collectedShapes) {
    shape.x = random(100, width-100);
    shape.y = random(100, height-200);
    shape.isDragged = false;
  }
}

void saveMovementData() {
  // Save movement data to file for analysis
  PrintWriter output = createWriter("movement_data.txt");
  
  // Sort records by timestamp using merge sort
  movementRecords = mergeSort(movementRecords);
  
  for (MovementRecord record : movementRecords) {
    output.println(record.toString());
  }
  output.flush();
  output.close();
}

// Search algorithm - BFS to find path of a specific shape
ArrayList<PVector> findShapePath(String shapeType) {
  ArrayList<PVector> path = new ArrayList<PVector>();
  
  // Simple BFS implementation (for demonstration)
  for (MovementRecord record : movementRecords) {
    if (record.shapeType.equals(shapeType)) {
      path.add(new PVector(record.x, record.y));
    }
  }
  
  return path;
}

// Merge sort implementation for movement records
ArrayList<MovementRecord> mergeSort(ArrayList<MovementRecord> list) {
  if (list.size() <= 1) {
    return list;
  }
  
  int mid = list.size() / 2;
  ArrayList<MovementRecord> left = new ArrayList<MovementRecord>(list.subList(0, mid));
  ArrayList<MovementRecord> right = new ArrayList<MovementRecord>(list.subList(mid, list.size()));
  
  left = mergeSort(left);
  right = mergeSort(right);
  
  return merge(left, right);
}

ArrayList<MovementRecord> merge(ArrayList<MovementRecord> left, ArrayList<MovementRecord> right) {
  ArrayList<MovementRecord> result = new ArrayList<MovementRecord>();
  int leftIndex = 0, rightIndex = 0;
  
  while (leftIndex < left.size() && rightIndex < right.size()) {
    if (left.get(leftIndex).timestamp < right.get(rightIndex).timestamp) {
      result.add(left.get(leftIndex++));
    } else {
      result.add(right.get(rightIndex++));
    }
  }
  
  while (leftIndex < left.size()) {
    result.add(left.get(leftIndex++));
  }
  
  while (rightIndex < right.size()) {
    result.add(right.get(rightIndex++));
  }
  
  return result;
}

// Mouse interactions
void mousePressed() {
  switch(gameState) {
    case SHAPE_SELECT:
       for (ShapeButton btn : shapeButtons) {
    if (btn != null && btn.isMouseOver()) {
      targetShape = btn.shape;
      targetColor = btn.colorName;
    }
  }
      if (nextButton.isMouseOver() && !targetShape.equals("")) {
        changeState(THEME_SETUP);
      }
      difficultyDropdown.checkClick();
      break;
      
    case THEME_SETUP:
      for (ThemeButton btn : themeButtons) {
        if (btn.isMouseOver()) {
          selectedTheme = btn.themeName;
        }
      }
      if (prevButton.isMouseOver()) {
        undoState();
      }
      if (playButton.isMouseOver()) {
        changeState(GAME_PLAY);
      }
      timeDropdown.checkClick();
      if (!selectedDifficulty.equals("Dynamic")) {
        speedSlider.checkClick();
      }
      break;
      
    case SORTING_GAME:
      if (collectedShapes.isEmpty()) {
        changeState(GAME_OVER);
        return;
      }
      
      // Check if mouse is over any shape
      for (CollectedShape shape : collectedShapes) {
        if (shape.contains(mouseX, mouseY)) {
          shape.isDragged = true;
          break;
        }
      }
      break;
      
    case GAME_OVER:
      if (playButton.isMouseOver()) {
        changeState(SHAPE_SELECT);
      }
      if (prevButton.isMouseOver()) {
        changeState(SHAPE_SELECT);
      }
      break;
  }
}

void mouseDragged() {
  if (gameState == THEME_SETUP && !selectedDifficulty.equals("Dynamic")) {
    speedSlider.drag();
  }
  
  if (gameState == SORTING_GAME) {
    for (CollectedShape shape : collectedShapes) {
      if (shape.isDragged) {
        shape.x = mouseX;
        shape.y = mouseY;
        break;
      }
    }
  }
}

void mouseReleased() {
  if (gameState == THEME_SETUP && !selectedDifficulty.equals("Dynamic")) {
    speedSlider.release();
  }
  
  if (gameState == SORTING_GAME) {
    for (CollectedShape shape : collectedShapes) {
      if (shape.isDragged) {
        shape.isDragged = false;
        
        // Check if dropped over a bin
        for (ColorBin bin : colorBins) {
          if (bin.contains(mouseX, mouseY) && bin.colorName.equals(shape.colorName)) {
            collectedShapes.remove(shape);
            break;
          }
        }
        break;
      }
    }
  }
}


// Initialize UI components
void initUI() {
  // Shape buttons
  float shapeBtnX = width/2 - 250;
  for (int i = 0; i < shapes.length; i++) {
    shapeButtons[i] = new ShapeButton(shapes[i], colors[i], shapeBtnX + i*120, 200, 80);
  }
  
  // Difficulty dropdown
  String[] difficulties = {"Easy", "Medium", "Hard", "Dynamic"};
  difficultyDropdown = new Dropdown(width/2 - 100, 500, 200, 50, "Difficulty: ", difficulties);
  
  // Navigation buttons
  nextButton = new Button(width - 150, height - 100, 100, 50, "Next");
  prevButton = new Button(50, height - 100, 100, 50, "Previous");
  playButton = new Button(width - 150, height - 100, 100, 50, "Play");
  
  // Theme buttons
  themeButtons[0] = new ThemeButton("Jungle", width/2 - 320, 180, 200, 120);
  themeButtons[1] = new ThemeButton("Space", width/2 - 60, 180, 200, 120);
  themeButtons[2] = new ThemeButton("Fairy", width/2 + 200, 180, 200, 120);
  
  // Time dropdown
  String[] times = {"Unlimited", "2 Minutes", "5 Minutes"};
  timeDropdown = new Dropdown(width/2 - 100, 400, 200, 40, "Time: ", times);
  
  // Speed slider
  speedSlider = new Slider(width/2 - 100, 650, 200, 20, 1, 10, 3);
}

// Helper function to draw shapes
void drawShape(String type, float x, float y, float size) {
  float displaySize = size;
  
  // Special case for star
  if (type.equals("Star")) {
    displaySize = size * 0.6; // Reduce star size by 30%
  }
  
  switch(type) {
    case "Circle":
      ellipse(x, y, displaySize, displaySize);
      break;
    case "Square":
      rect(x - displaySize/2, y - displaySize/2, displaySize, displaySize);
      break;
    case "Triangle":
      triangle(x, y - displaySize/2, 
               x - displaySize/2, y + displaySize/2, 
               x + displaySize/2, y + displaySize/2);
      break;
    case "Star":
      drawStar(x, y, displaySize/2, displaySize, 5);
      break;
  }
}

void drawStar(float x, float y, float radius1, float radius2, int npoints) {
  float angle = TWO_PI / npoints;
  float halfAngle = angle/2.0;
  beginShape();
  for (float a = 0; a < TWO_PI; a += angle) {
    float sx = x + cos(a) * radius2;
    float sy = y + sin(a) * radius2;
    vertex(sx, sy);
    sx = x + cos(a+halfAngle) * radius1;
    sy = y + sin(a+halfAngle) * radius1;
    vertex(sx, sy);
  }
  endShape(CLOSE);
}
// Keyboard controls for the game
void keyPressed() {
  // Pause/resume game on "P"
  if (key == 'p' || key == 'P') {
    if (gameActive) {
      gameActive = false;
    } else {
      gameActive = true;
    }
  }
  

  // Reset the game on "R"
  if (key == 'r' || key == 'R') {
    resetGame();
    startGame();
  }
}
void drawControls() {
  fill(0);
  textSize(18);
  textAlign(LEFT, BOTTOM);
  text("Controls:", 10, height - 20);
  text("P - Pause/Resume", 10, height - 40);
  text("+ - Increase Speed", 10, height - 60);
  text("- - Decrease Speed", 10, height - 80);
  text("R - Reset Game", 10, height - 100);
}

color getColor(String colorName) {
  if (colorName.equals("Red")) return color(255, 0, 0);
  if (colorName.equals("Blue")) return color(0, 0, 255);
  if (colorName.equals("Green")) return color(0, 255, 0);
  if (colorName.equals("Yellow")) return color(255, 255, 0);
  if (colorName.equals("Orange")) return color(255, 165, 0);
  return color(0);
}
