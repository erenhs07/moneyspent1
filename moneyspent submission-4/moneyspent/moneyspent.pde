
SpendingFlower[] flowers = new SpendingFlower[25];

String[] categories = {"Food", "Travel", "Shopping", "Other"};

color[] colours = {
  color(70, 145, 215),
  color(240, 165, 65),
  color(150, 105, 195),
  color(75, 170, 125)
};

int dayCount = 0;
float total = 0;
int entries = 0;


void setup() {
  size(1200, 900);
  surface.setResizable(true);
  smooth();

  Table data = loadTable("spending file.csv", "header");

  if (data == null) {
    println("CSV file not found!");
    exit();
  }

  // Load spending data
  for (TableRow row : data.rows()) {
    String date = row.getString("date");
    int day = findDate(date);

    if (day == -1) {
      day = dayCount;
      flowers[dayCount] = new SpendingFlower(date);
      dayCount++;
    }

    String category = row.getString("category");
    float amount = row.getFloat("amount");

    int categoryNumber = -1;

    for (int i = 0; i < 4; i++) {
      if (category.equals(categories[i])) {
        categoryNumber = i;
      }
    }

    if (categoryNumber != -1) {
      flowers[day].amounts[categoryNumber] = amount;
    }

    total += amount;
    entries++;
  }
}


// Find the flower for a particular date
int findDate(String date) {
  for (int i = 0; i < dayCount; i++) {
    if (flowers[i].date.equals(date)) {
      return i;
    }
  }
  return -1;
}


void draw() {
  background(238, 246, 232);

  fill(45, 85, 55);
  textAlign(CENTER);
  textSize(32);
  text("Where Does My Money Go?", width/2, 55);

  textSize(15);
  fill(90, 115, 85);
  text("A garden representing my daily spending", width/2, 82);

  // Summary panel
  fill(255);
  stroke(210);
  rect(100, 105, 900, 75, 15);

  fill(55, 90, 60);
  textSize(14);
  text("TOTAL SPENT: £" + nf(total, 0, 2), 300, 145);
  text("AVERAGE: £" + nf(total/entries, 0, 2), 550, 145);
  text("ENTRIES: " + entries, 800, 145);

  // Category legend
  for (int i = 0; i < 4; i++) {
    fill(colours[i]);
    noStroke();
    ellipse(280 + i*180, 220, 15, 15);

    fill(60);
    textAlign(LEFT);
    text(categories[i], 295 + i*180, 225);
  }

  // Display flower objects
  for (int d = 0; d < dayCount; d++) {
    float x = 150 + (d%5)*200;
    float y = 320 + (d/5)*100;

    flowers[d].display(x, y);
  }
}


// FLOWER CLASS
class SpendingFlower {
  String date;
  float[] amounts = new float[4];

  SpendingFlower(String d) {
    date = d;
  }


  // Display the flower
  void display(float x, float y) {

    // Stem and leaves
    stroke(65, 125, 75);
    strokeWeight(3);
    line(x, y+10, x, y+35);

    noStroke();
    fill(105, 165, 95);
    ellipse(x-8, y+25, 18, 9);
    ellipse(x+8, y+30, 18, 9);

    // Four petals
    for (int p = 0; p < 4; p++) {
      float amount = amounts[p];

      if (amount > 0) {
        float length = map(constrain(amount, 0, 40), 0, 40, 17, 40);
        float angle = p*HALF_PI;

        pushMatrix();
        translate(x, y);
        rotate(angle);

        fill(colours[p]);
        noStroke();
        ellipse(0, -length/2-5, 17, length);

        popMatrix();

        // Tooltip when hovering over a petal
        float dx = mouseX-x;
        float dy = mouseY-y;

        float mx = dx*cos(angle) + dy*sin(angle);
        float my = -dx*sin(angle) + dy*cos(angle);

        float centre = -length/2-5;

        if (sq(mx/8.5) + sq((my-centre)/(length/2)) < 1) {
          fill(255);
          stroke(150);
          rect(mouseX+10, mouseY-65, 170, 65, 8);

          fill(50);
          textAlign(LEFT);
          textSize(12);
          text(date, mouseX+20, mouseY-48);
          text(categories[p], mouseX+20, mouseY-30);
          text("Spent: £" + nf(amount, 0, 2),
               mouseX+20, mouseY-12);
        }
      }
    }

    // Flower centre
    fill(245, 195, 65);
    noStroke();
    ellipse(x, y, 15, 15);

    // Date underneath
    fill(65, 85, 65);
    textAlign(CENTER);
    textSize(11);
    text(date, x, y+55);
  }
}
