import java.util.Iterator;
// Tamanhos e posições dos botões
int buttonWidth = 250;
int buttonHeight = 70;
int padding = 20;
ConnectionServer cm;
int w = 1600;
int h = 900;
PFont myFont;
String[] rankingText;
Boolean readerCreated = false;
String currentUser = "";
String currentPass = "";
PImage[] loadingImages;
int loadingFrame = 0;
int lastFrameChangeTime = 0;
int frameInterval = 600;
State state;
PImage img_menu, img_login, img_register, img_Beggin, img_Credits, eyeOpen, eyeClosed,
img_loading1, img_loading2, img_loading3, img_game, img_play, img_win, img_lose, img_tie;
Button loginButton, registerButton, exitButton, backButton, creditsButton, playButton, 
rankingButton, logoutButton, top10LevelButton, top10StreakButton, deleteButton;
TextBox userText, passText, registerUserText, registerPassText, deleteText, userDeleteText;
String time;

int i = -h /2;
// GAME
Player player1 = new Player(255,0,0);
Player player2 = new Player(0,0,255);
String matchStatus = "";

ArrayList<Ball> balls = new ArrayList<Ball>();


enum State {
  MENU,
  LOGIN,
  REGISTER,
  BEGGIN,
  CREDITS,
  GAME,
  RANKING,
  LOADING,
  PLAY,
  DELETEE,
  END
}

enum Type {
    VERDE, // + v. angular
    LARANJA, // + aceleração
    VERMELHO, // volta ao 0
    AZUL,
    BULLET
}

void setup() {
  size(1600, 900);
  noStroke();
  setState(State.BEGGIN);
  
  try{
      cm = new ConnectionServer("192.168.1.70", 1234);
  }
  catch(Exception e){
  }
  
  myFont = createFont("Arial", 20);
  textFont(myFont);
  
  
  // Imagem de fundo
  img_menu = loadImage("images/menu.png");  // Coloca aqui o caminho da tua imagem de fundo
  img_login = loadImage("images/login.png");
  img_register = loadImage("images/register.png");
  img_Beggin = loadImage("images/beggin.png");
  img_Credits = loadImage("images/credits.png");
  img_game = loadImage("images/game.png");
  eyeOpen = loadImage("images/olho-aberto.png");
  eyeClosed = loadImage("images/olho-fechado.png");
  img_loading1 = loadImage("images/loading1.png");
  img_loading2 = loadImage("images/loading2.png");
  img_loading3 = loadImage("images/loading3.png");
  img_win = loadImage("images/win.png");
  img_tie = loadImage("images/tie.png");
  img_lose = loadImage("images/lose.png");
  img_play = loadImage("images/ring.png");
  loadingImages = new PImage[3];
  loadingImages[0] = img_loading1;
  loadingImages[1] = img_loading2;
  loadingImages[2] = img_loading3;
  
  // Criação dos botões
  creditsButton = new Button("Credits", w / 2, h - buttonHeight - padding);
  creditsButton.toggleButton();
  loginButton = new Button("Login", w / 2, h / 2 - buttonHeight - padding);
  registerButton = new Button("Register", w / 2, h / 2);
  exitButton = new Button("Exit", w / 2, h / 2 + buttonHeight + padding);
  backButton = new Button("Back", w - (buttonWidth / 2) - padding, (h / 15) + padding);
  userText = new TextBox("User Name", w / 2, h - padding*9, myFont);
  passText = new TextBox("Password", w / 2, h - padding*6, myFont, eyeOpen, eyeClosed);
  deleteText = new TextBox("Password", w/2, h/2 + padding * 3, myFont, eyeOpen, eyeClosed);
  userDeleteText = new TextBox("User Name", w / 2, h / 2, myFont);
  registerUserText = new TextBox("User Name", w / 2, h - padding*9, myFont);
  registerPassText = new TextBox("Password", w / 2, h - padding*6, myFont, eyeOpen, eyeClosed);
  playButton = new Button("Play", w / 2, h / 2 - padding , 500, 140, 100);
  rankingButton = new Button("Top 10", w / 2, h / 2 + padding * 6); 
  logoutButton = new Button("Logout", w / 2, h / 2 + buttonHeight + padding * 8);
  top10LevelButton = new Button("Level", w / 2- padding*5 - buttonHeight, h / 2);
  top10StreakButton = new Button("Streak", w / 2 + padding*5 + buttonHeight, h / 2);
  deleteButton = new Button("X", w -padding * 7 , h -padding * 4, 100, 30, 50 , "ellipse");
}

