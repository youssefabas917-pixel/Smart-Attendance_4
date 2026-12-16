import 'package:flutter/material.dart';

void main() {
  runApp(const SmartApp());
}

class SmartApp extends StatelessWidget {
  const SmartApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Attendance',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const RoleScreen(),
    );
  }
}

// 1 - اختيار الدور
class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Attendance & Salary')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text('انت داخل كـ ايه؟', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _btn(context, 'مدير مطعم', Icons.restaurant, 'مدير'),
            const SizedBox(height: 12),
            _btn(context, 'مدرس', Icons.person, 'مدرس'),
          ],
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, String title, IconData icon, String role) {
    return SizedBox(
      width: double.infinity, height: 60,
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(title, style: const TextStyle(fontSize: 18)),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen(role: role)));
        },
      ),
    );
  }
}

// 2 - تسجيل الدخول
class LoginScreen extends StatelessWidget {
  final String role;
  const LoginScreen({super.key, required this.role});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('دخول - $role')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(decoration: InputDecoration(labelText: role == 'مدير' ? 'رقم موبايل المدير' : 'رقم موبايل المدرس', border: const OutlineInputBorder())),
            const SizedBox(height: 20),
            _loginBtn(context, 'دخول بجوجل', Colors.red),
            const SizedBox(height: 10),
            _loginBtn(context, 'دخول بفيسبوك', Colors.blue),
            const SizedBox(height: 10),
            _loginBtn(context, 'دخول برقم الموبايل', Colors.green),
            const SizedBox(height: 20),
            const Text('الكاميرا هتتفتح لتأكيد هويتك عند الحضور', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _loginBtn(BuildContext context, String title, Color c) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white),
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(role: role)));
        },
        child: Text(title),
      ),
    );
  }
}

// 3 - الرئيسية
class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> people = [];
  final nameCtrl = TextEditingController();
  final salaryCtrl = TextEditingController();
  int presentDays = 20;

  @override
  Widget build(BuildContext context) {
    bool isManager = widget.role == 'مدير';
    return Scaffold(
      appBar: AppBar(title: Text(isManager ? 'لوحة المدير - المطعم' : 'لوحة المدرس - الطلبة')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIChatScreen())),
        child: const Icon(Icons.smart_toy),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: isManager ? 'اسم العامل' : 'اسم الطالب', border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: salaryCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: isManager ? 'أجر اليوم' : 'الدرجة', border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('تصوير بالكاميرا'), onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم فتح الكاميرا - سيتم التقاط صورة')));
                })),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton(onPressed: _add, child: const Text('إضافة'))),
              ],
            ),
            const SizedBox(height: 10),
            // حاسبة المرتب
            if (isManager)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('حاسبة مرتب الشهر', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('أيام الحضور: $presentDays'),
                      Slider(value: presentDays.toDouble(), min: 0, max: 30, divisions: 30, onChanged: (v) => setState(() => presentDays = v.toInt())),
                      Text('المرتب = $presentDays يوم × ${salaryCtrl.text.isEmpty ? 0 : salaryCtrl.text} = ${presentDays * (int.tryParse(salaryCtrl.text) ?? 0)} جنيه', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: people.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(people[i]['name']),
                  subtitle: Text(isManager ? 'أجر اليوم: ${people[i]['salary']}' : 'الدرجة: ${people[i]['salary']}'),
                  trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => people.removeAt(i))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _add() {
    if (nameCtrl.text.isEmpty) return;
    setState(() {
      people.add({'name': nameCtrl.text, 'salary': salaryCtrl.text});
      nameCtrl.clear(); salaryCtrl.clear();
    });
  }
}

// 4 - مساعد الذكاء الاصطناعي
class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});
  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final ctrl = TextEditingController();
  List<String> msgs = ['AI: أهلاً بيك! اكتب "ابعت لكل العمال ان بكرة اجازة" وانا هبعتها'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مساعد الذكاء الاصطناعي')),
      body: Column(
        children: [
          Expanded(child: ListView(children: msgs.map((m) => Padding(padding: const EdgeInsets.all(8), child: Text(m))).toList())),
          Row(children: [
            Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب رسالتك...'))),
            IconButton(icon: const Icon(Icons.send), onPressed: () {
              setState(() {
                msgs.add('انت: ${ctrl.text}');
                msgs.add('AI: تمام، تم إرسال رسالتك لكل ${ctrl.text.contains('طالب') ? 'الطلبة' : 'العمال'} بنجاح ✅');
                ctrl.clear();
              });
            }),
          ]),
        ],
      ),
    );
  }
}