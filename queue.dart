class Queue {
  List<Map<String, String>> elements = [];
  int front = 0;
  int rear = 0;
  int maxQueue = 0;
  void QueueOperation(int max) {
    front = 0;
    rear = -1;
    elements = List<Map<String, String>>.filled(max, {});
    maxQueue = max - 1;
  }
  bool isEmpty() {
    return rear == -1 && front == 0;
  }
  bool isFull() {
    return rear >= maxQueue;
  }
  void enqueue(Map<String, String> data) {
    if (isFull()) {
      print("Queue Overflow");
    } else {
      rear++;
      elements[rear] = data;
    }
  }
  Map<String, String>? dequeue() {
    if (isEmpty()) {
      print("Queue Underflow");
      return null;
    }
    Map<String, String> data = elements[front];
    for (int i = front; i < rear; i++) {
      elements[i] = elements[i + 1];
    }
    elements[rear] = {};
    rear--;
    if (rear == -1) {
      front = 0;
      rear = -1;
    }
    return data;
  }
  Map<String, String>? peek() {
    if (isEmpty()) return null;
    return elements[front];
  }
}