void draw() {
    balls.clear();
  // Desenho da imagem de fundo
  
  switch (state) {
    case BEGGIN:
      image(img_Beggin, 0, 0, width, height);
      creditsButton.display();
    break;
    
    case MENU:
      image(img_menu, 0, 0, width, height);
      // Exibe os botões no menu
      loginButton.display();
      registerButton.display();
      exitButton.display();
      userText.unselect();
      userText.active = false;
      userText.text = "";
      passText.unselect();
      passText.active = false;
      passText.text = "";
      registerUserText.unselect();
      registerUserText.active = false;
      registerUserText.text = "";
      registerPassText.unselect();
      registerPassText.active = false;
      registerPassText.text = "";
      break;

    case LOGIN:
      image(img_login, 0,0, width, height);
      backButton.previousState = State.MENU;
      backButton.display();
      userText.displayText();
      passText.displayText();
      break;

    case REGISTER:
      image(img_register, 0,0, width, height);
      backButton.previousState = State.MENU;
      backButton.display();
      registerUserText.displayText();
      registerPassText.displayText();
      break;
    
  case CREDITS:
    image(img_Credits, 0, 0, width, height);
    textAlign(CENTER, CENTER);  // Alinha o texto no centro
    textSize(32);
    fill(220, 153, 51);
    
    // Desenhando linha por linha
    
    text("Programação Concorrente 24/25\n\n", w / 2, h / 2 - 80 + i);  // Posição ajustada para o topo
    text("Universidade do Minho\n\n", w / 2, h / 2 - 40 + i); 
    text("Bruno Neiva a95311", w / 2, h / 2 + i);
    text("Gabriel Antunes a101101", w / 2, h / 2 + 40 + i);
    text("Guilherme Pinho a105533", w / 2, h / 2 + 80 + i);
    text("Joao Faria a100062", w / 2, h / 2 + 120 + i);
    i += 5;
    if (i >= h) i = -h;
    backButton.display();
    backButton.previousState = State.BEGGIN;
    break;
    
    case GAME:
      image(img_game, 0, 0, width, height);
      playButton.display();
      rankingButton.display();
      logoutButton.display();
      deleteButton.display();
      break;
     
   case RANKING:
      image(img_menu, 0, 0, width, height);
      backButton.display();
      for (int i = 0; i < rankingText.length; i++) {
        text(rankingText[i], width/2, height/4 + i * 60);
      }
      break;
           
  case LOADING:
    if (millis() - lastFrameChangeTime > frameInterval) {
      loadingFrame = (loadingFrame + 1) % loadingImages.length;
      lastFrameChangeTime = millis();
    }
    image(loadingImages[loadingFrame], 0, 0, width, height);
    break;

      
   case PLAY:
     image(img_play, 0, 0, width, height);
     player1.render();
     player2.render();
     fill(this.player1.r, this.player1.g, this.player1.b);
     textSize(24);
     text(this.player1.name+": "+ str(this.player1.p), 40,30);
     fill(this.player2.r, this.player2.g, this.player2.b);
     textSize(24);
     text(this.player2.name+": "+ str(this.player2.p), w - 100,30);
     
     if (readerCreated==false){
              readerCreated=true;
              String debug = this.cm.receive();
               String[] message = this.cm.parseResponse(debug);
               if(message[0].trim().equals("true")){
               new Thread( () -> {
                     println(message[1]);
                     try{
                       String debug2=this.cm.receive();
                         while(debug2 != null){
                           println(debug2);
                           parser(debug2);
                           debug2=this.cm.receive();
                       }
                     } catch(Exception e){
                         e.printStackTrace();}
                     }).start();
               }  
                 
            } 
    synchronized(balls) {
    Iterator<Ball> ballIterator = balls.iterator(); 
        while (ballIterator.hasNext()) {
            Ball b = ballIterator.next();
            b.render();
        }
    }
            
     break;
     case END:
        if (matchStatus.equals("yw")){
            image(img_win, 0,0, width, height);
            matchStatus = "";
        }
        else if(matchStatus.equals("yl")){
            image(img_lose, 0,0, width, height);
            matchStatus = "";
        }
        else if(matchStatus.equals("tie")){
            image(img_tie, 0,0, width, height);
            matchStatus = "";
        }
    break;
    
    case DELETEE:
      image(img_menu, 0, 0, width, height);  
      backButton.display();
      deleteText.displayText();
      userDeleteText.displayText();
    break;
  }
}

