import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primarySeedColor = Color.fromRGBO(8, 22, 34, 1.0);
const Color secondarySeedColor = Color(0xFF006FF8);
const Color tertiarySeedColor = Color(0xFFFFFFFF);

final ColorScheme schemeDark = SeedColorScheme.fromSeeds(
  brightness: Brightness.dark,
  primaryKey: primarySeedColor,
  secondaryKey: DefaultColors.buttonColor,
  tertiaryKey: tertiarySeedColor,
  tones: FlexTones.vivid(Brightness.dark),
);

class FontSizes {
  static const verySmall = 12.0;
  static const small = 14.0;
  static const medium = 16.0;
  static const large = 20.0;
  static const veryLarge = 28.0;
}

class DefaultColors {
  static const Color greyText = Color(0xFFB3B9C9);
  static const Color whiteText = Color(0xFFFFFFFF);
  static const Color senderMessage = Color(0xFF7A8194);
  static const Color receiverMessage = Color(0xFF373E4E);
  static const Color sentMessageInput = Color(0xFF3D4354);
  static const Color messageListPage = Color(0xFF292F3F);
  static const Color buttonColor = Color(0xFF24304E);
}

class AppTheme {
  static ThemeData get darkTheme {
    return FlexThemeData.dark(colorScheme: schemeDark).copyWith(
      scaffoldBackgroundColor: const Color.fromRGBO(8, 22, 34, 1.0),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(backgroundColor: WidgetStateProperty.all(DefaultColors.buttonColor))),
      textTheme: TextTheme(
        titleSmall: GoogleFonts.roboto(fontSize: FontSizes.medium, color: Colors.white),
        titleMedium: GoogleFonts.roboto(
          fontSize: FontSizes.large,
          color: Colors.white,
        ),
        titleLarge: GoogleFonts.roboto(
          fontSize: FontSizes.veryLarge,
          color: Colors.white,
        ),
        bodySmall: GoogleFonts.roboto(
          fontSize: FontSizes.verySmall,
          color: Colors.white,
        ),
        bodyMedium: GoogleFonts.roboto(
          fontSize: FontSizes.medium,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.roboto(
          fontSize: FontSizes.large,
          color: Colors.white,
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.grey[50],
        textTheme: ThemeData.light().textTheme.copyWith(
              titleSmall: GoogleFonts.roboto(fontSize: FontSizes.medium, color: Colors.black),
              titleMedium: GoogleFonts.roboto(
                fontSize: FontSizes.large,
                color: Colors.black,
              ),
              titleLarge: GoogleFonts.roboto(
                fontSize: FontSizes.veryLarge,
                color: Colors.black,
              ),
              bodySmall: GoogleFonts.roboto(
                fontSize: FontSizes.small,
                color: Colors.black,
              ),
              bodyMedium: GoogleFonts.roboto(
                fontSize: FontSizes.medium,
                color: Colors.black,
              ),
              bodyLarge: GoogleFonts.roboto(
                fontSize: FontSizes.large,
                color: Colors.black,
              ),
            ));
  }
}

class AppScaffold {
  static Scaffold get({
    required BuildContext context,
    Widget? widgetTitle,
    String? title,
    required Widget body,
    Widget? leading,
    List<Widget>? appBarActions,
  }) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: (widgetTitle == null && title == null)
          ? null
          : AppBar(
              elevation: 0,
              leading: leading != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: leading,
                    )
                  : null,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
              toolbarHeight: 70,
              actions: appBarActions ?? [],
              title: widgetTitle ?? Text(title!, style: Theme.of(context).textTheme.titleLarge),
            ),
      body: body,
    );
  }
}
