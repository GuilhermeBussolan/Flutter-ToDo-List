import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_todo_app/firebase_options_web.dart';

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseWebOptions);
  runApp(ToDoApp());
}

class ToDoApp extends StatelessWidget {
  const ToDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "ToDo App",
      theme: ThemeData(),
      home: ToDoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ToDoScreen extends StatelessWidget {
  final CollectionReference todos = FirebaseFirestore.instance.collection(
    "todos",
  );

  ToDoScreen({super.key});

  final TextEditingController controller = TextEditingController();

  void addToDo() {
    final text = controller.text;
    if (text.isNotEmpty) {
      todos.add({'title': text, 'done': false});
      controller.clear();
    }
  }

  void toggleDone(DocumentSnapshot doc) {
    todos.doc(doc.id).update({'done': !doc['done']});
  }

  void deleteTodo(DocumentSnapshot doc) {
    todos.doc(doc.id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ToDo App")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(hintText: 'Nova tarefa'),
                  ),
                ),
                IconButton(onPressed: addToDo, icon: Icon(Icons.add)),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder(
              stream: todos.snapshots(),
              builder: (context, snapshot) {
                //estado de carregamento
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                //caso de erro
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Ocorreu um erro no carregamento dos dados",
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                //caso não haja registro
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      "Nenhum registro encontrado!",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (_, index) {
                    final doc = docs[index];
                    return ListTile(
                      title: Text(
                        doc['title'],
                        style: TextStyle(
                          decoration: doc['done']
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      leading: Checkbox(
                        value: doc['done'],
                        onChanged: (_) => toggleDone(doc),
                      ),
                      trailing: IconButton(
                        onPressed: () => deleteTodo(doc),
                        icon: const Icon(Icons.delete),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