void handleShoot(int x, int y) {
  System.out.println("Disparei");
  this.cm.bullet(x, y);
}


void mousePressed() {
  if (state == State.PLAY) {
    handleShoot(mouseX, mouseY);
  }
  else if(creditsButton.isMouseOver()){
      backButton.previousState = State.BEGGIN;
     setState(State.CREDITS);
     backButton.toggleButton();
     creditsButton.toggleButton();
  }
  else if (loginButton.isMouseOver()) {
    setState(State.LOGIN);
    loginButton.toggleButton();
    registerButton.toggleButton();
    backButton.toggleButton();
    exitButton.toggleButton();
    userText.toggleTextBox();
    passText.toggleTextBox();
    println("Login button clicked");
  } 
  else if (registerButton.isMouseOver()) {
    setState(State.REGISTER);
    loginButton.toggleButton();
    registerButton.toggleButton();
    backButton.toggleButton();
    exitButton.toggleButton();
    registerUserText.toggleTextBox();
    registerPassText.toggleTextBox();
    println("Register button clicked");
  } 
  else if (exitButton.isMouseOver()) {
    println("Exit button clicked");
    exit();  // Fecha o programa
  
  } else if (backButton.isMouseOver()) {
      println("Back button clicked");
      
      if(backButton.previousState == State.MENU){
        setState(backButton.previousState);
        loginButton.toggleButton();
        registerButton.toggleButton();
        exitButton.toggleButton();
        backButton.toggleButton();
      }
      if(backButton.previousState == State.GAME && state == State.DELETEE){
        setState(backButton.previousState);
         playButton.toggleButton();
         rankingButton.toggleButton();
         logoutButton.toggleButton();
         deleteButton.toggleButton();
         backButton.toggleButton();
         deleteText.toggleTextBox();
         userDeleteText.toggleTextBox();
      }
      if(backButton.previousState == State.GAME && state == State.RANKING){
        setState(backButton.previousState);
        playButton.toggleButton();
        rankingButton.toggleButton();
        logoutButton.toggleButton();
        deleteButton.toggleButton();
        backButton.toggleButton();
    }
    if(backButton.previousState == State.BEGGIN){
      setState(backButton.previousState);
      creditsButton.toggleButton();
      backButton.toggleButton();
    }

      
      
  } else if (logoutButton.isMouseOver()){
      println("Logout button clicked");
      Boolean response = this.cm.accountLogout();

      if(response){
        setState(State.MENU);
        loginButton.toggleButton();
        registerButton.toggleButton();
        exitButton.toggleButton();
        playButton.toggleButton();
        rankingButton.toggleButton();
        logoutButton.toggleButton();
        deleteButton.toggleButton();
      }
    } else if(rankingButton.isMouseOver()){
        println("ranking Button clicked");
        Boolean response = this.cm.top10();
        if(response){
          String originalText = this.cm.receiveMultiline();
          rankingText = originalText.split("\n");
          for (int i = 0; i < rankingText.length; i++) {
              println(rankingText[i]);
          }

          setState(State.RANKING);
          playButton.toggleButton();
          rankingButton.toggleButton();
          logoutButton.toggleButton();
          deleteButton.toggleButton();
          backButton.previousState = State.GAME;
          if(!backButton.active){
            backButton.toggleButton();
          }
        }
      } else if (deleteButton.isMouseOver()){
        println("delete button clicked");
         setState(State.DELETEE);
         playButton.toggleButton();
         rankingButton.toggleButton();
         logoutButton.toggleButton();
         deleteButton.toggleButton();
         deleteText.toggleTextBox();
         userDeleteText.toggleTextBox();
         backButton.previousState = State.GAME;
    }
    else if(playButton.isMouseOver()){
      setState(State.LOADING);
      playButton.toggleButton();
      rankingButton.toggleButton();
      logoutButton.toggleButton();
      deleteButton.toggleButton();
      backButton.toggleButton();
      new Thread(() -> {
          boolean joined = cm.join_lobby(); 
          if(joined){
              setState(State.PLAY);
          } else {
              println("Falha ao entrar no jogo.");
              setState(State.MENU);
          }
      }).start();
    }

    else {
      if (userText.isMouseOver()) {
        println("User Text button clicked");
        userText.select();
        passText.unselect();
      }
      else if (passText.isMouseOver()){
        println("Pass Text button clicked");
        userText.unselect();
        passText.select();
        passText.mousePressed();
      }
      else if(registerUserText.isMouseOver()){
        println("Register User Text button clicked");
        registerUserText.select();
        registerPassText.unselect();
      }
      else if(registerPassText.isMouseOver()){
        println("Register Pass Text button clicked");
        registerUserText.unselect();
        registerPassText.select();
        registerPassText.mousePressed();
      }
      else if(deleteText.isMouseOver()){
        deleteText.select();
        userDeleteText.unselect();
        deleteText.mousePressed();
      }
      else if(userDeleteText.isMouseOver()){
        deleteText.unselect();
        userDeleteText.select();
        userDeleteText.mousePressed();
      }
    }
}

