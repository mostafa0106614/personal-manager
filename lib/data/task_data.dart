enum Priority  {
  high,
  medium,
  low,
}
class TaskData {
  String title ;
  String? description ;
  DateTime date ;
  Priority priority ;
  bool isCompleted;

  TaskData({required this.title ,  this.description , required this.date , required this.priority ,
  this.isCompleted = false});
}