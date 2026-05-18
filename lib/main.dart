import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

List<String> historyList = [];

Future<void> saveHistory() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList('history', historyList);
}

Future<void> loadHistory() async {
  final prefs = await SharedPreferences.getInstance();
  historyList = prefs.getStringList('history') ?? [];
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadHistory();
  runApp(const MyApp());
}

String formatNumber(double value) {
  if (value == value.toInt()) return value.toInt().toString();
  return value.toStringAsFixed(4);
}

String formatResistance(double value) {
  if (value >= 1000000) return "${formatNumber(value / 1000000)} MΩ";
  if (value >= 1000) return "${formatNumber(value / 1000)} kΩ";
  return "${formatNumber(value)} Ω";
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class CalculatorTool {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;

  const CalculatorTool({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.page,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedBranch = "Tüm Hesaplamalar";

  List<CalculatorTool> getTools() {
    if (selectedBranch == "Matematik") return mathTools;
    if (selectedBranch == "Elektrik - Elektronik") return electricalTools;
    if (selectedBranch == "Makine / Fizik") return mechanicTools;

    return [
      ...mathTools,
      ...electricalTools,
      ...mechanicTools,
      const CalculatorTool(
        title: "Geçmiş",
        subtitle: "Kayıtlı işlemler",
        icon: Icons.history,
        page: HistoryPage(),
      ),
    ];
  }

  static const List<CalculatorTool> mathTools = [
    CalculatorTool(
      title: "Standart",
      subtitle: "Temel dört işlem",
      icon: Icons.calculate,
      page: StandardCalculatorPage(),
    ),
    CalculatorTool(
      title: "Bilimsel",
      subtitle: "Trigonometrik işlemler",
      icon: Icons.science,
      page: ScientificCalculatorPage(),
    ),
    CalculatorTool(
      title: "Denklem",
      subtitle: "1. ve 2. derece denklem",
      icon: Icons.functions,
      page: EquationSolverPage(),
    ),
    CalculatorTool(
      title: "Matris",
      subtitle: "Toplama, çarpma, determinant",
      icon: Icons.grid_3x3,
      page: MatrixPage(),
    ),
    CalculatorTool(
      title: "Derece / Radyan",
      subtitle: "Açı dönüşümleri",
      icon: Icons.swap_horiz,
      page: DegreeRadianPage(),
    ),
  ];

  static const List<CalculatorTool> electricalTools = [
    CalculatorTool(
      title: "Ohm Kanunu",
      subtitle: "V = I × R",
      icon: Icons.electrical_services,
      page: OhmLawPage(),
    ),
    CalculatorTool(
      title: "Güç Hesabı",
      subtitle: "P = V × I",
      icon: Icons.bolt,
      page: ElectricPowerPage(),
    ),
    CalculatorTool(
      title: "Üç Faz Güç",
      subtitle: "P = √3 × V × I × cosφ",
      icon: Icons.power,
      page: ThreePhasePowerPage(),
    ),
    CalculatorTool(
      title: "AC Empedans",
      subtitle: "XL, XC ve Z hesabı",
      icon: Icons.waves,
      page: ImpedancePage(),
    ),
    CalculatorTool(
      title: "Direnç Renk Kodu",
      subtitle: "Renk bantlarından direnç bul",
      icon: Icons.color_lens,
      page: ResistorColorCodePage(),
    ),
  ];

  static const List<CalculatorTool> mechanicTools = [
    CalculatorTool(
      title: "Kuvvet",
      subtitle: "F = m × a",
      icon: Icons.speed,
      page: ForcePage(),
    ),
    CalculatorTool(
      title: "Kinetik Enerji",
      subtitle: "E = 1/2mv²",
      icon: Icons.energy_savings_leaf,
      page: KineticEnergyPage(),
    ),
    CalculatorTool(
      title: "Basınç",
      subtitle: "P = F / A",
      icon: Icons.compress,
      page: PressurePage(),
    ),
    CalculatorTool(
      title: "Açısal Momentum",
      subtitle: "L = I × ω",
      icon: Icons.rotate_right,
      page: AngularMomentumPage(),
    ),
  ];

  Widget drawerItem(String title, IconData icon) {
    final active = selectedBranch == title;

    return ListTile(
      leading: Icon(icon, color: active ? Colors.orange : Colors.white70),
      title: Text(
        title,
        style: TextStyle(
          color: active ? Colors.orange : Colors.white,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() => selectedBranch = title);
        Navigator.pop(context);
      },
    );
  }

  Widget menuCard(BuildContext context, CalculatorTool tool) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => tool.page));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.orange.withOpacity(0.35)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.orange.withOpacity(0.18),
              child: Icon(tool.icon, color: Colors.orange),
            ),
            const Spacer(),
            Text(
              tool.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tool.subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.bottomRight,
              child: Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 15),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tools = getTools();

    return Scaffold(
      backgroundColor: Colors.black,
      drawer: Drawer(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Colors.grey[900],
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.engineering, color: Colors.orange, size: 42),
                    SizedBox(height: 12),
                    Text(
                      "Mühendislik Dalları",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text("Hesaplama türünü seç", style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              drawerItem("Tüm Hesaplamalar", Icons.apps),
              drawerItem("Matematik", Icons.functions),
              drawerItem("Elektrik - Elektronik", Icons.electrical_services),
              drawerItem("Makine / Fizik", Icons.precision_manufacturing),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        title: const Text("Mühendis Asistanı"),
        backgroundColor: Colors.black,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.withOpacity(0.35), Colors.grey.shade900],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.orange.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mühendis Asistanı",
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      selectedBranch,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Seçilen mühendislik alanına özel hesaplama araçları.",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                "Hesaplama Araçları",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  itemCount: tools.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.95,
                  ),
                  itemBuilder: (context, index) => menuCard(context, tools[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CommonInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const CommonInput({super.key, required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white38),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.orange),
        ),
      ),
    );
  }
}

