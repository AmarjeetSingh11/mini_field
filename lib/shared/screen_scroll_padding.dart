import 'package:flutter/material.dart';

EdgeInsets screenScrollPadding(BuildContext context) {
  return EdgeInsets.fromLTRB(
    16,
    16,
    16,
    16 + MediaQuery.viewPaddingOf(context).bottom + 24,
  );
}
