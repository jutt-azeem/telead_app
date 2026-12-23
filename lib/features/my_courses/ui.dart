import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const blue = Color(0xFF0961F6), teal = Color(0xFF167F71), navy = Color(0xFF202244),
    orange = Color(0xFFFF6B00), bg = Color(0xFFF5F9FF), soft = Color(0xFFE8F1FF);

AppBar appBar(String title) => AppBar(
    backgroundColor: bg,
    surfaceTintColor: bg,
    elevation: 0,
    foregroundColor: navy,
    title: Text(title,
        style: GoogleFonts.jost(color: navy, fontSize: 21, fontWeight: FontWeight.w600)));

BoxDecoration card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 4))]);

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const BigButton(this.label, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
        backgroundColor: blue,
        minimumSize: const Size.fromHeight(58),
        shape: const StadiumBorder()),
    child: Row(children: [
      Expanded(
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
      const CircleAvatar(
          backgroundColor: Colors.white, child: Icon(Icons.arrow_forward, color: blue)),
    ]),
  );
}

/// Keeps the screen phone-sized on web, with the UI Kit fonts.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  const PhoneFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: bg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Theme(
              data: theme.copyWith(
                  textTheme:
                  theme.textTheme.apply(fontFamily: GoogleFonts.mulish().fontFamily)),
              child: child),
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  const SearchBox({super.key, this.hint = 'Search for ...', this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    padding: const EdgeInsets.only(left: 18, right: 10),
    decoration: card,
    child: Row(children: [
      Expanded(
        child: TextField(
          readOnly: onChanged == null,
          onChanged: onChanged,
          decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFFB4BDC4)),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none),
        ),
      ),
      Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.search, color: Colors.white)),
    ]),
  );
}