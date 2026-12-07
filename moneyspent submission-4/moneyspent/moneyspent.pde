
SpendingBar[] bars;
int entryCount = 0;

color foodColour, travelColour, shoppingColour, otherColour;

void setup() {
  size(1100, 700);
  smooth();

  foodColour = color(65, 145, 210);
  travelColour = color(235, 165, 65);
  shoppingColour = color(125, 95, 190);
  otherColour = color(65, 165, 125);

  loadSpending();
}

void draw() {
  background(248, 249, 252);

  fill(28, 38, 55);
  textSize(27);
  text("Where does my money go?", 58, 55);

  if (bars == null) {
    fill(180, 40, 40);
    textSize(16);
    text("Could not load spending.csv. Check your data folder.", 58, 100);
    return;
  }

  drawSummary();
  drawChart();
}

// LOAD DATA FROM CSV
void loadSpending() {
  Table data = loadTable("spending file.csv", "header");

  if (data == null) return;

  entryCount = data.getRowCount();
  bars = new SpendingBar[entryCount];

  for (int i = 0; i < entryCount; i++) {
    TableRow row = data.getRow(i);

    bars[i] = new SpendingBar(
      row.getString("date"),
      row.getString("category"),
      row.getFloat("amount")
    );
  }

  println("Loaded " + entryCount + " entries.");
}

// CALCULATE TOTAL
float totalSpending() {
  float total = 0;

  for (int i = 0; i < entryCount; i++) {
    total += bars[i].amount;
  }

  return total;
}

// CALCULATE AVERAGE
float averageSpending() {
  if (entryCount == 0) return 0;
  return totalSpending() / entryCount;
}

// DISPLAY SUMMARY
void drawSummary() {
  fill(255);
  noStroke();
  rect(58, 85, 984, 75, 10);

  fill(35, 48, 68);
  textSize(12);
  text("TOTAL SPENDING", 80, 110);
  text("AVERAGE PER ENTRY", 300, 110);
  text("DATA ENTRIES", 530, 110);

  textSize(21);
  text("£" + nf(totalSpending(), 0, 2), 80, 140);
  text("£" + nf(averageSpending(), 0, 2), 300, 140);
  text(entryCount + " / 100", 530, 140);
}

// DRAW BAR CHART
void drawChart() {
  float left = 58;
  float top = 210;
  float chartHeight = 340;
  float bottom = top + chartHeight;
  float chartWidth = 984;
  float slot = chartWidth / entryCount;
  float barWidth = slot * 0.68;

  // Category legend
  drawLegendItem(58, 185, foodColour, "Food");
  drawLegendItem(160, 185, travelColour, "Travel");
  drawLegendItem(275, 185, shoppingColour, "Shopping");
  drawLegendItem(420, 185, otherColour, "Other");

  // Grid lines
  for (int value = 0; value <= 40; value += 10) {
    float y = map(value, 0, 40, bottom, top);

    stroke(225);
    line(left, y, left + chartWidth, y);

    fill(100);
    noStroke();
    textSize(10);
    text("£" + value, 25, y + 4);
  }

  // Draw all 100 spending objects
  for (int i = 0; i < entryCount; i++) {
    float x = left + i * slot + (slot - barWidth) / 2;

    bars[i].display(x, bottom, barWidth, chartHeight);

    // Show details when hovering over a bar
    if (bars[i].isMouseOver(x, bottom, barWidth, chartHeight)) {
      bars[i].showDetails(mouseX, mouseY);
    }
  }

  // Display date labels
  fill(80);
  textAlign(CENTER);
  textSize(9);

  for (int i = 0; i < entryCount; i += 4) {
    text(bars[i].date, left + (i + 2) * slot, bottom + 18);
  }

  textAlign(LEFT);
}

// DRAW LEGEND ITEMS
void drawLegendItem(float x, float y, color c, String label) {
  fill(c);
  noStroke();
  rect(x, y, 11, 11);

  fill(70);
  textSize(11);
  text(label, x + 17, y + 10);
}

// SPENDING BAR CLASS
class SpendingBar {
  String date;
  String category;
  float amount;

  SpendingBar(String d, String c, float a) {
    date = d;
    category = c;
    amount = a;
  }

  // Choose colour based on category
  color getColour() {
    if (category.equals("Food")) return foodColour;
    if (category.equals("Travel")) return travelColour;
    if (category.equals("Shopping")) return shoppingColour;
    return otherColour;
  }

  // Display the bar
  void display(float x, float bottom, float w, float h) {
    float barHeight = map(amount, 0, 40, 0, h);

    fill(getColour());
    noStroke();
    rect(x, bottom - barHeight, w, barHeight, 2);
  }

  // Check if mouse is over the bar
  boolean isMouseOver(float x, float bottom, float w, float h) {
    float barHeight = map(amount, 0, 40, 0, h);

    return mouseX >= x && mouseX <= x + w &&
           mouseY >= bottom - barHeight && mouseY <= bottom;
  }

  // Display spending information
  void showDetails(float x, float y) {
    fill(35, 45, 62);
    noStroke();
    rect(constrain(x + 12, 5, width - 155),
         constrain(y - 65, 5, height - 70), 150, 65, 8);

    fill(255);
    textSize(11);
    textAlign(LEFT);
    text(date + "\n" + category + "\n£" + nf(amount, 0, 2),
         constrain(x + 22, 15, width - 145),
         constrain(y - 55, 15, height - 60));
  }
}
