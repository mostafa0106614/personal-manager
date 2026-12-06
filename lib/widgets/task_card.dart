import 'package:flutter/material.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/pages/task_details_page.dart';

class TaskCard extends StatefulWidget {
  final TaskData task;

  final void Function()? onDelete;

  const TaskCard({super.key, required this.task, required this.onDelete});

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  @override
  Widget build(BuildContext context) {
    return _buildTaskCard(widget.task);
  }

  _buildTaskCard(TaskData tasks) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Transform.scale(
            scale: 1.3,
            child: Checkbox(
              value: tasks.isCompleted,
              onChanged: (value) {
                setState(() {
                  tasks.isCompleted = value!;
                });
              },
              shape: CircleBorder(),
            ),
          ),

          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.white,
                    child: InkWell(

                      borderRadius: BorderRadius.circular(15),
                      onTap: () async{
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TaskDetailsPage(task: widget.task),
                          ),
                        );
                        setState(() {
                        });
                      },
                      child: ListTile(
                        title: Text(
                          "${tasks.title}",
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            decoration: tasks.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: tasks.isCompleted
                                ? Colors.grey
                                : Colors.black,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            Icon(
                              Icons.date_range,
                              color: Colors.grey,
                              size: 15,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "${tasks.date.toString().split(" ")[0]}",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  "${tasks.priority.name[0].toUpperCase() + tasks.priority.name.substring(1)}",
                  style: TextStyle(
                    color: tasks.priority == Priority.low
                        ? Colors.green
                        : tasks.priority == Priority.medium
                        ? Colors.orange
                        : Colors.red,
                    fontSize: 15,
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  onPressed: widget.onDelete,
                  icon: Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
