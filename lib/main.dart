import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const GPAApp(),
    );
  }
}

class GPAApp extends StatefulWidget {
  const GPAApp({super.key});

  @override
  _GPAAppState createState() => _GPAAppState();
}

class _GPAAppState extends State<GPAApp> {
  // 1. تعريف المتحكمات (Controllers) لسحب البيانات من الحقول
  final nameController = TextEditingController();
  final gradeController = TextEditingController();
  final hoursController = TextEditingController();
  final oldGPAController = TextEditingController();
  final oldHoursController = TextEditingController();

  // 2. قائمة لتخزين المواد المضافة
  List<Map<String, dynamic>> courses = [];
  double semesterGPA = 0.0;
  double cumulativeGPA = 0.0;

  // 3. دالة إضافة مادة
  void _addCourse() {
    if (gradeController.text.isEmpty || hoursController.text.isEmpty) return;

    setState(() {
      courses.add({
        'name': nameController.text.isEmpty
            ? "مادة بدون اسم"
            : nameController.text,
        'grade': double.parse(gradeController.text),
        'hours': int.parse(hoursController.text),
      });
      // مسح الحقول بعد الإضافة لتسهيل كتابة المادة التالية
      nameController.clear();
      gradeController.clear();
      hoursController.clear();
    });
  }

  // 4. دالة حساب المعدل الفصلي
  void _calculateSemesterGPA() {
    double totalPoints = 0;
    int totalHours = 0;

    for (var course in courses) {
      totalPoints += (course['grade'] * course['hours']);
      totalHours += (course['hours'] as int);
    }

    setState(() {
      semesterGPA = totalHours > 0 ? totalPoints / totalHours : 0.0;
    });
  }

  // 5. دالة حساب المعدل التراكمي
  void _calculateCumulativeGPA() {
    double oldGPA = double.tryParse(oldGPAController.text) ?? 0.0;
    int oldHours = int.tryParse(oldHoursController.text) ?? 0;

    double currentPoints = 0;
    int currentHours = 0;

    for (var course in courses) {
      currentPoints += (course['grade'] * course['hours']);
      currentHours += (course['hours'] as int);
    }

    double totalPoints = (oldGPA * oldHours) + currentPoints;
    int totalHours = oldHours + currentHours;

    setState(() {
      cumulativeGPA = totalHours > 0 ? totalPoints / totalHours : 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("حساب المعدل الفصلي والتراكمي"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "إضافة مادة جديدة",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // حقول الإدخال
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "اسم المادة",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: gradeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "العلامة (مثلاً 90)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "عدد الساعات",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addCourse,
                child: const Text("إضافة المادة للقائمة"),
              ),
            ),

            const Divider(height: 40),
            const Text(
              "المواد المضافة حالياً:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // قائمة المواد المضافة (تتحدث تلقائياً)
            Container(
              height: 180,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: courses.isEmpty
                  ? const Center(child: Text("لا توجد مواد مضافة بعد"))
                  : ListView.builder(
                      itemCount: courses.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(courses[index]['name']),
                        subtitle: Text(
                          "العلامة: ${courses[index]['grade']} | الساعات: ${courses[index]['hours']}",
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              setState(() => courses.removeAt(index)),
                        ),
                      ),
                    ),
            ),

            // أزرار الحساب والنتائج
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _calculateSemesterGPA,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text(
                      "احسب الفصلي",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  "معدل الفصل: ${semesterGPA.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const Divider(height: 40),
            const Text(
              "حساب التراكمي (اختياري)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: oldGPAController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "المعدل التراكمي السابق",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: oldHoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "الساعات المقطوعة سابقاً",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateCumulativeGPA,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text(
                  "احسب التراكمي الجديد",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 15),
            Center(
              child: Text(
                "المعدل التراكمي النهائي: ${cumulativeGPA.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
