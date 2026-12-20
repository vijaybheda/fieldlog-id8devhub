import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:field_log/app/theme/app_colors.dart';

abstract final class AppCupertinoTheme {
  static CupertinoThemeData light() {
    return CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.paper,
      barBackgroundColor: AppColors.paper.withValues(alpha: 0.72),
      textTheme: CupertinoTextThemeData(
        textStyle: GoogleFonts.manrope(color: AppColors.ink, fontSize: 16),
        navTitleTextStyle: GoogleFonts.manrope(
          color: AppColors.ink,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        navLargeTitleTextStyle: GoogleFonts.manrope(
          color: AppColors.ink,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  static CupertinoThemeData dark() {
    return CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.primaryDark,
      scaffoldBackgroundColor: AppColors.paperDark,
      barBackgroundColor: AppColors.paperDark.withValues(alpha: 0.72),
      textTheme: CupertinoTextThemeData(
        textStyle: GoogleFonts.manrope(color: AppColors.inkDark, fontSize: 16),
        navTitleTextStyle: GoogleFonts.manrope(
          color: AppColors.inkDark,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        navLargeTitleTextStyle: GoogleFonts.manrope(
          color: AppColors.inkDark,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
