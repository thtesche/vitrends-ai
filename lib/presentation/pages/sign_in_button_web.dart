import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as web_plugin;

Widget buildWebSignInButton() {
  return web_plugin.renderButton(
    configuration: web_plugin.GSIButtonConfiguration(
      type: web_plugin.GSIButtonType.standard,
      theme: web_plugin.GSIButtonTheme.filledBlue,
      size: web_plugin.GSIButtonSize.large,
      text: web_plugin.GSIButtonText.signinWith,
    ),
  );
}