void keyPressed() {
  if (state == State.BEGGIN) {
    setState(State.MENU);
    creditsButton.toggleButton();
    loginButton.toggleButton();
    registerButton.toggleButton();
    exitButton.toggleButton();
    
  } 
    else if(state==State.PLAY){
       this.cm.sendKey(key); 
    }
    
    if(state==State.END){
      setState(State.GAME);
      playButton.toggleButton();
      rankingButton.toggleButton();
      logoutButton.toggleButton();
      deleteButton.toggleButton();
    }
    
    
  if (state == State.LOGIN) {
      if (key == ENTER || key == RETURN) {
        if (userText.selected) {
          userText.unselect();
          passText.select();
        }
        
        if(userText.text.length() > 0 && passText.text.length() > 0){
          Boolean response = this.cm.accountLogin(userText.text, passText.text);
          if(response){
            setState(State.GAME);
            this.currentUser = userText.text;
            this.currentPass = userText.text;
            playButton.toggleButton();
            rankingButton.toggleButton();
            logoutButton.toggleButton();
            deleteButton.toggleButton();
            userText.toggleTextBox();
            passText.toggleTextBox();
          } else {
            println("HERE");
          }
        }
      } else {
        if (userText.selected) userText.keyPressed(key);
        else if (passText.selected) passText.keyPressed(key);
      }
    } else if (state == State.REGISTER) {
      if (key == ENTER || key == RETURN) {
        if (registerUserText.selected) {
          registerUserText.unselect();
          registerPassText.select();
        }
        if(registerUserText.text.length() > 0 && registerPassText.text.length() > 0){
          Boolean response = this.cm.accountRegister(registerUserText.text, registerPassText.text);
          if(response){
            setState(State.GAME);
            this.currentUser = registerUserText.text;
            this.currentPass = registerPassText.text;
            playButton.toggleButton();
            rankingButton.toggleButton();
            logoutButton.toggleButton();
            deleteButton.toggleButton();
            registerUserText.toggleTextBox();
            registerPassText.toggleTextBox();
          }
        }
      } else {
        if (registerUserText.selected) registerUserText.keyPressed(key);
        else if (registerPassText.selected) registerPassText.keyPressed(key);
      }
    } else if(state == State.DELETEE){
        if(deleteText.selected) deleteText.keyPressed(key);
        else if(userDeleteText.selected) userDeleteText.keyPressed(key);
        
          if (key == ENTER || key == RETURN) {
             Boolean response = this.cm.accountDelete();
             if(response){
              setState(State.MENU);
              loginButton.toggleButton();
              registerButton.toggleButton();
              exitButton.toggleButton();
              deleteText.toggleTextBox();
              userDeleteText.toggleTextBox();
              backButton.toggleButton();
             }  
          }
        
    }
}

