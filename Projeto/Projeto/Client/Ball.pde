class Ball {
    PVector pos;
    int id;
    float r = 5;
    Type type;

    // Construtor para bola normal
    Ball(float x, float y, Type t) {
        this.pos = new PVector(x, y);
        this.type = t;
    }
    
    Ball(int id, float x, float y, Type t) {
        this.id = id;
        this.pos = new PVector(x, y);
        this.type = t;
    }

    void render() {
        switch(type) {
            case VERDE:
                fill(109, 190, 69);
                break;
            case AZUL:
                fill(1, 149, 255);
                break;
            case VERMELHO:
                fill(252, 33, 34);
                break;
            case LARANJA:
                fill(255, 165, 0);
                break;
            case BULLET:
                fill(0); 
                break;
        }

        circle(pos.x, pos.y, r * 2);
    }
    
    void updateBall(int id, float x, float y) {
        this.id = id;
this.pos = new PVector(x, y);
    }
}