class ResultText extends StatelessWidget {
  final String text;

  const ResultText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold),
    );
  }
}

class SimpleCalcPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SimpleCalcPage({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(title), backgroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class StandardCalculatorPage extends StatefulWidget {
  const StandardCalculatorPage({super.key});

  @override
  State<StandardCalculatorPage> createState() => _StandardCalculatorPageState();
}

class _StandardCalculatorPageState extends State<StandardCalculatorPage> {
  String display = "";

  void add(String v) => setState(() => display += v);
  void clear() => setState(() => display = "");

  void deleteLast() {
    setState(() {
      if (display.isNotEmpty) display = display.substring(0, display.length - 1);
    });
  }

  void calculate() {
    try {
      final old = display;
      final exp = Parser().parse(display);
      final result = exp.evaluate(EvaluationType.REAL, ContextModel());
      final finalResult = formatNumber(result);

      setState(() => display = finalResult);

      historyList.add("$old = $finalResult");
      saveHistory();
    } catch (e) {
      setState(() => display = "Hata");
    }
  }

  Widget btn(String text) {
    Color color = Colors.grey[850]!;

    if (text == "=") color = Colors.orange;
    if (text == "⌫") color = Colors.red;

    return GestureDetector(
      onTap: () {
        if (text == "C") {
          clear();
        } else if (text == "=") {
          calculate();
        } else if (text == "⌫") {
          deleteLast();
        } else if (text != "") {
          add(text);
        }
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: text == "" ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 26, color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      "",
      "",
      "",
      "⌫",
      "7",
      "8",
      "9",
      "/",
      "4",
      "5",
      "6",
      "*",
      "1",
      "2",
      "3",
      "-",
      "C",
      "0",
      "=",
      "+",
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Standart Hesap Makinesi"),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Text(
                display.isEmpty ? "0" : display,
                style: const TextStyle(fontSize: 48, color: Colors.white),
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 4,
            children: buttons.map(btn).toList(),
          ),
        ],
      ),
    );
  }
}

class ScientificCalculatorPage extends StatefulWidget {
  const ScientificCalculatorPage({super.key});

  @override
  State<ScientificCalculatorPage> createState() => _ScientificCalculatorPageState();
}

class _ScientificCalculatorPageState extends State<ScientificCalculatorPage> {
  String display = "";

