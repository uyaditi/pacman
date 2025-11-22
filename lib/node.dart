class Node {
  final int row;
  final int col;
  final bool isWall;
  int gCost;
  int hCost;
  int fCost;
  Node? parent;

  Node({
    required this.row,
    required this.col,
    required this.isWall,
    this.gCost = 0,
    this.hCost = 0,
    this.fCost = 0,
    this.parent,
  });
}