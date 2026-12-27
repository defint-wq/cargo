part of '../app.dart';

class _ClothyCargoAppState extends State<ClothyCargoApp> {
  GoRouter? _router;

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(widget.authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ParcelProvider(widget.parcelRepository),
        ),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.read<AuthProvider>();
          _router ??= createAppRouter(auth);
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Clothy Cargo',
            theme: AppTheme.lightTheme,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
