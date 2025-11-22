import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pacman/path.dart';
import 'package:pacman/pixel.dart';
import 'package:pacman/player.dart';
import 'gameOver.dart';
import 'ghost.dart';
import 'node.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static int numberInRow = 11;
  int numberOfSquares = numberInRow * 17;

  int player = numberInRow * 15 + 1;
  int ghost1 = 19;
  int ghost2 = 67;
  int ghost3 = 141;

  List<int> barriers = [
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    22,
    33,
    44,
    55,
    66,
    77,
    78,
    79,
    80,
    81,
    83,
    84,
    85,
    86,
    99,
    100,
    101,
    102,
    103,
    114,
    147,
    158,
    148,
    105,
    116,
    149,
    160,
    123,
    134,
    145,
    156,
    129,
    140,
    151,
    162,
    106,
    107,
    108,
    110,
    121,
    132,
    143,
    154,
    165,
    176,
    177,
    178,
    179,
    180,
    181,
    182,
    183,
    184,
    185,
    186,
    175,
    164,
    153,
    142,
    131,
    120,
    109,
    87,
    70,
    26,
    37,
    38,
    39,
    28,
    24,
    35,
    46,
    57,
    30,
    41,
    52,
    63,
    72,
    76,
    65,
    54,
    43,
    32,
    21
  ];

  List<int> food = [];
  List<int> eatenTiles = [];

  String direction = "Right";
  int score = 0;
  bool gameStarted = false;
  bool gameOver = false;

  late Timer timer;

  void startGame() {
    gameStarted = true;
    gameOver = false;
    getFood();

    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (food.contains(player)) {
        food.remove(player);
      }

      switch (direction) {
        case "Left":
          moveLeft();
          break;

        case "Right":
          moveRight();
          break;

        case "Up":
          moveUp();
          break;

        case "Down":
          moveDown();
          break;
      }
    });

    moveGhost1();
    // moveGhost2();
    // moveGhost3();
  }

  void moveGhost1() {
    int gridWidth = numberInRow;

    // Create the grid of nodes
    List<Node> grid = List.generate(numberOfSquares, (index) {
      int row = index ~/ gridWidth;
      int col = index % gridWidth;
      bool isWall = barriers.contains(index);
      return Node(row: row, col: col, isWall: isWall);
    });

    Node startNode = grid[ghost1];
    Node targetNode = grid[player];

    List<Node> openSet = [];
    List<Node> closedSet = [];

    openSet.add(startNode);

    while (openSet.isNotEmpty) {
      int lowestFCostIndex = 0;
      for (int i = 1; i < openSet.length; i++) {
        if (openSet[i].fCost < openSet[lowestFCostIndex].fCost) {
          lowestFCostIndex = i;
        }
      }

      Node currentNode = openSet[lowestFCostIndex];

      if (currentNode == targetNode) {
        // Path found
        break;
      }

      openSet.remove(currentNode);
      closedSet.add(currentNode);

      List<Node> neighbors = getNeighbors(currentNode, grid);
      for (Node neighbor in neighbors) {
        if (closedSet.contains(neighbor) || neighbor.isWall) {
          continue;
        }

        int newMovementCost = currentNode.gCost + 1;
        if (newMovementCost < neighbor.gCost || !openSet.contains(neighbor)) {
          neighbor.gCost = newMovementCost;
          neighbor.hCost = calculateHCost(neighbor, targetNode);
          neighbor.fCost = neighbor.gCost + neighbor.hCost;
          neighbor.parent = currentNode;

          if (!openSet.contains(neighbor)) {
            openSet.add(neighbor);
          }
        }
      }
    }

    // Generate the path
    List<Node> path = [];
    Node node = targetNode;
    while (node != null) {
      path.add(node);
      node = node.parent!;
    }
    path = path.reversed.toList();

    // Find the next node in the path
    int nextIndex = path.indexWhere((node) =>
            node.row == ghost1 ~/ gridWidth && node.col == ghost1 % gridWidth) +
        1;

    if (nextIndex < path.length) {
      Node nextNode = path[nextIndex];

      // Calculate the new position of the ghost
      int newRow = nextNode.row;
      int newCol = nextNode.col;
      int newGhostIndex = newRow * gridWidth + newCol;

      setState(() {
        ghost1 = newGhostIndex;
      });
    } else {
      // If there is no path, choose a random valid direction
      List<String> validDirections = [];

      // Check if the ghost can move left
      if (!barriers.contains(ghost1 - 1)) {
        validDirections.add("Left");
      }

      // Check if the ghost can move right
      if (!barriers.contains(ghost1 + 1)) {
        validDirections.add("Right");
      }

      // Check if the ghost can move up
      if (!barriers.contains(ghost1 - gridWidth)) {
        validDirections.add("Up");
      }

      // Check if the ghost can move down
      if (!barriers.contains(ghost1 + gridWidth)) {
        validDirections.add("Down");
      }

      // Choose a random direction from the valid directions
      if (validDirections.isNotEmpty) {
        Random random = Random();
        String randomDirection =
            validDirections[random.nextInt(validDirections.length)];

        switch (randomDirection) {
          case "Left":
            setState(() {
              ghost1--;
            });
            break;

          case "Right":
            setState(() {
              ghost1++;
            });
            break;

          case "Up":
            setState(() {
              ghost1 -= gridWidth;
            });
            break;

          case "Down":
            setState(() {
              ghost1 += gridWidth;
            });
            break;
        }
      }
    }

    // Schedule the next movement of the ghost
    if (!gameOver) {
      Timer(Duration(milliseconds: 200), moveGhost1);
    }
  }

  List<Node> getNeighbors(Node node, List<Node> grid) {
    int row = node.row;
    int col = node.col;
    int gridWidth = numberInRow;
    int gridHeight = numberOfSquares ~/ gridWidth;

    List<Node> neighbors = [];

    if (row > 0) {
      neighbors.add(grid[(row - 1) * gridWidth + col]);
    }
    if (row < gridHeight - 1) {
      neighbors.add(grid[(row + 1) * gridWidth + col]);
    }
    if (col > 0) {
      neighbors.add(grid[row * gridWidth + col - 1]);
    }
    if (col < gridWidth - 1) {
      neighbors.add(grid[row * gridWidth + col + 1]);
    }

    return neighbors;
  } // delete yaha tak

  int calculateHCost(Node node, Node targetNode) {
    return (node.row - targetNode.row).abs() +
        (node.col - targetNode.col).abs();
  }

  void allFoodEaten() {
    if (food.isEmpty) {
      isGameOver();
      timer.cancel();
    }
  }

  void checkCollision() {
    if (ghost1 == player || ghost2 == player || ghost3 == player) {
      gameOver = true;
      isGameOver();
    }
  }

  void isGameOver() {
    if (gameOver) {
      gameStarted = false;
    }
  }

  void getFood() {
    for (int i = 0; i < numberOfSquares; i++) {
      if (!barriers.contains(i)) {
        food.add(i);
      }
    }
  }

  void moveLeft() {
    if (!barriers.contains(player - 1)) {
      setState(() {
        if (food.contains(player - 1)) {
          food.remove(player - 1);
          eatenTiles.add(player - 1);
          score++;
        }
        player--;
      });
    }
  }

  void moveRight() {
    if (!barriers.contains(player + 1)) {
      setState(() {
        if (food.contains(player + 1)) {
          food.remove(player + 1);
          eatenTiles.add(player + 1);
          score++;
        }
        player++;
      });
    }
  }

  void moveUp() {
    if (!barriers.contains(player - numberInRow)) {
      setState(() {
        if (food.contains(player - numberInRow)) {
          food.remove(player - numberInRow);
          eatenTiles.add(player - numberInRow);
          score++;
        }
        player -= numberInRow;
      });
    }
  }

  void moveDown() {
    if (!barriers.contains(player + numberInRow)) {
      setState(() {
        if (food.contains(player + numberInRow)) {
          food.remove(player + numberInRow);
          eatenTiles.add(player + numberInRow);
          score++;
        }
        player += numberInRow;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(children: [
        Expanded(
            flex: 5,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.delta.dy > 0) {
                  direction = "Down";
                } else if (details.delta.dy < 0) {
                  direction = "Up";
                }
              },
              onHorizontalDragUpdate: (details) {
                if (details.delta.dx > 0) {
                  direction = "Right";
                } else if (details.delta.dx < 0) {
                  direction = "Left";
                }
              },
              child: Container(
                  child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: numberOfSquares,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: numberInRow),
                      itemBuilder: (BuildContext context, int index) {
                        if (player == index) {
                          switch (direction) {
                            case "Left":
                              return Transform.rotate(
                                angle: pi,
                                child: const MyPlayer(),
                              );

                            case "Right":
                              return const MyPlayer();

                            case "Up":
                              return Transform.rotate(
                                angle: 3 + pi / 2,
                                child: const MyPlayer(),
                              );

                            case "Down":
                              return Transform.rotate(
                                angle: pi / 2,
                                child: MyPlayer(),
                              );

                            default:
                              return MyPlayer();
                          }
                        } else if (ghost1 == index) {
                          return MyGhost(
                            ghostNo: 1,
                          );
                        } else if (ghost2 == index) {
                          return MyGhost(
                            ghostNo: 2,
                          );
                        } else if (ghost3 == index) {
                          return MyGhost(
                            ghostNo: 3,
                          );
                        } else if (barriers.contains(index)) {
                          return MyPixel(
                            innerColor: Colors.purple[600],
                            outerColor: Colors.purple[800],
                            child: Text(index.toString()),
                          );
                        } else if (eatenTiles.contains(index)) {
                          return MyPixel(
                            innerColor: Colors.black,
                            outerColor: Colors.black,
                          );
                        } else {
                          return MyPath(
                            innerColor: Colors.yellow,
                            outerColor: Colors.black,
                          );
                        }
                      })),
            )),
        Expanded(
          child: Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('Score: ' + score.toString(),
                    style: TextStyle(color: Colors.white, fontSize: 40)),
                SizedBox(
                  width: 20,
                ),
                if (gameOver)
                  Text(
                    'Game Over',
                    style: TextStyle(color: Colors.white, fontSize: 30),
                  )
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                            side: BorderSide(color: Colors.white))),
                    onPressed: startGame,
                    child: const Text(
                      'P L A Y',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
