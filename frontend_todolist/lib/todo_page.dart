import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'update_page.dart';

class TodoPage extends StatefulWidget {
  final String baseUrl;
  TodoPage({required this.baseUrl});

  @override
  _TodoPageState createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List siswa = [];
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchSiswa();
  }

  Future<void> fetchSiswa() async {
    final response = await http.get(Uri.parse("${widget.baseUrl}/todos"));
    if (response.statusCode == 200) {
      setState(() {
        siswa = json.decode(response.body);
      });
    }
  }

  Future<void> addSiswa() async {
    if (_titleController.text.isEmpty) return;
    await http.post(
      Uri.parse("${widget.baseUrl}/todos"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "title": _titleController.text,
        "done": 0,
      }),
    );
    _titleController.clear();
    fetchSiswa();
  }

  Future<void> deleteSiswa(int id) async {
    await http.delete(Uri.parse("${widget.baseUrl}/todos/$id"));
    fetchSiswa();
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Tambah Todo", style: TextStyle(color: Colors.blue)),
        content: TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: "Tulis nama todo...",
            filled: true,
            fillColor: Colors.blue[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _titleController.clear();
            },
            child: Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              addSiswa();
              Navigator.pop(context);
            },
            child: Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("Todo List", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: showAddDialog,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: siswa.isEmpty
          ? Center(
              child: Text(
                "Belum ada todo",
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: siswa.length,
              itemBuilder: (context, index) {
                final item = siswa[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: item['done'] == 1
                          ? Colors.blue
                          : Colors.blueGrey,
                      child: Icon(
                        item['done'] == 1 ? Icons.check : Icons.access_time,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      item['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: item['done'] == 1
                            ? TextDecoration.lineThrough
                            : null,
                        color:
                            item['done'] == 1 ? Colors.blueGrey : Colors.black,
                      ),
                    ),
                    subtitle: Text(
                      item['done'] == 1 ? "Sudah selesai" : "Belum selesai",
                      style: TextStyle(
                        color: item['done'] == 1
                            ? Colors.blueGrey
                            : Colors.blue,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdatePage(
                                  baseUrl: widget.baseUrl,
                                  todo: item,
                                ),
                              ),
                            );
                            fetchSiswa();
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteSiswa(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
