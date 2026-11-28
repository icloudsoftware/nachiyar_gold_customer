import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class counterstate {
  final int count;

  counterstate({required this.count});

  counterstate copyWith({int? count}) {
    return counterstate(count: count ?? this.count);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is counterstate && other.count == count;
  }

  @override
  // TODO: implement hashCode
  int get hashCode => count.hashCode;}















class Cuscard extends StatefulWidget {
  @override
  _CuscardState createState() => _CuscardState();
}

class _CuscardState extends State<Cuscard> {
  @override
  void initState() {
    super.initState();

    // Show message after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // You can show a dialog or snackbar here
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('App started!')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Cuscard")),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Button Clicked!")),
            );
          },
          child: Text("Click Me"),
        ),
      ),
    );
  }
}
