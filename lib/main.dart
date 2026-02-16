import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application name
      title: 'Stateful Widget',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // A widget that will be started on the application startup
      home: CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  @override
  _CounterWidgetState createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  //initial counter value
  int _counter = 0;
  int _incrementValue = 1;
  final int _maxLimit = 100;
  final int _targetValue = 50;
  late TextEditingController _customIncrementController;
  List<int> _counterHistory = [];
  Set<int> _targetsReached = {};

  @override
  void initState() {
    super.initState();
    _customIncrementController = TextEditingController();
    _counterHistory.add(_counter);
  }

  @override
  void dispose() {
    _customIncrementController.dispose();
    super.dispose();
  }

  void _updateCounter(int newValue) {
    if (newValue > _maxLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum limit reached! (100)')),
      );
      return;
    }
    
    setState(() {
      _counter = newValue;
      _counterHistory.add(newValue);
    });

    // Show success message for milestones
    _checkMilestones();
  }

  void _checkMilestones() {
    if (_counter == _targetValue && !_targetsReached.contains(_targetValue)) {
      _targetsReached.add(_targetValue);
      _showSuccessDialog('Congratulations!', 'You reached $_targetValue!');
    } else if (_counter == _maxLimit && !_targetsReached.contains(_maxLimit)) {
      _targetsReached.add(_maxLimit);
      _showSuccessDialog('Awesome!', 'You reached the maximum limit of $_maxLimit!');
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _incrementCounter() {
    if (_counter + _incrementValue > _maxLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum limit reached! (100)')),
      );
      return;
    }
    setState(() {
      _counter += _incrementValue;
      _counterHistory.add(_counter);
    });
    _checkMilestones();
  }

  void _decrementCounter() {
    setState(() {
      if (_counter > 0) {
        _counter -= _incrementValue;
        _counterHistory.add(_counter);
      }
    });
  }

  void _validateAndSetIncrement() {
    final value = int.tryParse(_customIncrementController.text);
    if (value != null && value > 0) {
      setState(() {
        _incrementValue = value;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Increment value set to $_incrementValue')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid positive number')),
      );
    }
  }

  void _undoCounter() {
    if (_counterHistory.length > 1) {
      setState(() {
        _counterHistory.removeLast();
        _counter = _counterHistory.last;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No history to undo')),
      );
    }
  }

  Color _getCounterColor() {
    if (_counter == 0) {
      return Colors.red;
    } else if (_counter > _targetValue) {
      return Colors.green;
    } else {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enhanced Stateful Widget'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Counter Display with dynamic color
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getCounterColor(),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_counter',
                  style: const TextStyle(
                    fontSize: 60.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Custom Increment Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Custom Increment Value:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customIncrementController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'Enter increment value',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _validateAndSetIncrement,
                        child: const Text('Set'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Current increment: +$_incrementValue',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Increment and Decrement Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _decrementCounter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Decrement'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _incrementCounter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Increment'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _undoCounter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  child: const Text('Undo'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Slider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Adjust Counter:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    min: 0,
                    max: _maxLimit.toDouble(),
                    value: _counter.toDouble(),
                    onChanged: (double value) {
                      _updateCounter(value.toInt());
                    },
                    activeColor: Colors.blue,
                    inactiveColor: Colors.grey,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Counter History
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Counter History:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _counterHistory.asMap().entries.map((entry) {
                          int index = entry.key;
                          int value = entry.value;
                          bool isLatest = index == _counterHistory.length - 1;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Chip(
                              label: Text(
                                value.toString(),
                                style: TextStyle(
                                  fontWeight: isLatest ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              backgroundColor: isLatest ? Colors.lightBlue : Colors.grey[200],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
