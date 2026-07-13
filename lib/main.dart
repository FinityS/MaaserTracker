import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maaser_tracker/providers/cash_flow_provider.dart';
import 'package:maaser_tracker/firebase_options.dart';
import 'package:maaser_tracker/models/transaction_type.dart';
import 'package:maaser_tracker/widgets/expenses_list.dart';
import 'package:maaser_tracker/widgets/user_auth.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseUIAuth.configureProviders([
    EmailAuthProvider(),
    // ... other providers
  ]);

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((value) => runApp(
            ChangeNotifierProvider(
              create: (context) => CashFlowProvider(),
              child: MaterialApp(
                routes: {
                  '/expenses': (context) => const UserAuth(),
                  '/income': (context) => const ExpensesList(
                      transactionType: TransactionType.income),
                  '/maaser': (context) => const ExpensesList(
                      transactionType: TransactionType.maaser),
                  '/deduction': (context) => const ExpensesList(
                      transactionType: TransactionType.deductions),
                },
                theme: ThemeData(useMaterial3: true),
                home: const UserAuth(),
              ),
            ),
          ));
}