  String get visibleDisplay => display.replaceAll("sqrt(", "√(");

  void add(String v) => setState(() => display += v);
  void clear() => setState(() => display = "");

  void deleteLast() {
    setState(() {
      if (display.isNotEmpty) display = display.substring(0, display.length - 1);
    });
  }

  void calculate() {
    try {
      final old = visibleDisplay;
      final exp = Parser().parse(display);
      final result = exp.evaluate(EvaluationType.REAL, ContextModel());
      final finalResult = formatNumber(result);

      setState(() => display = finalResult);

      historyList.add("$old = $finalResult");
      saveHistory();
    } catch (e) {
      setState(() => display = "Hata");
    }
  }

  Widget btn(String text) {
    Color color = Colors.grey[850]!;

    if (text == "=") color = Colors.orange;
    if (text == "⌫") color = Colors.red;

    return GestureDetector(
      onTap: () {
        if (text == "C") {
          clear();
        } else if (text == "=") {
          calculate();
        } else if (text == "⌫") {
          deleteLast();
        } else if (text == "√") {
          add("sqrt(");
        } else if (text == "π") {
          add(pi.toString());
        } else if (text == "e") {
          add(e.toString());
        } else {
          add(text);
        }
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      "sin(",
      "cos(",
      "tan(",
      "⌫",
      "√",
      "log(",
      "(",
      ")",
      "π",
      "e",
      "^",
      "%",
      "7",
      "8",
      "9",
      "/",
      "4",
      "5",
      "6",
      "*",
      "1",
      "2",
      "3",
      "-",
      "0",
      "C",
      "=",
      "+",
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Bilimsel Hesap Makinesi"),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Text(
                display.isEmpty ? "0" : visibleDisplay,
                style: const TextStyle(fontSize: 42, color: Colors.white),
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 4,
            children: buttons.map(btn).toList(),
          ),
        ],
      ),
    );
  }
}

class EquationSolverPage extends StatefulWidget {
  const EquationSolverPage({super.key});

  @override
  State<EquationSolverPage> createState() => _EquationSolverPageState();
}

class _EquationSolverPageState extends State<EquationSolverPage> {
  final linearAController = TextEditingController();
  final linearBController = TextEditingController();
  final quadAController = TextEditingController();
  final quadBController = TextEditingController();
  final quadCController = TextEditingController();

  String linearResult = "";
  String quadResult = "";

  void solveLinear() {
    try {
      final a = double.parse(linearAController.text);
      final b = double.parse(linearBController.text);

      if (a == 0) {
        setState(() => linearResult = "a değeri 0 olamaz");
        return;
      }

      final x = -b / a;

      setState(() => linearResult = "x = ${formatNumber(x)}");

      historyList.add("1. Derece Denklem → x = ${formatNumber(x)}");
      saveHistory();
    } catch (e) {
      setState(() => linearResult = "Hatalı giriş");
    }
  }

  void solveQuadratic() {
    try {
      final a = double.parse(quadAController.text);
      final b = double.parse(quadBController.text);
      final c = double.parse(quadCController.text);

      if (a == 0) {
        setState(() => quadResult = "a değeri 0 olamaz");
        return;
      }

      final delta = b * b - 4 * a * c;

      if (delta > 0) {
        final x1 = (-b + sqrt(delta)) / (2 * a);
        final x2 = (-b - sqrt(delta)) / (2 * a);

        setState(() {
          quadResult =
          "Δ = ${formatNumber(delta)}\nx₁ = ${formatNumber(x1)}\nx₂ = ${formatNumber(x2)}";
        });

        historyList.add(
          "2. Derece Denklem → x₁=${formatNumber(x1)}, x₂=${formatNumber(x2)}",
        );
      } else if (delta == 0) {
        final x = -b / (2 * a);

        setState(() {
          quadResult = "Δ = 0\nÇift katlı kök: x = ${formatNumber(x)}";
        });

        historyList.add("2. Derece Denklem → x=${formatNumber(x)}");
      } else {
        setState(() {
          quadResult = "Δ = ${formatNumber(delta)}\nReel kök yok.";
        });

        historyList.add("2. Derece Denklem → Reel kök yok");
      }

      saveHistory();
    } catch (e) {
      setState(() => quadResult = "Hatalı giriş");
    }
  }