void keyReleased() {
  if(state==State.PLAY)
    this.cm.releaseKey(key);
}

void parser(String string) {
  if(string.charAt(0)=='P'){
      String[] players = string.split(";");
    for(String str: players){
        if (str.charAt(0)=='P') {// [P,userName,x1,y1]
            println(str);
            String[] tokens = str.split(",");
            if (tokens[1].equals(currentUser)) {
                player1.updatePlayer(Float.parseFloat(tokens[2]), Float.parseFloat(tokens[3]), tokens[1], Integer.parseInt(tokens[4]));
            } else {
                player2.updatePlayer(Float.parseFloat(tokens[2]), Float.parseFloat(tokens[3]), tokens[1], Integer.parseInt(tokens[4]));
            }
            }
    
//         else if (string.charAt(0) == 'I') { 
//       balls = new ArrayList<Ball>();
//       String[] parsed = string.split(";");
//       for (String str : parsed){
//         String[] tokens = str.split(",");
//         float x = Float.parseFloat(tokens[2]);
//         float y = Float.parseFloat(tokens[3]);
//         switch(tokens[1]) {
//             case "green":
//                 balls.add(new Ball(x, y, Type.VERDE));
//                 break;
  
//             case "red":
//                 balls.add(new Ball(x, y, Type.AZUL));
//                 break;
  
//             case "blue":
//                 balls.add(new Ball(x, y, Type.VERMELHO));
//                 break;
                
//             case "orange":
//               balls.add(new Ball(x, y, Type.LARANJA));
//               break;
//         }
//       }
//    }
   
  else if (str.charAt(0) == 'B') {
    String[] tokens = str.split(",");
    
    int id = Integer.parseInt(tokens[3]);
    int x = Integer.parseInt(tokens[1]);
    int y = Integer.parseInt(tokens[2]);
    synchronized(balls){
    balls.add(new Ball(id,x, y, Type.BULLET));

    balls.get(0).updateBall(id, x, y);
    }
  }
    }
  } else{
   
    String trimmed = string.trim().replaceAll("[{}]", "");
    
    String[] parts = trimmed.split(",", 2);
    
    if (parts.length == 2) {
        String value = parts[0].replaceAll("\"", "").trim();
        String message = parts[1].replaceAll("\"", "").trim();
    
    if (message.equals(">> You won!\\n")){
        matchStatus = "yw";
    } else if (message.equals(">> You lost!\\n")) {
        matchStatus = "yl";
    } else if(message.equals(">> Tie!\n")){
        matchStatus = "tie";
    }
    
    setState(State.END);
    
       System.out.println("VALUE: [" + value + "]");
       System.out.println("MESSAGE: [" + message + "]");
    }
  }
}
void setState(State newState) {
  state = newState;
}
