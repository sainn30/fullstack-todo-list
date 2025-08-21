import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UpdatePage extends StatefulWidget {
  final String baseUrl;
  final Map todo;

  UpdatePage({required this.baseUrl, required this.todo});

  @override
  _UpdatePageState createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  late TextEditingController _titleController;
  bool isDone = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo['title']);
    isDone = widget.todo['done'] == 1;
  }

  Future<void> updateSiswa() async {
    await http.put(
      Uri.parse("${widget.baseUrl}/todos/${widget.todo['id']}"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "title": _titleController.text,
        "done": isDone ? 1 : 0,
      }),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Update Todo", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: "Nama Todo",
                    filled: true,
                    fillColor: Colors.blue[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.blue, width: 2),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                SwitchListTile(
                  activeColor: Colors.blue,
                  title: Text(
                    "Tandai selesai",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  value: isDone,
                  onChanged: (val) {
                    setState(() {
                      isDone = val;
                    });
                  },
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    icon: Icon(Icons.save, color: Colors.white),
                    label: Text(
                      "Update Todo",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    onPressed: updateSiswa,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