  @override
  void dispose() {
    linearAController.dispose();
    linearBController.dispose();
    quadAController.dispose();
    quadBController.dispose();
    quadCController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Denklem Çözücü",
      children: [
        const Text(
          "1. Dereceden Denklem",
          style: TextStyle(color: Colors.orange, fontSize: 24),
        ),
        const Text(
          "ax + b = 0",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        CommonInput(controller: linearAController, label: "a değeri"),
        CommonInput(controller: linearBController, label: "b değeri"),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: solveLinear,
          child: const Text("1. Derece Denklem Çöz"),
        ),
        const SizedBox(height: 15),
        ResultText(linearResult),
        const Divider(color: Colors.white54, height: 45),
        const Text(
          "2. Dereceden Denklem",
          style: TextStyle(color: Colors.orange, fontSize: 24),
        ),
        const Text(
          "ax² + bx + c = 0",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        CommonInput(controller: quadAController, label: "a değeri"),
        CommonInput(controller: quadBController, label: "b değeri"),
        CommonInput(controller: quadCController, label: "c değeri"),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: solveQuadratic,
          child: const Text("2. Derece Denklem Çöz"),
        ),
        const SizedBox(height: 15),
        ResultText(quadResult),
      ],
    );
  }
}

class MatrixPage extends StatefulWidget {
  const MatrixPage({super.key});

  @override
  State<MatrixPage> createState() => _MatrixPageState();
}

class _MatrixPageState extends State<MatrixPage> {
  final a11 = TextEditingController();
  final a12 = TextEditingController();
  final a21 = TextEditingController();
  final a22 = TextEditingController();

  final b11 = TextEditingController();
  final b12 = TextEditingController();
  final b21 = TextEditingController();
  final b22 = TextEditingController();

  String result = "";

  int v(TextEditingController c) => int.parse(c.text);

  void addMatrices() {
    try {
      final r11 = v(a11) + v(b11);
      final r12 = v(a12) + v(b12);
      final r21 = v(a21) + v(b21);
      final r22 = v(a22) + v(b22);

      setState(() => result = "[ $r11   $r12 ]\n[ $r21   $r22 ]");

      historyList.add("A + B = [[$r11,$r12],[$r21,$r22]]");
      saveHistory();
    } catch (e) {
      setState(() => result = "Hatalı giriş");
    }
  }

  void multiplyMatrices() {
    try {
      final r11 = v(a11) * v(b11) + v(a12) * v(b21);
      final r12 = v(a11) * v(b12) + v(a12) * v(b22);
      final r21 = v(a21) * v(b11) + v(a22) * v(b21);
      final r22 = v(a21) * v(b12) + v(a22) * v(b22);

      setState(() => result = "[ $r11   $r12 ]\n[ $r21   $r22 ]");

      historyList.add("A × B = [[$r11,$r12],[$r21,$r22]]");
      saveHistory();
    } catch (e) {
      setState(() => result = "Hatalı giriş");
    }
  }

  void determinantA() {
    try {
      final det = v(a11) * v(a22) - v(a12) * v(a21);

      setState(() => result = "Determinant(A) = $det");

      historyList.add("Determinant(A) = $det");
      saveHistory();
    } catch (e) {
      setState(() => result = "Hatalı giriş");
    }
  }

