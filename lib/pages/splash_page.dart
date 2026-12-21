import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/theme/theme_extensions.dart';

class SplashPage extends ConsumerWidget {
const SplashPage({super.key});
  @override
  Widget build(BuildContext context , ref) {
  final authStatus = ref.watch(authProvider);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/icon/app_logo.png', width: 65, height: 65),
            SizedBox(height: 10,),
            Text("Personal Manager" , style: TextStyle(color: context.colors.primary),),
            SizedBox(height: 10,),
            if (authStatus == AuthStatus.loading)
              CircularProgressIndicator(
                color: context.colors.primary,
                strokeWidth: 2.5,
              ),
            if (authStatus == AuthStatus.error) ...[
              Text("Unable to restore your session"),
              const SizedBox(height: 15),
              _buildTryAgainButton(ref , context),
            ],],
        )),
      )
    );
  }
  Widget _buildTryAgainButton(WidgetRef ref , BuildContext context){
    return MaterialButton(onPressed: (){
      ref.read(authProvider.notifier).restoreSession();
    },

    color: context.colors.primary,
    child: Text("Try Again" , style: TextStyle(color: context.colors.onPrimary),),
    );

  }

}
