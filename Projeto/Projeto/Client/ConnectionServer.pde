import java.net.Socket;
import java.net.ServerSocket;
import java.io.PrintWriter;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;

class ConnectionServer {
   
   private Socket socket;
   private BufferedReader in;
   private PrintWriter out;
   private boolean active = false;
   String currentPassword;
   String currentUsername;

  public ConnectionServer(String host, int port){  
    try {
      this.socket = new Socket(host, port);
      
      this.in = new BufferedReader(new InputStreamReader(socket.getInputStream()));
      
      this.out = new PrintWriter(socket.getOutputStream(), true);
      this.active = true;
      println("Conectado com sucesso ao Servidor!");

    } catch (IOException e) {
      System.err.println("Erro ao conectar ao servidor em " + host + ":" + port);
      this.active = false;
      e.printStackTrace();
    }
  }

  public String receive(){
    String response = "";
    try{
      response = this.in.readLine();
    } catch (IOException e){
      response = "An error has occured";
    }
    return response;
  }
  
  public String[] parseResponse(String raw) {
      String[] result = new String[2];
      raw = raw.trim();
  
      // Remove chaves { }
      if (raw.startsWith("{") && raw.endsWith("}")) {
          raw = raw.substring(1, raw.length() - 1).trim(); // tira as chaves
      }
  
      // Divide por vírgula só na primeira ocorrência
      String[] parts = raw.split(",", 2);
  
      if (parts.length == 2) {
          // Remove aspas e espaços extras
          result[0] = parts[0].trim().replaceAll("^\"|\"$", "");
          result[1] = parts[1].trim().replaceAll("^\"|\"$", "");
      }
      return result;
  }


  
  public Boolean accountRegister(String userName, String pass){
    if(this.active){
      this.out.println("register,"+userName+","+pass);
      this.out.flush();
    }
    
    String response = receive();
    String[] result = parseResponse(response);
    
    if (result[0].trim().equals("true")) {
        this.currentUsername = userName;
        this.currentPassword = pass;
        println(result[1]);
        return true;
    }
    
    println(result[1]);
    return false;
  }
  
  public String receiveMultiline() {
    StringBuilder fullText = new StringBuilder();
    String line;

    try {
        while ((line = this.in.readLine()) != null) {
            if (line.equals("END")){
              break;
        }
            fullText.append(line).append("\n");
        }
    } catch (IOException e) {
        e.printStackTrace();
    }
    return fullText.toString();
  }

  
  public Boolean accountLogin(String userName, String pass){
    if(this.active){
        this.out.println("login,"+userName+","+pass);
        this.out.flush();
    }
    String response = receive();
    String[] result = parseResponse(response);
    
    if (result[0].trim().equals("true")) {
        println(result[1]);  
        this.currentUsername = userName;
        this.currentPassword = pass;
        return true;
    }
    
    println(result[1]);
    return false;
  }
  
  public Boolean accountLogout(){
    if(this.active){
      this.out.println("logout,"+ currentUsername);
      this.out.flush();
    }
    String response = receive();
    String[] result = parseResponse(response);
    
    if(result[0].trim().equals("true")){
      println(result[1]);
      return true;
    }
     
    println(result[1]);
    return false;
  }
  
  public Boolean accountDelete(){
    if(this.active){
      this.out.println("delete_account,"+currentUsername+","+currentPassword);
      this.out.flush();
    }
    String response = receive();
    String[] result = parseResponse(response);
    
    if(result[0].trim().equals("true")){
      println(result[1]);
      return true;
    }
    
    println(result[1]);
    return false;
  }
  
  public Boolean top10(){
    if(this.active){
      this.out.println("top10");
      this.out.flush();
    }
    return true;
  }
  
//  public boolean tryJoinMatchWithBarrier(MatchBarrier barrier) {
  //  if (join_lobby()) {
    //  try{
      //  println("À espera de outros jogadores...");
        //barrier.awaitMatch();
      //} catch (InterruptedException e){
      //  Thread.currentThread().interrupt();
     // }
      
     // println("Match iniciada!");
     // return true;
    //} else {
     //   println("Falha ao entrar no lobby.");
    //    return false;
  //  }
//}
  
  
  
  
  
  
//public boolean tryJoinMatchWithRetry(int delayMs) {
//    while (true) {
//        if (join_match()) {
//            return true;
//        }
//        try {
//            Thread.sleep(delayMs);  
//        } catch (InterruptedException e) {
//            e.printStackTrace();
//        }
//    }
//}

  public Boolean join_lobby(){
      if(this.active){
        this.out.println("join_lobby,"+currentUsername);
        this.out.flush();
      }
      String response = receive();
      String[] result = parseResponse(response);
      if(result[0].trim().equals("true")){
        println(result[1]);
        return true;
      }
      
      println(result[1]);
      return false;
  }
  
  public void sendKey(char key){
    if(key=='w' || key=='a' || key=='d' || key=='s'){
       this.out.println("key_pressed,"+key+",true");
       this.out.flush();
    }
  }
  
  public void releaseKey(char key){
    if(key=='w' || key=='a' || key=='d' || key=='s'){
      this.out.println("key_pressed,"+key+",false");
      this.out.flush();
    }
  }
  
  public void bullet(int targetX, int targetY) {
      this.out.println("shoot,"+targetX+","+targetY);
      this.out.flush();
  }

}