  Widget inputBox(TextEditingController c) {
    return SizedBox(
      width: 65,
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        style: const TextStyle(color: Colors.white, fontSize: 20),
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget matrix(String title, List<TextEditingController> c) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.orange, fontSize: 22),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            inputBox(c[0]),
            const SizedBox(width: 10),
            inputBox(c[1]),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            inputBox(c[2]),
            const SizedBox(width: 10),
            inputBox(c[3]),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    for (final c in [a11, a12, a21, a22, b11, b12, b21, b22]) {
      c.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Matris İşlemleri",
      children: [
        matrix("Matris A", [a11, a12, a21, a22]),
        const SizedBox(height: 30),
        matrix("Matris B", [b11, b12, b21, b22]),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: addMatrices,
          child: const Text("A + B Topla"),
        ),
        ElevatedButton(
          onPressed: multiplyMatrices,
          child: const Text("A × B Çarp"),
        ),
        ElevatedButton(
          onPressed: determinantA,
          child: const Text("Determinant(A)"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class DegreeRadianPage extends StatefulWidget {
  const DegreeRadianPage({super.key});

  @override
  State<DegreeRadianPage> createState() => _DegreeRadianPageState();
}

class _DegreeRadianPageState extends State<DegreeRadianPage> {
  final inputController = TextEditingController();

  String result = "";

  void toRadian() {
    try {
      final deg = double.parse(inputController.text);
      final rad = deg * pi / 180;

      setState(() => result = "$deg° = ${rad.toStringAsFixed(4)} rad");

      historyList.add("$deg° → ${rad.toStringAsFixed(4)} rad");
      saveHistory();
    } catch (e) {
      setState(() => result = "Hatalı giriş");
    }
  }

  void toDegree() {
    try {
      final rad = double.parse(inputController.text);
      final deg = rad * 180 / pi;

      setState(() => result = "${rad.toStringAsFixed(4)} rad = ${deg.toStringAsFixed(2)}°");

      historyList.add("${rad.toStringAsFixed(4)} rad → ${deg.toStringAsFixed(2)}°");
      saveHistory();
    } catch (e) {
      setState(() => result = "Hatalı giriş");
    }
  }

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Derece ↔ Radyan",
      children: [
        CommonInput(controller: inputController, label: "Değer gir"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: toRadian,
          child: const Text("Derece → Radyan"),
        ),
        ElevatedButton(
          onPressed: toDegree,
          child: const Text("Radyan → Derece"),
        ),
        const SizedBox(height: 20),
        ResultText(result),
      ],
    );
  }
}

class OhmLawPage extends StatefulWidget {
  const OhmLawPage({super.key});

  @override
  State<OhmLawPage> createState() => _OhmLawPageState();
}

class _OhmLawPageState extends State<OhmLawPage> {
  final currentController = TextEditingController();
  final resistanceController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final i = double.parse(currentController.text);
      final r = double.parse(resistanceController.text);
      final v = i * r;

      setState(() => result = "V = ${formatNumber(v)} Volt");

      historyList.add("Ohm Kanunu: V = I × R = ${formatNumber(v)} V");
      saveHistory();
    } catch (e) {
      setState(() => result = "Akım ve direnç değerlerini gir.");
    }
  }

  @override
  void dispose() {
    currentController.dispose();
    resistanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Ohm Kanunu",
      children: [
        CommonInput(controller: currentController, label: "Akım I (Amper)"),
        CommonInput(controller: resistanceController, label: "Direnç R (Ohm)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("V = I × R Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class ElectricPowerPage extends StatefulWidget {
  const ElectricPowerPage({super.key});

  @override
  State<ElectricPowerPage> createState() => _ElectricPowerPageState();
}

class _ElectricPowerPageState extends State<ElectricPowerPage> {
  final voltageController = TextEditingController();
  final currentController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final v = double.parse(voltageController.text);
      final i = double.parse(currentController.text);
      final p = v * i;

      setState(() => result = "P = ${formatNumber(p)} Watt");

      historyList.add("Güç: P = V × I = ${formatNumber(p)} W");
      saveHistory();
    } catch (e) {
      setState(() => result = "Gerilim ve akım değerlerini gir.");
    }
  }

  @override
  void dispose() {
    voltageController.dispose();
    currentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Güç Hesabı",
      children: [
        CommonInput(controller: voltageController, label: "Gerilim V (Volt)"),
        CommonInput(controller: currentController, label: "Akım I (Amper)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("P = V × I Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class ThreePhasePowerPage extends StatefulWidget {
  const ThreePhasePowerPage({super.key});

  @override
  State<ThreePhasePowerPage> createState() => _ThreePhasePowerPageState();
}

class _ThreePhasePowerPageState extends State<ThreePhasePowerPage> {
  final voltageController = TextEditingController();
  final currentController = TextEditingController();
  final cosPhiController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final v = double.parse(voltageController.text);
      final i = double.parse(currentController.text);
      final cosPhi = double.parse(cosPhiController.text);
      final p = sqrt(3) * v * i * cosPhi;

      setState(() => result = "3 Faz Güç = ${formatNumber(p)} Watt");

      historyList.add("3 Faz Güç: P = √3 × V × I × cosφ = ${formatNumber(p)} W");
      saveHistory();
    } catch (e) {
      setState(() => result = "V, I ve cosφ değerlerini gir.");
    }
  }

  @override
  void dispose() {
    voltageController.dispose();
    currentController.dispose();
    cosPhiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Üç Faz Güç",
      children: [
        CommonInput(controller: voltageController, label: "Hat Gerilimi V"),
        CommonInput(controller: currentController, label: "Akım I"),
        CommonInput(controller: cosPhiController, label: "Güç Katsayısı cosφ"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("3 Faz Güç Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class ImpedancePage extends StatefulWidget {
  const ImpedancePage({super.key});

  @override
  State<ImpedancePage> createState() => _ImpedancePageState();
}

class _ImpedancePageState extends State<ImpedancePage> {
  final rController = TextEditingController();
  final fController = TextEditingController();
  final lController = TextEditingController();
  final cController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final r = double.parse(rController.text);
      final f = double.parse(fController.text);
      final l = double.parse(lController.text) / 1000;
      final c = double.parse(cController.text) / 1000000;

      final xl = 2 * pi * f * l;
      final xc = 1 / (2 * pi * f * c);
      final z = sqrt(pow(r, 2) + pow((xl - xc), 2));

      setState(() {
        result =
        "XL = ${formatNumber(xl)} Ω\nXC = ${formatNumber(xc)} Ω\nZ = ${formatNumber(z)} Ω";
      });

      historyList.add("AC Empedans: Z = ${formatNumber(z)} Ω");
      saveHistory();
    } catch (e) {
      setState(() => result = "R, f, L ve C değerlerini gir.");
    }
  }

  @override
  void dispose() {
    rController.dispose();
    fController.dispose();
    lController.dispose();
    cController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "AC Devre Empedansı",
      children: [
        CommonInput(controller: rController, label: "Direnç R (Ω)"),
        CommonInput(controller: fController, label: "Frekans f (Hz)"),
        CommonInput(controller: lController, label: "Endüktans L (mH)"),
        CommonInput(controller: cController, label: "Kapasitans C (µF)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("Empedans Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class ResistorColorCodePage extends StatefulWidget {
  const ResistorColorCodePage({super.key});

  @override
  State<ResistorColorCodePage> createState() => _ResistorColorCodePageState();
}

class _ResistorColorCodePageState extends State<ResistorColorCodePage> {
  String firstBand = "Kahverengi";
  String secondBand = "Siyah";
  String multiplierBand = "Kırmızı";
  String toleranceBand = "Altın";

  String result = "";

  final Map<String, int> digitValues = {
    "Siyah": 0,
    "Kahverengi": 1,
    "Kırmızı": 2,
    "Turuncu": 3,
    "Sarı": 4,
    "Yeşil": 5,
    "Mavi": 6,
    "Mor": 7,
    "Gri": 8,
    "Beyaz": 9,
  };

  final Map<String, double> multipliers = {
    "Siyah": 1,
    "Kahverengi": 10,
    "Kırmızı": 100,
    "Turuncu": 1000,
    "Sarı": 10000,
    "Yeşil": 100000,
    "Mavi": 1000000,
    "Mor": 10000000,
    "Gri": 100000000,
    "Beyaz": 1000000000,
    "Altın": 0.1,
    "Gümüş": 0.01,
  };

  final Map<String, String> tolerances = {
    "Kahverengi": "±1%",
    "Kırmızı": "±2%",
    "Yeşil": "±0.5%",
    "Mavi": "±0.25%",
    "Mor": "±0.1%",
    "Gri": "±0.05%",
    "Altın": "±5%",
    "Gümüş": "±10%",
  };

  final Map<String, Color> colorMap = {
    "Siyah": Colors.black,
    "Kahverengi": Colors.brown,
    "Kırmızı": Colors.red,
    "Turuncu": Colors.orange,
    "Sarı": Colors.yellow,
    "Yeşil": Colors.green,
    "Mavi": Colors.blue,
    "Mor": Colors.purple,
    "Gri": Colors.grey,
    "Beyaz": Colors.white,
    "Altın": Color(0xFFFFD700),
    "Gümüş": Color(0xFFC0C0C0),
  };

  Widget bandDropdown({
    required String title,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.orange,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: DropdownButton<String>(
            value: value,
            dropdownColor: Colors.grey[900],
            isExpanded: true,
            underline: const SizedBox(),
            iconEnabledColor: Colors.orange,
            style: const TextStyle(color: Colors.white),
            items: items.map((colorName) {
              return DropdownMenuItem(
                value: colorName,
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: colorMap[colorName],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white54),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(colorName),
                  ],
                ),
              );
            }).toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget resistorBand(String colorName) {
    return Container(
      width: 14,
      height: 58,
      color: colorMap[colorName],
    );
  }

  Widget resistorPreview() {
    return Container(
      height: 90,
      margin: const EdgeInsets.only(bottom: 24),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 280, height: 8, color: Colors.grey[500]),
            Container(
              width: 210,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFE8D3A2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.brown, width: 1),
              ),
            ),
            Positioned(left: 95, child: resistorBand(firstBand)),
            Positioned(left: 130, child: resistorBand(secondBand)),
            Positioned(left: 165, child: resistorBand(multiplierBand)),
            Positioned(left: 220, child: resistorBand(toleranceBand)),
          ],
        ),
      ),
    );
  }

  void calculateResistance() {
    final first = digitValues[firstBand]!;
    final second = digitValues[secondBand]!;
    final multiplier = multipliers[multiplierBand]!;
    final tolerance = tolerances[toleranceBand]!;

    final resistance = ((first * 10) + second) * multiplier;
    final finalResult = "${formatResistance(resistance)} $tolerance";

    setState(() => result = "Direnç Değeri:\n$finalResult");

    historyList.add(
      "Direnç Renk Kodu: $firstBand-$secondBand-$multiplierBand-$toleranceBand = $finalResult",
    );
    saveHistory();
  }

  @override
  Widget build(BuildContext context) {
    final digitColors = digitValues.keys.toList();
    final multiplierColors = multipliers.keys.toList();
    final toleranceColors = tolerances.keys.toList();

    return SimpleCalcPage(
      title: "Direnç Renk Kodu",
      children: [
        const Text(
          "4 bantlı direnç için renkleri sırayla seç.",
          style: TextStyle(color: Colors.white70, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        resistorPreview(),
        bandDropdown(
          title: "1. Bant",
          value: firstBand,
          items: digitColors,
          onChanged: (v) => setState(() => firstBand = v),
        ),
        bandDropdown(
          title: "2. Bant",
          value: secondBand,
          items: digitColors,
          onChanged: (v) => setState(() => secondBand = v),
        ),
        bandDropdown(
          title: "Çarpan Bant",
          value: multiplierBand,
          items: multiplierColors,
          onChanged: (v) => setState(() => multiplierBand = v),
        ),
        bandDropdown(
          title: "Tolerans Bant",
          value: toleranceBand,
          items: toleranceColors,
          onChanged: (v) => setState(() => toleranceBand = v),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: calculateResistance,
          child: const Text("Direnci Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class ForcePage extends StatefulWidget {
  const ForcePage({super.key});

  @override
  State<ForcePage> createState() => _ForcePageState();
}

class _ForcePageState extends State<ForcePage> {
  final massController = TextEditingController();
  final accelerationController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final m = double.parse(massController.text);
      final a = double.parse(accelerationController.text);
      final f = m * a;

      setState(() => result = "F = ${formatNumber(f)} Newton");

      historyList.add("Kuvvet: F = m × a = ${formatNumber(f)} N");
      saveHistory();
    } catch (e) {
      setState(() => result = "Kütle ve ivme değerlerini gir.");
    }
  }

  @override
  void dispose() {
    massController.dispose();
    accelerationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Kuvvet Hesabı",
      children: [
        CommonInput(controller: massController, label: "Kütle m (kg)"),
        CommonInput(controller: accelerationController, label: "İvme a (m/s²)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("F = m × a Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class KineticEnergyPage extends StatefulWidget {
  const KineticEnergyPage({super.key});

  @override
  State<KineticEnergyPage> createState() => _KineticEnergyPageState();
}

class _KineticEnergyPageState extends State<KineticEnergyPage> {
  final massController = TextEditingController();
  final velocityController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final m = double.parse(massController.text);
      final v = double.parse(velocityController.text);
      final e = 0.5 * m * v * v;

      setState(() => result = "E = ${formatNumber(e)} Joule");

      historyList.add("Kinetik Enerji: E = 1/2mv² = ${formatNumber(e)} J");
      saveHistory();
    } catch (e) {
      setState(() => result = "Kütle ve hız değerlerini gir.");
    }
  }

  @override
  void dispose() {
    massController.dispose();
    velocityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Kinetik Enerji",
      children: [
        CommonInput(controller: massController, label: "Kütle m (kg)"),
        CommonInput(controller: velocityController, label: "Hız v (m/s)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("Kinetik Enerji Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class PressurePage extends StatefulWidget {
  const PressurePage({super.key});

  @override
  State<PressurePage> createState() => _PressurePageState();
}

class _PressurePageState extends State<PressurePage> {
  final forceController = TextEditingController();
  final areaController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final f = double.parse(forceController.text);
      final a = double.parse(areaController.text);
      final p = f / a;

      setState(() => result = "P = ${formatNumber(p)} Pascal");

      historyList.add("Basınç: P = F / A = ${formatNumber(p)} Pa");
      saveHistory();
    } catch (e) {
      setState(() => result = "Kuvvet ve alan değerlerini gir.");
    }
  }

  @override
  void dispose() {
    forceController.dispose();
    areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Basınç Hesabı",
      children: [
        CommonInput(controller: forceController, label: "Kuvvet F (N)"),
        CommonInput(controller: areaController, label: "Alan A (m²)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("P = F / A Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class AngularMomentumPage extends StatefulWidget {
  const AngularMomentumPage({super.key});

  @override
  State<AngularMomentumPage> createState() => _AngularMomentumPageState();
}

class _AngularMomentumPageState extends State<AngularMomentumPage> {
  final inertiaController = TextEditingController();
  final omegaController = TextEditingController();

  String result = "";

  void calculate() {
    try {
      final inertia = double.parse(inertiaController.text);
      final omega = double.parse(omegaController.text);
      final angularMomentum = inertia * omega;

      setState(() {
        result = "L = ${formatNumber(angularMomentum)} kg·m²/s";
      });

      historyList.add(
        "Açısal Momentum: L = I × ω = ${formatNumber(angularMomentum)} kg·m²/s",
      );
      saveHistory();
    } catch (e) {
      setState(() => result = "Atalet momenti ve açısal hız değerlerini gir.");
    }
  }

  @override
  void dispose() {
    inertiaController.dispose();
    omegaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleCalcPage(
      title: "Açısal Momentum",
      children: [
        CommonInput(controller: inertiaController, label: "Atalet Momenti I (kg·m²)"),
        CommonInput(controller: omegaController, label: "Açısal Hız ω (rad/s)"),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: calculate,
          child: const Text("L = I × ω Hesapla"),
        ),
        const SizedBox(height: 25),
        ResultText(result),
      ],
    );
  }
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  void clearHistory() {
    setState(() => historyList.clear());
    saveHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Geçmiş İşlemler"),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: clearHistory,
            icon: const Icon(Icons.delete, color: Colors.red),
          ),
        ],
      ),
      body: historyList.isEmpty
          ? const Center(
        child: Text(
          "Henüz işlem yapılmadı.",
          style: TextStyle(color: Colors.white, fontSize: 22),
        ),
      )
          : ListView.builder(
        itemCount: historyList.length,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.grey[900],
            child: ListTile(
              leading: const Icon(Icons.calculate, color: Colors.orange),
              title: Text(
                historyList[index],
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          );
        },
      ),
    );
  }
}