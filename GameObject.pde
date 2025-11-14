// GameObject.pde - Abstract base class for game objects
abstract class GameObject {
  float x, y;
  
  abstract void update();
  abstract void display();
}
