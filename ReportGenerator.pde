void generateSessionReport() {
  // Sort records by timestamp
  movementRecords = mergeSort(movementRecords);
  
  // Create PDF
  PGraphics pdf = createGraphics(800, 600, PDF, "session_"+year()+month()+day()+hour()+minute()+".pdf");
  
  pdf.beginDraw();
  pdf.background(240);
  pdf.fill(0);
  pdf.textSize(24);
  pdf.textAlign(CENTER);
  pdf.text("Shape Safari Session Report", 400, 40);
  
  // Basic session info
  pdf.textSize(16);
  pdf.textAlign(LEFT);
  pdf.text("Target Shape: " + targetShape, 50, 80);
  pdf.text("Theme: " + selectedTheme, 50, 100);
  pdf.text("Difficulty: " + selectedDifficulty, 50, 120);
  pdf.text("Session Duration: " + (millis() - gameStartTime)/1000 + " seconds", 50, 140);
  
  // Statistics
  int totalShapes = movementRecords.size();
  int caught = searchRecords(true).size();
  int missed = searchRecords(false).size();
  
  pdf.text("Shapes Caught: " + caught + " (" + nf((float)caught/totalShapes*100, 0, 1) + "%)", 50, 180);
  pdf.text("Shapes Missed: " + missed + " (" + nf((float)missed/totalShapes*100, 0, 1) + "%)", 50, 200);
  
  // Path visualization
  drawPathVisualization(pdf, true, 250); // Caught paths
  drawPathVisualization(pdf, false, 400); // Missed paths
  
  pdf.dispose();
  pdf.endDraw();
}

ArrayList<MovementRecord> searchRecords(boolean caughtStatus) {
  ArrayList<MovementRecord> result = new ArrayList<MovementRecord>();
  for (MovementRecord r : movementRecords) {
    if (r.wasCaught == caughtStatus) {
      result.add(r);
    }
  }
  return result;
}

void drawPathVisualization(PGraphics pdf, boolean caught, float yPos) {
  pdf.pushStyle();
  pdf.textAlign(CENTER);
  pdf.text(caught ? "Caught Shapes Path" : "Missed Shapes Path", 400, yPos-20);
  
  ArrayList<MovementRecord> filtered = searchRecords(caught);
  if (filtered.isEmpty()) {
    pdf.text("No data", 400, yPos+10);
    pdf.popStyle();
    return;
  }
  
  // Draw paths
  pdf.stroke(caught ? color(0, 150, 0) : color(150, 0, 0));
  pdf.strokeWeight(1);
  pdf.noFill();
  
  for (MovementRecord r : filtered) {
    pdf.point(map(r.x, 0, width, 200, 600), yPos + map(r.y, 0, height, -50, 50));
  }
  
  // Draw timeline
  pdf.stroke(0);
  pdf.line(200, yPos+60, 600, yPos+60);
  for (int i = 0; i < 5; i++) {
    float x = map(i, 0, 4, 200, 600);
    pdf.line(x, yPos+60, x, yPos+65);
    pdf.textAlign(CENTER);
    pdf.text(nf(i*(filtered.get(filtered.size()-1).timestamp/4), 0, 0), x, yPos+80);
  }
  pdf.text("Time (frames)", 400, yPos+100);
  
  pdf.popStyle();
}
