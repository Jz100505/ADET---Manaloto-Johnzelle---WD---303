// Manaloto, Johnzelle Q.
// Todo-List Activity

import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ProfessionalMonochromeApp(),
  ));
}

class ProfessionalMonochromeApp extends StatefulWidget {
  const ProfessionalMonochromeApp({super.key});

  @override
  State<ProfessionalMonochromeApp> createState() => _ProfessionalMonochromeAppState();
}

class _ProfessionalMonochromeAppState extends State<ProfessionalMonochromeApp>
    with SingleTickerProviderStateMixin {
  final List<Offset> _points = [];
  late AnimationController _controller;
  Offset _targetPosition = const Offset(200, 400);

  List<String> todoList = ["Finalize ADET Project", "Study Flutter SDK"];
  List<String> bucketList = ["Travel to Japan", "Learn Skydiving"];
  List<String> favorites = ["Personal Portfolio App"];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_updateSnake);
    _controller.repeat();
    for (int i = 0; i < 25; i++) {
      _points.add(_targetPosition);
    }
  }

  void _updateSnake() {
    setState(() {
      _points[0] = Offset.lerp(_points[0], _targetPosition, 0.15)!;
      for (int i = _points.length - 1; i > 0; i--) {
        _points[i] = Offset.lerp(_points[i], _points[i - 1], 0.25)!;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("PORTFOLIO", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      body: GestureDetector(
        onPanUpdate: (details) => setState(() => _targetPosition = details.localPosition),
        child: Stack(
          children: [
            CustomPaint(
              painter: SnakePainter(_points, DateTime.now().millisecondsSinceEpoch / 1000),
              size: Size.infinite,
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildListItem("TO-DO LIST", Icons.list_alt, () => _openDataPage("TO-DO LIST", todoList, true)),
                    _buildListItem("BUCKET LIST", Icons.favorite_border, () => _openDataPage("BUCKET LIST", bucketList, true)),
                    _buildListItem("FAVORITES", Icons.star_border, () => _openDataPage("FAVORITES", favorites, false)),
                    _buildListItem("CALENDAR", Icons.calendar_today_outlined, () => _openCalendarPage()),
                    const SizedBox(height: 40),
                    const Text('MANALOTO, JOHNZELLE - WD - 303', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w400, color: Colors.black45, letterSpacing: 3.0)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80.0,
        width: double.infinity,
        margin: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.0),
          border: Border.all(color: const Color(0xFFE0E0E0)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 18.0, color: Colors.black, fontWeight: FontWeight.w700)),
              Icon(icon, color: Colors.black, size: 28.0),
            ],
          ),
        ),
      ),
    );
  }

  void _openDataPage(String title, List<String> list, bool allowAdd) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => DataManagementPage(
      title: title, 
      dataList: list, 
      favoritesList: favorites,
      allowAdd: allowAdd,
      onToggleFavorite: (item) {
        setState(() {
          if (favorites.contains(item)) {
            favorites.remove(item);
          } else {
            favorites.add(item);
          }
        });
      },
      onUpdate: (oldValue, newValue) {
        setState(() {
          int favIndex = favorites.indexOf(oldValue);
          if (favIndex != -1) favorites[favIndex] = newValue;
        });
      },
    )));
  }

  void _openCalendarPage() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const CalendarPage()));
  }
}

class DataManagementPage extends StatefulWidget {
  final String title;
  final List<String> dataList;
  final List<String> favoritesList;
  final bool allowAdd;
  final Function(String) onToggleFavorite;
  final Function(String, String) onUpdate;

  const DataManagementPage({
    super.key, 
    required this.title, 
    required this.dataList, 
    required this.favoritesList,
    required this.allowAdd, 
    required this.onToggleFavorite,
    required this.onUpdate,
  });

  @override
  State<DataManagementPage> createState() => _DataManagementPageState();
}

class _DataManagementPageState extends State<DataManagementPage> {
  final TextEditingController _addController = TextEditingController();

  void _addItem() {
    if (_addController.text.isNotEmpty) {
      setState(() {
        widget.dataList.add(_addController.text);
        _addController.clear();
      });
    }
  }

  void _showEditDialog(int index) {
    final TextEditingController editController = TextEditingController(text: widget.dataList[index]);
    final String oldValue = widget.dataList[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Item"),
        content: TextField(controller: editController, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.black))),
          TextButton(
            onPressed: () {
              if (editController.text.isNotEmpty) {
                setState(() => widget.dataList[index] = editController.text);
                widget.onUpdate(oldValue, editController.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        itemCount: widget.dataList.length,
        itemBuilder: (context, index) {
          final item = widget.dataList[index];
          final bool isFavorited = widget.favoritesList.contains(item);
          return ListTile(
            title: Text(item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.allowAdd) ...[
                  IconButton(
                    icon: Icon(
                      isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: isFavorited ? Colors.red : Colors.black,
                      size: 22,
                    ),
                    onPressed: () => setState(() => widget.onToggleFavorite(item)),
                  ),
                  IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _showEditDialog(index)),
                ],
                IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => widget.dataList.removeAt(index))),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: widget.allowAdd ? Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 10),
        child: TextField(
          controller: _addController,
          decoration: InputDecoration(
            hintText: "Add new item...",
            suffixIcon: IconButton(icon: const Icon(Icons.send, color: Colors.black), onPressed: _addItem),
          ),
          onSubmitted: (_) => _addItem(),
        ),
      ) : null,
    );
  }
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CALENDAR", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CalendarDatePicker(
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onDateChanged: (date) {},
      ),
    );
  }
}

class SnakePainter extends CustomPainter {
  final List<Offset> points;
  final double time;
  SnakePainter(this.points, this.time);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.04)..style = PaintingStyle.fill;
    for (int i = points.length - 1; i >= 0; i--) {
      double scale = (1 - (i / points.length));
      double slither = math.sin(time * 4 + i * 0.4) * 20 * (i / points.length);
      Offset animatedPoint = Offset(points[i].dx + slither, points[i].dy);
      canvas.drawCircle(animatedPoint, 50 * scale, paint);
    }
  }
  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) => true;
}