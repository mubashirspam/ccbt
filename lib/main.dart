import 'package:ccbt_survey/provider/option_template_provider.dart';
import 'package:ccbt_survey/utils/environment_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'provider/provider.dart';
import 'utils/routes.dart';

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // Initialize environment configuration for production
  EnvironmentConfig.initialize(
    environment: Environment.production,
  );
  
  initializeApp();
  runApp(const MyApp());
}

Future<void> initializeApp() async {
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SurveyProvider()),
          ChangeNotifierProvider(create: (_) => QuestionProvider()),
          ChangeNotifierProvider(create: (_) => AnswerOptionProvider()),
          ChangeNotifierProvider(create: (_) => ParticipantProvider()),
          ChangeNotifierProvider(create: (_) => ResponseProvider()),
          ChangeNotifierProvider(create: (_) => PersonProvider()),
          ChangeNotifierProvider(create: (_) => OptionTemplateProvider()),
        ],
        child: MaterialApp(
          title: 'Autographa Survey Dashboard',
          debugShowCheckedModeBanner: EnvironmentConfig.isDevelopment,
          onGenerateRoute: (settings) {
            final route = settings.name;
            final builder = routes[route];
            if (builder != null) {
              return MaterialPageRoute(builder: builder);
            } else {
              return null;
            }
          },
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            useMaterial3: true,
          ),
          initialRoute: Routes.home,
          routes: routes,
        ));
  }
}
