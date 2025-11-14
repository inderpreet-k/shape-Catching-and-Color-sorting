// DataStructures.pde - Data structures for algorithms

// Game state for stack
class GameState {
  int state;
  int timestamp;
  
  GameState(int state, int timestamp) {
    this.state = state;
    this.timestamp = timestamp;
  }
}

// Movement record for algorithm requirements
class MovementRecord {
  String shapeType;
  String colorName;
  float x, y;
  int timestamp;
  boolean wasCaught; // New field to track if shape was caught
  
  MovementRecord(String shapeType, String colorName, float x, float y, int timestamp, boolean wasCaught) {
    this.shapeType = shapeType;
    this.colorName = colorName;
    this.x = x;
    this.y = y;
    this.timestamp = timestamp;
    this.wasCaught = wasCaught;
  }
  
  String toString() {
    return shapeType + "," + colorName + "," + x + "," + y + "," + timestamp + "," + wasCaught;
  }
}
