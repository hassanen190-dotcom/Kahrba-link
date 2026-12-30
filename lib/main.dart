import 'package:flutter/material.dart';

import 'live.dart';
import 'supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const KahrabaLinkApp());
}

const navy = Color(0xFF102544);
const blue = Color(0xFF1769AA);
const pale = Color(0xFFF3F7FB);

class KahrabaLinkApp extends StatelessWidget {
  const KahrabaLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'كهربا لينك',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pale,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  final pages = const [HomePage(), CatalogPage(), RequestPage(), AccountPage()];
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('كهربا لينك', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
            const SizedBox(width: 6),
          ],
        ),
        body: pages[selected],
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category), label: 'المنتجات'),
            NavigationDestination(icon: Icon(Icons.request_quote_outlined), selectedIcon: Icon(Icons.request_quote), label: 'طلب عرض'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [navy, blue]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('كل احتياجات الكهرباء في مكان واحد', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('قارن عروض الموردين واطلب منتجاتك بسهولة.', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 18),
            _SearchBox(),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionTitle('تصفح الأقسام'),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(child: CategoryTile(icon: Icons.cable, title: 'كابلات')),
          SizedBox(width: 12),
          Expanded(child: CategoryTile(icon: Icons.lightbulb_outline, title: 'إضاءة')),
        ]),
        const SizedBox(height: 22),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
    child: const TextField(
      decoration: InputDecoration(border: InputBorder.none, hintText: 'ابحث عن كابل أو منتج أو ماركة', prefixIcon: Icon(Icons.search)),
    ),
  );
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void open(BuildContext context, Widget page) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: page)),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: db.auth.onAuthStateChange,
        builder: (context, _) {
          final user = db.auth.currentUser;
          return ListView(padding: const EdgeInsets.all(16), children: [
            const SectionTitle('حسابي'),
            const SizedBox(height: 12),
            if (user == null)
              _AccountRow(icon: Icons.person, title: 'تسجيل الدخول / إنشاء حساب', onTap: () => open(context, const LoginPage()))
            else ...[
              Text(user.email ?? ''),
              _AccountRow(icon: Icons.receipt_long, title: 'طلباتي وعروض الأسعار', onTap: () => open(context, const MyRequestsPage())),
              _AccountRow(icon: Icons.logout, title: 'تسجيل الخروج', onTap: () => db.auth.signOut()),
            ],
          ]);
        },
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy));
}

class CategoryTile extends StatelessWidget {
  final IconData icon; final String title;
  const CategoryTile({required this.icon, required this.title, super.key});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      Icon(icon, size: 34, color: blue), const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    ])),
  );
}

class _AccountRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _AccountRow({
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  static const types = {'individual': 'فرد', 'technician': 'فني', 'contractor': 'مقاول', 'trader': 'تاجر', 'company': 'شركة'};
  String customerType = 'individual';
  final extra = {
    for (final k in ['business_name', 'commercial_register', 'tax_number', 'city', 'address', 'technician_specialty'])
      k: TextEditingController(),
  };
  bool isLoading = false;
  bool isSignUp = false;

  bool get isBusiness => ['contractor', 'trader', 'company'].contains(customerType);

  List<String> get visibleKeys => [
        if (isBusiness) ...['business_name', 'commercial_register', 'tax_number'],
        if (customerType == 'technician') 'technician_specialty',
        'city',
        'address',
      ];

  static const labels = {
    'business_name': 'اسم النشاط / الشركة',
    'commercial_register': 'السجل التجاري (اختياري)',
    'tax_number': 'الرقم الضريبي (اختياري)',
    'technician_specialty': 'تخصص الفني',
    'city': 'المدينة',
    'address': 'العنوان',
  };

  Future<void> submit() async {
    setState(() => isLoading = true);

    try {
      if (isSignUp) {
        await Supabase.instance.client.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          data: {
            'full_name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'customer_type': customerType,
            for (final k in visibleKeys) k: extra[k]!.text.trim(),
          },
        );
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSignUp
                ? 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني إذا طُلب ذلك.'
                : 'تم تسجيل الدخول بنجاح',
          ),
        ),
      );

      if (!isSignUp) {
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> resetPassword() async {
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        emailController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال رابط استعادة كلمة المرور')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    for (final c in extra.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.electrical_services, size: 65, color: blue),
              const SizedBox(height: 20),
              if (isSignUp) ...[
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'الاسم', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الموبايل', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: customerType,
                  decoration: const InputDecoration(labelText: 'نوع العميل', border: OutlineInputBorder()),
                  items: [for (final t in types.entries) DropdownMenuItem(value: t.key, child: Text(t.value))],
                  onChanged: (v) => setState(() => customerType = v!),
                ),
                const SizedBox(height: 16),
                for (final k in visibleKeys) ...[
                  TextField(key: ValueKey(k), controller: extra[k], decoration: InputDecoration(labelText: labels[k], border: const OutlineInputBorder())),
                  const SizedBox(height: 16),
                ],
              ],
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submit,
                  child: Text(
                    isLoading
                        ? 'جاري التنفيذ...'
                        : isSignUp
                            ? 'إنشاء حساب'
                            : 'دخول',
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() => isSignUp = !isSignUp);
                },
                child: Text(
                  isSignUp
                      ? 'لديك حساب؟ سجل الدخول'
                      : 'إنشاء حساب جديد',
                ),
              ),
              TextButton(
                onPressed: resetPassword,
                child: const Text('نسيت كلمة المرور؟'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
