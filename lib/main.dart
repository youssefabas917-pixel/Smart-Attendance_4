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

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.badge, size: 80, color: Colors.blue),
            const SizedBox(height: 10),
            const Text('سجل كارت الأول', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('انت مين؟ اختار نوع حسابك', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 25),
            _card(context, 'مدرس', 'لإدارة الطلبة والحضور', Icons.school, 'مدرس'),
            const SizedBox(height: 15),
            _card(context, 'مدير شركة / مدير مطعم', 'لإدارة العمال والمرتبات', Icons.restaurant, 'مدير'),
          ],
        ),
      ),
    );
  }
  Widget _card(BuildContext context, String title, String sub, IconData icon, String role) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen(role: role))),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phoneCtrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تسجيل - ${widget.role}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('مرحباً يا ${widget.role}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم تليفونك', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
            const SizedBox(height: 20),
            _btn('تسجيل بجوجل', Colors.red, Icons.g_mobiledata),
            const SizedBox(height: 10),
            _btn('تسجيل بفيسبوك', Colors.blue, Icons.facebook),
            const SizedBox(height: 10),
            _btn('تسجيل برقم التليفون', Colors.green, Icons.sms),
          ],
        ),
      ),
    );
  }
  Widget _btn(String title, Color c, IconData icon) {
    return SizedBox(
      width: double.infinity, height: 55,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white),
        icon: Icon(icon),
        label: Text(title, style: const TextStyle(fontSize: 17)),
        onPressed: () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(role: widget.role)));
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> people = [
    {'name': 'يوسف', 'info': 'طالب - بصمته مسجلة ✅', 'salary': '0'},
  ];
  final nameCtrl = TextEditingController();
  final salaryCtrl = TextEditingController();
  int presentDays = 22;
  @override
  Widget build(BuildContext context) {
    bool isManager = widget.role == 'مدير';
    return Scaffold(
      appBar: AppBar(title: Text(isManager ? 'مدير - العمال' : 'مدرس - الطلبة')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.smart_toy),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIChatScreen())),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: isManager ? 'اسم العامل' : 'اسم الطالب - مثال: يوسف', border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: salaryCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: isManager ? 'أجر اليوم' : 'الدرجة', border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('كاميرا'), onPressed: () => _msg('تم فتح الكاميرا لتصوير ${nameCtrl.text.isEmpty ? 'يوسف' : nameCtrl.text}'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.fingerprint), label: const Text('بصمة'), onPressed: () => _msg('تم تسجيل بصمة ${nameCtrl.text.isEmpty ? 'يوسف' : nameCtrl.text} بنجاح ✅'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: _add, child: const Text('إضافة'))),
              ],
            ),
            const SizedBox(height: 12),
            if (isManager)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('حاسبة مرتب الشهر', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('أيام الحضور بالبصمة: $presentDays'),
                      Slider(value: presentDays.toDouble(), min: 0, max: 30, divisions: 30, onChanged: (v) => setState(() => presentDays = v.toInt())),
                      Text('المرتب = $presentDays × ${salaryCtrl.text.isEmpty ? 200 : salaryCtrl.text} = ${presentDays * (int.tryParse(salaryCtrl.text) ?? 200)} جنيه', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: people.length,
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(people[i]['name']!),
                    subtitle: Text(people[i]['info']!),
                    trailing: IconButton(icon: const Icon(Icons.fingerprint, color: Colors.green), onPressed: () => _msg('تم تسجيل حضور ${people[i]['name']} بالبصمة ✅')),
                  ),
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
      people.add({'name': nameCtrl.text, 'info': 'بصمته مسجلة ✅ - أجر اليوم: ${salaryCtrl.text}', 'salary': salaryCtrl.text});
      nameCtrl.clear(); salaryCtrl.clear();
    });
  }
  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
}

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});
  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final ctrl = TextEditingController();
  List<String> msgs = ['AI: أهلاً بيك! جرب تكتب: ابعت ليوسف انه غاب النهاردة'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مساعد AI للمراسلة')),
      body: Column(
        children: [
          Expanded(child: ListView(children: msgs.map((m) => Padding(padding: const EdgeInsets.all(10), child: Text(m))).toList())),
          Row(children: [
            Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب رسالتك...'))),
            IconButton(icon: const Icon(Icons.send), onPressed: () {
              setState(() {
                msgs.add('انت: ${ctrl.text}');
                msgs.add('AI: تمام، بعت رسالتك لـ يوسف بنجاح ✅');
                ctrl.clear();
              });
            }),
          ]),
        ],
      ),
    );
  }
}