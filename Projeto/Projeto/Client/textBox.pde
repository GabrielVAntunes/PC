class TextBox {
  float x, y;
  int width = 250;
  int height = 50;
  String text = "";
  String label;
  boolean active = false;
  boolean selected = false;
  boolean showPass = false; 
  boolean isPassBox = false;
  color cor;
  color textColor;
  PFont myFont;  // Fonte a ser usada
  PImage eyeOpened, eyeClosed;
  float cornerRadius = 30;
  float eyeSize = 24;
  

  // Construtor
  TextBox(String label, float x, float y, PFont font) {
    this.label = label;
    this.x = x;
    this.y = y;
    this.myFont = font;  // Definindo a fonte passada no construtor
  }
  
  TextBox(String label, float x, float y, PFont font, PImage eyeOpened, PImage eyeClosed){
    this.label = label;
    this.x = x;
    this.y = y;
    this.myFont = font;
    this.eyeOpened = eyeOpened;
    this.eyeClosed = eyeClosed;

    if (label.toLowerCase().contains("password")) {
      isPassBox = true;
    }
  }

  void displayText() {
    String visible = getVisibleText(myFont);  
    float eyeX = x + width / 2 - eyeSize / 2 - 20;
    float eyeY = y - 10;
    
    this.cor = selected ? 220 : 255;
    this.textColor = selected ? 255 : 210;
    fill(cor, 153, 51);
    rect(x, y, width, height, cornerRadius);
     
    
    fill(textColor);
    textAlign(LEFT, CENTER);
    textSize(20);
    textFont(myFont);
    
    if (isPassBox) {
      if (showPass && eyeOpened != null) {
        image(eyeOpen, eyeX, eyeY, eyeSize, eyeSize);
      } else if (eyeClosed != null) {
        image(eyeClosed, eyeX, eyeY, eyeSize, eyeSize);
      }
    }
    
    if (selected && isPassBox && showPass) {
      text(visible, x - width / 2 + 5, y);  
    } else if (visible.length() == 0){
      text(label.toUpperCase(), x - width / 2 + 5, y);
    } else if(isPassBox && !showPass) {
      String hidden = "*".repeat(visible.length());
      text(hidden, x - width / 2 + 5, y);
    } else {
      text(visible, x - width / 2 + 5, y);
    }
  }


  boolean isMouseOver() {
    return (mouseX > x - width / 2 && mouseX < x + width / 2 &&
           mouseY > y - height / 2 && mouseY < y + height / 2) && this.active;
  }

  // Método que lida com a digitação dentro da caixa de texto
  void keyPressed(char key) {
    if (active && selected) {
      if (key == BACKSPACE && text.length() > 0) {
        text = text.substring(0, text.length() - 1);
      } else if (key != ENTER && key != RETURN) {
        text += key;
      }
    }
  }


  // Função que calcula o texto visível com base no tamanho da caixa
  String getVisibleText(PFont font) {
    float availableWidth = width - 10; // Margem interna da caixa
    String visibleText = text;
    
    textFont(font);  // Define a fonte atual
    while (textWidth(visibleText) > availableWidth && visibleText.length() > 0) {
      visibleText = visibleText.substring(1); // Corta o início do texto
    }
    return visibleText;
  }
  
  void mousePressed() {
    if (isPassBox && eyeOpened != null && eyeClosed != null) {
      float eyeX = x + width / 2 - eyeSize / 2 - 20;
      float eyeY = y - 10;
  
      if (mouseX > eyeX && mouseX < eyeX + eyeSize &&
          mouseY > eyeY && mouseY < eyeY + eyeSize) {
        showPass = !showPass;
        
        println("Toggled password visibility: " + showPass);
      }
    }
  }

  // Métodos para selecionar/desmarcar a caixa de texto
  void select() {
    this.selected = true;
  }

  void unselect() {
    this.selected = false;
  }

  // Alterna o estado da caixa de texto (ativa/inativa)
  void toggleTextBox() {
    active = !active;
  }
}
