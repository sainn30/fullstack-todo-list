from flask import Flask, jsonify, request
import sqlite3
from flask_cors import CORS

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})

DB_NAME = "todo.db"

def get_db_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.row_factory = sqlite3.Row
    return conn

# GET Semua Todo
@app.route("/todos", methods=["GET"])
def get_todos():
    conn = get_db_connection()
    todos = conn.execute('SELECT * FROM todos').fetchall()
    conn.close()
    return jsonify([dict(row) for row in todos])

# POST Tambah Todo
@app.route("/todos", methods=["POST"])
def add_todo():
    data = request.get_json()
    title = data.get('title')
    done = data.get('done')
    
    if title is None or done is None:
        return jsonify({'error': 'Data tidak ada'}), 400
    
    conn = get_db_connection()
    conn.execute(
        'INSERT INTO todos (title, done) VALUES (?, ?)',
        (title, done)
    )
    conn.commit()
    conn.close()
    
    return jsonify({'message': 'Todo berhasil ditambahkan'}), 201

# PUT Update Todo
@app.route("/todos/<int:todo_id>", methods=["PUT"])
def update_todo(todo_id):
    data = request.get_json()
    title = data.get('title')
    done = data.get('done')

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute('SELECT * FROM todos WHERE id = ?', (todo_id,))
    todo = cursor.fetchone()
    if todo is None:
        conn.close()
        return jsonify({'error': 'Todo tidak ditemukan'}), 404

    cursor.execute(
        'UPDATE todos SET title=?, done=? WHERE id=?',
        (title, done, todo_id)
    )
    conn.commit()
    conn.close()
    return jsonify({'message': 'Todo berhasil diperbarui'})

# DELETE Hapus Todo
@app.route("/todos/<int:todo_id>", methods=["DELETE"])
def delete_todo(todo_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute('SELECT * FROM todos WHERE id = ?', (todo_id,))
    todo = cursor.fetchone()

    if todo is None:
        conn.close()
        return jsonify({'error': 'Todo tidak ditemukan'}), 404

    cursor.execute('DELETE FROM todos WHERE id=?', (todo_id,))
    conn.commit()
    conn.close()
    return jsonify({'message': 'Todo berhasil dihapus'})

if __name__ == "__main__":
    app.run(host="192.168.1.211", port=5000, debug=True)
