class Button {
  String label;
  int x, y;
  State previousState;
  int width = 250;
  int height = 70;
  String format = "rect";
  int textSize = 35;
  PImage image;
  color cor;
  boolean active = false;
  float cornerRadius = 30;
  
  Button(String label, int x, int y) {
    this.label = label;
    this.x = x;
    this.y = y;
  }
  
  Button(String label, int x, int y, int width, int height, int textSize) {
    this.label = label;
    this.x = x;
    this.y = y;
    this.width = width;
    this.height = height;
    this.textSize = textSize;
  }
  
  Button(String label, int x, int y, int width, int height, int textSize, String format) {
    this.label = label;
    this.x = x;
    this.y = y;
    this.width = width;
    this.height = height;
    this.textSize = textSize;
    this.format = format;
  }
 
  void display() {
    if(isMouseOver()){
      this.cor = 220;
    } else {
      this.cor = 255;
    }

    if(format.trim().equals("ellipse")){
        fill(cor, 0, 0);
        rectMode(CENTER);
        ellipse(x, y, 80, 80);
    } else {
      fill(cor, 153, 51);
      rectMode(CENTER);
      rect(x, y, width, height, cornerRadius);    
    }
    
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(textSize);
    text(label.toUpperCase(), x, y);
  }
 
  boolean isMouseOver() {
    return (mouseX > x - width / 2 && mouseX < x + width / 2 &&
           mouseY > y - height / 2 && mouseY < y + height / 2) && this.active;
  }  

  void toggleButton (){
    active = !active;
  }
}
