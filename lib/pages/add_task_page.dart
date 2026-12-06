import 'package:flutter/material.dart';
import 'package:test1/data/task_data.dart';
import 'package:test1/widgets/custom_text_field.dart';

class AddTaskPage extends StatefulWidget {
  final TaskData? task;
  const AddTaskPage({super.key , this.task});
  @override
  State<AddTaskPage> createState() {
    return AddTaskPageState();
  }
}

class AddTaskPageState extends State<AddTaskPage> {
  GlobalKey<FormState> formKey = GlobalKey();
  String? title;
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;
  int selectedDay = DateTime.now().day;
  String? description;
  BorderRadius dateFieldsRadius = BorderRadius.circular(10);
  Priority selectedPriority = Priority.medium;
  int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  @override
  void initState() {
    super.initState();

    if(widget.task !=null){
      title = widget.task!.title;
      description = widget.task!.description;
      selectedYear = widget.task!.date.year;
      selectedMonth = widget.task!.date.month;
      selectedDay = widget.task!.date.day;
      selectedPriority = widget.task!.priority;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget taskTitleField = _buildTaskTitleTextFormField();
    Widget descriptionTitleField = _buildTaskDescriptionFormField();
    Widget endTaskYear = _buildYearRangeDateField();
    Widget endTaskMonth = _buildMonthRangeDateField();
    Widget endTaskDay = _buildDayRangeDateField();
    Widget emptySpaceColumn = SizedBox(height: 20,);
    Widget taskPriority = _buildPriorityRadioGroup();
    return Scaffold(
      appBar: AppBar(
        title: Text("Add a new task", style: TextStyle(color: Colors.white , fontSize: 20 , fontWeight: FontWeight.w400)),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                taskTitleField,
                emptySpaceColumn,
                descriptionTitleField,
                emptySpaceColumn,
                emptySpaceColumn,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [endTaskYear,SizedBox(width: 10,), endTaskMonth,SizedBox(width: 10,), endTaskDay],
                ),
                emptySpaceColumn,
                taskPriority,
                emptySpaceColumn,
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _buildTaskTitleTextFormField() {
    return CustomTextField(
      initialTaskValue: widget.task != null ? widget.task!.title:null ,
      capitalization: TextCapitalization.sentences,
      hintText: "task title",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Title is required";
        }
        return null;
      },
      onSaved: (inputTitle) {
        title = inputTitle;
      },
    );
  }

  _buildTaskDescriptionFormField() {
    return CustomTextField(
      initialTaskValue: widget.task != null ? widget.task!.description:null ,

      capitalization: TextCapitalization.sentences,
      hintText: "description",
      validator: (value) {
        return null;
      },
      onSaved: (inputDescription) {
        description = inputDescription;
      },
    );
  }

  _buildYearRangeDateField() {
    return Expanded(
      child: DropdownMenu<int>(
        textStyle: TextStyle(fontSize: 14),
        initialSelection: selectedYear,
        label: Text("Year"),
        onSelected: (val) {
          if (val == null) return;

          setState(() {
            selectedYear = val;

            if (selectedYear == DateTime.now().year &&
                selectedMonth < DateTime.now().month) {
              selectedMonth = DateTime.now().month;
            }

            int maxDay = daysInMonth(selectedYear, selectedMonth);

            if (selectedDay > maxDay) {
              selectedDay = maxDay;
            }

            if (selectedYear == DateTime.now().year &&
                selectedMonth == DateTime.now().month &&
                selectedDay < DateTime.now().day) {
              selectedDay = DateTime.now().day;
            }
          });
        },

        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: dateFieldsRadius,
            borderSide: BorderSide(color: Colors.black87, width: 1),
          ),
        ),
        dropdownMenuEntries: List.generate(
          3,
              (i) => DateTime.now().year + i,
        ).map((year) {
          return DropdownMenuEntry(
            value: year,
            label: "$year",
          );
        }).toList(),

      ),
    );
  }

  _buildMonthRangeDateField() {
    bool isCurrentYear = selectedYear == DateTime.now().year;
    int firstMonth = isCurrentYear ? DateTime.now().month : 1;

    return Expanded(
      child: DropdownMenu<int>(
        textStyle: TextStyle(fontSize: 14),
        menuHeight: 250,
        key: ValueKey(selectedYear),
        initialSelection: selectedMonth,
        label: Text("Month"),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: dateFieldsRadius,
            borderSide: BorderSide(color: Colors.black87, width: 1),
          ),
        ),
        onSelected: (val) {
          if (val == null) return;

          setState(() {
            selectedMonth = val;

            int maxDay = daysInMonth(selectedYear, selectedMonth);

            if (selectedDay > maxDay) {
              selectedDay = maxDay;
            }

            if (selectedYear == DateTime.now().year &&
                selectedMonth == DateTime.now().month &&
                selectedDay < DateTime.now().day) {
              selectedDay = DateTime.now().day;
            }
          });
        },
        dropdownMenuEntries: List.generate(
          13 - firstMonth,
              (i) => firstMonth + i,
        ).map((month) {
          return DropdownMenuEntry(
            value: month,
            label: "$month",
          );
        }).toList(),
      ),
    );
  }
  _buildDayRangeDateField() {
    bool isCurrentMonth =
        selectedYear == DateTime.now().year &&
            selectedMonth == DateTime.now().month;

    int firstDay = isCurrentMonth ? DateTime.now().day : 1;
    int lastDay = daysInMonth(selectedYear, selectedMonth);

    return Expanded(
      child: DropdownMenu<int>(
        textStyle: TextStyle(fontSize: 14),

        menuHeight: 250,
        key: ValueKey("$selectedYear-$selectedMonth"),
        initialSelection: selectedDay,
        label: Text("Day"),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: dateFieldsRadius,
            borderSide: BorderSide(color: Colors.black87, width: 1),
          ),
        ),
        onSelected: (val) {
          if (val == null) return;

          setState(() {
            selectedDay = val;
          });
        },
        dropdownMenuEntries: List.generate(
          lastDay - firstDay + 1,
              (i) => firstDay + i,
        ).map((day) {
          return DropdownMenuEntry(
            value: day,
            label: "$day",
          );
        }).toList(),
      ),
    );
  }


  _buildPriorityRadioGroup(){
    return RadioGroup<Priority>(
      groupValue: selectedPriority,
      onChanged: (value) {
        setState(() {
          selectedPriority = value!;
        });
      },
      child: Column(
        children: [
          Text ("Select Priority",style: TextStyle(fontSize: 15 , fontWeight: FontWeight.bold),),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    title: Text("High"), value: Priority.high),
              ),
              Expanded(
                child: RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    title: Text("Medium" , style: TextStyle(fontSize: 15),), value: Priority.medium),
              ),
              Expanded(
                child: RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    title: Text("Low"), value: Priority.low),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _buildSaveButton() {
    return MaterialButton(
      onPressed: () {
        if (widget.task != null){
          if (formKey.currentState!.validate()){
            formKey.currentState!.save();

            widget.task!.title = title!;
            widget.task!.description = description;
            widget.task!.date = DateTime(selectedYear,selectedMonth,selectedDay) ;
            widget.task!.priority =selectedPriority;
            Navigator.pop(context);
          }
        }
        else if (formKey.currentState!.validate()) {
          formKey.currentState!.save();
          TaskData newTask = TaskData(
            title: title!,
            description: description,
            date: DateTime(selectedYear, selectedMonth, selectedDay),
            priority: selectedPriority,
          );
          Navigator.pop(context, newTask);
          print("Valid");
        } else {
          print("Not Valid");
        }
      },
      child: Text(widget.task != null ? "Save Changes" : "Add Task" , style: TextStyle(color: Colors.white),),
      color: Colors.blue,
    );
  }
}
