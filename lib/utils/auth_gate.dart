import 'package:flutter/material.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/screens/auth_screen.dart';

Future<bool> requireSignIn(BuildContext context) async {
  final store = AppScope.of(context);
  if (store.isSignedIn) return true;

  final signedIn = await Navigator.of(
    context,
  ).push<bool>(MaterialPageRoute(builder: (_) => const AuthScreen()));
  return signedIn == true && context.mounted;
}
