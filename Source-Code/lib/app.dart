import 'package:material_ui/material_ui.dart';

import 'models/strayspark_section.dart';
import 'providers/strayspark_state.dart';
import 'routes/app_routes.dart';
import 'screens/management_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_feedback.dart';
import 'widgets/backup_menu_button.dart';

class StraySparkApp extends StatefulWidget {
  const StraySparkApp({
    super.key,
    this.state,
    this.showIntro = true,
    this.splashDuration = const Duration(milliseconds: 1200),
  });

  final StraySparkState? state;
  final bool showIntro;
  final Duration splashDuration;

  @override
  State<StraySparkApp> createState() => _StraySparkAppState();
}

enum _IntroStage { splash, onboarding, ready }

class _StraySparkAppState extends State<StraySparkApp> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final StraySparkState _state;
  late final Future<void> _initialization;
  late final bool _ownsState;
  late _IntroStage _introStage;
  final List<StraySparkSection> _sectionHistory = [StraySparkSection.overview];

  StraySparkSection get _selectedSection => _sectionHistory.last;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? StraySparkState();
    _initialization = _state.initialize();
    _introStage = widget.showIntro ? _IntroStage.splash : _IntroStage.ready;
  }

  @override
  void dispose() {
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  void _navigateToSection(StraySparkSection section) {
    if (section == _selectedSection) return;
    setState(() {
      if (section == StraySparkSection.overview) {
        _sectionHistory
          ..clear()
          ..add(StraySparkSection.overview);
      } else {
        _sectionHistory.add(section);
      }
    });
  }

  void _handleBackNavigation() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
      return;
    }
    if (_sectionHistory.length > 1) {
      setState(() => _sectionHistory.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StraySpark',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(settings, _state),
      home: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _StartupError(message: snapshot.error.toString());
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: AppLoadingView(message: 'Opening StraySpark...'),
            );
          }
          if (_introStage == _IntroStage.splash) {
            return SplashScreen(
              duration: widget.splashDuration,
              onFinished: () {
                if (mounted) {
                  setState(() => _introStage = _IntroStage.onboarding);
                }
              },
            );
          }
          if (_introStage == _IntroStage.onboarding) {
            return OnboardingScreen(
              onComplete: () => setState(() => _introStage = _IntroStage.ready),
            );
          }
          return ListenableBuilder(
            listenable: _state,
            builder: (context, _) => PopScope(
              canPop: _sectionHistory.length <= 1,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  _handleBackNavigation();
                }
              },
              child: Scaffold(
                key: _scaffoldKey,
                appBar: AppBar(
                  title: Text(_selectedSection.label),
                  actions: [BackupMenuButton(state: _state)],
                  leading: _sectionHistory.length > 1
                      ? IconButton(
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _handleBackNavigation,
                        )
                      : Builder(
                          builder: (context) => IconButton(
                            tooltip: 'Open navigation',
                            icon: const Icon(Icons.menu),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                ),
                drawer: NavigationDrawer(
                  selectedIndex: _selectedSection.index,
                  onDestinationSelected: (index) {
                    _navigateToSection(StraySparkSection.values[index]);
                    Navigator.of(context).pop();
                  },
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(28, 16, 16, 8),
                      child: Text(
                        'StraySpark',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    for (final section in StraySparkSection.values)
                      NavigationDrawerDestination(
                        icon: Icon(section.icon),
                        label: Text(section.label),
                      ),
                  ],
                ),
                body: ManagementScreen(state: _state, section: _selectedSection),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AppErrorStateView(
          title: 'Could not open StraySpark',
          message: message,
        ),
      );
}
