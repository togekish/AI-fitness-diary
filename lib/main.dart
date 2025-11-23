import 'package:fitness_ai_diary/const/colours_constant.dart';
import 'package:fitness_ai_diary/const/date_format.dart';
import 'package:fitness_ai_diary/models/diary_entry_model.dart';
import 'package:fitness_ai_diary/models/exercise_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gemini/flutter_gemini.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['GEMINI_KEY'];
  Gemini.init(apiKey: apiKey ?? '', enableDebugging: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
      ),
      home: const MyHomePage(title: 'Fitness Diary'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

const String rules = '''

Here are the specific rules:

this is a diary entry model

class DiaryEntryModel {
  final String id;
  final DateTime date;
  final List<ExerciseModel> body;
  final String? notes;

  const DiaryEntryModel({
    required this.id,
    required this.date,
    required this.body,
    this.notes,
  });
}

class ExerciseModel {
  final String name;
  final int sets;
  final int reps;
  final int weight;

  const ExerciseModel({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
  });
}

You are to generate a JSON file that can support these classes. you will take the users prompt
and generate the JSON based on what they've said, and these classes

if they leave something blank, like sets/ reps / weight, you can fill it in as '1',
they are required to at the very least, have an exercise name per exercise

you can autofill the id and date based on when this prompt was given. the user must at a bare minimum have 1 exercise listed.
put it in a format i can jsonDecode() in flutter
use {
  date:
  body: {
  }
}

no formatting strings (```). send me pure json please
''';

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _textEditingController = TextEditingController();
  String _reply = 'Ask me a question';
  String _lastQuestion = '';
  bool _loading = false;

  List<DiaryEntryModel> _diaryState = [
    DiaryEntryModel(
      id: '1',
      date: DateTime.now().copyWith(day: DateTime.now().day - 1),
      body: [ExerciseModel(name: 'Dead lifts', sets: 1, reps: 15, weight: 60)],
    ),

    DiaryEntryModel(
      id: '1',
      date: DateTime.now(),
      body: [ExerciseModel(name: 'Dead lifts', sets: 1, reps: 15, weight: 60)],
    ),
  ];

  Future<String> askGemini(String question) async {
    Gemini.instance
        .prompt(
          parts: [
            Part.text(
              'hey gemini, you are to act as a diary entry creator. i have a diary format for you. you need to generate dart code based on this format. $rules',
            ),
            Part.text(
              'this is the users prompt. please convert it to a diary if it is relevant enough. if not, please tell the user that you only function in creating, editing and deleting diaries',
            ),
            Part.text(question),
          ],
        )
        .then((value) {
          if (value != null && value.output != null) {
            var response = jsonDecode(value.output!);
            List<DiaryEntryModel> _newDiaryState = List.from(_diaryState)
              ..add(DiaryEntryModel.fromJson(response));

            setState(() {
              _loading = false;
              _diaryState = _newDiaryState;
              _reply = value.output!;
            });
          }
        });

    return '';
  }

  Future<void> _askAI() async {
    final question = _textEditingController.text;
    setState(() {
      _lastQuestion = question;
      _loading = true;
    });

    await askGemini(question);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        shadowColor: Colors.black,
        elevation: 2,
        backgroundColor: background,
        foregroundColor: background,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Text('Welcome back, ', style: TextStyle(color: Colors.white)),
            Text(
              'Togekish',
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
              ),
            ),
          ],
        ),
      ),

      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            flex: 3,
            child: ListView(
              children: [
                ..._diaryState.map(
                  (e) => DiaryEntryWrapper(diaryEntryModel: e),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              reverse: true,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(width: 0.7)),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Align(
                      alignment: AlignmentGeometry.centerRight,
                      child: Card(
                        color: const Color.fromARGB(255, 44, 44, 44),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            _lastQuestion,
                            style: TextStyle(color: backgroundTextColour),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    if (_loading) ...[
                      CupertinoActivityIndicator(color: backgroundTextColour),
                    ] else
                      Align(
                        alignment: AlignmentGeometry.centerLeft,
                        child: Card(
                          color: const Color.fromARGB(255, 44, 44, 44),
                          child: Padding(
                            padding: EdgeInsetsGeometry.all(8),
                            child: Text(
                              _reply,
                              style: TextStyle(color: backgroundTextColour),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              border: Border.all(width: 0.5),
              borderRadius: BorderRadius.circular(16),
              color: const Color.fromARGB(255, 44, 44, 44),
            ),
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: _textEditingController,
                    style: TextStyle(color: entryTextColour),
                  ),
                ),
                IconButton(onPressed: _askAI, icon: Icon(Icons.send)),
                IconButton(onPressed: () {}, icon: Icon(Icons.mic_none)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DiaryEntryWrapper extends StatelessWidget {
  final DiaryEntryModel diaryEntryModel;
  const DiaryEntryWrapper({super.key, required this.diaryEntryModel});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      color: const Color.fromARGB(255, 44, 44, 44),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
        child: DiaryEntryWidget(diaryEntryModel: diaryEntryModel),
      ),
    );
  }
}

class DiaryEntryWidget extends StatelessWidget {
  final DiaryEntryModel diaryEntryModel;

  const DiaryEntryWidget({super.key, required this.diaryEntryModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Date: ${diaryEntryModel.date.formatWithDay()}',
          style: TextTheme.of(
            context,
          ).titleMedium!.copyWith(color: entryTextColour),
        ),
        SizedBox(height: 4),
        Flexible(
          child: Table(
            border: TableBorder(horizontalInside: BorderSide(width: 0.5)),
            children: [
              TableRow(
                children: [
                  CustomTableRowWidget(text: 'Exercise'),
                  CustomTableRowWidget(text: 'Sets'),
                  CustomTableRowWidget(text: 'Reps'),
                  CustomTableRowWidget(text: 'Weight'),
                ],
              ),
              ...diaryEntryModel.body.map(
                (element) => ExerciseTableRow(exerciseModel: element),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomTableRowWidget extends StatelessWidget {
  final String text;

  const CustomTableRowWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentGeometry.centerLeft,
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(vertical: 8),
        child: Text(text, style: TextStyle(color: entryTextColour)),
      ),
    );
  }
}

class ExerciseTableRow extends TableRow {
  final ExerciseModel exerciseModel;

  const ExerciseTableRow({required this.exerciseModel});

  @override
  List<Widget> get children => [
    CustomTableRowWidget(text: exerciseModel.name),
    CustomTableRowWidget(text: exerciseModel.sets.toString()),
    CustomTableRowWidget(text: exerciseModel.reps.toString()),
    CustomTableRowWidget(text: '${exerciseModel.weight.toString()}kg'),
  ];
}
