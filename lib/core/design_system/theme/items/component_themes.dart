part of '../usayd_theme.dart';

BottomSheetThemeData _bottomSheetTheme(UsaydColors c) => BottomSheetThemeData(
  backgroundColor: c.bgPage,
  surfaceTintColor: c.bgPage,
  showDragHandle: true,
  dragHandleColor: c.lineStrong.withValues(alpha: 0.45),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(UsaydRadius.xl)),
  ),
);

DialogThemeData _dialogTheme(UsaydColors c, UsaydTypography t) =>
    DialogThemeData(
      backgroundColor: c.bgRaised,
      surfaceTintColor: c.bgRaised,
      titleTextStyle: t.h3,
      contentTextStyle: t.body.copyWith(color: c.tx2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(UsaydRadius.lg),
        side: BorderSide(color: c.line),
      ),
    );

SwitchThemeData _switchTheme(UsaydColors c) => SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.selected) ? c.onAct : c.tx3,
  ),
  trackColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.selected) ? c.act : c.bgSunken,
  ),
  trackOutlineColor: WidgetStatePropertyAll(c.lineStrong),
);

CheckboxThemeData _checkboxTheme(UsaydColors c) => CheckboxThemeData(
  fillColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.selected) ? c.act : Colors.transparent,
  ),
  checkColor: WidgetStatePropertyAll(c.onAct),
  side: BorderSide(color: c.lineStrong, width: 1.5),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(UsaydRadius.xs),
  ),
);

RadioThemeData _radioTheme(UsaydColors c) =>
    RadioThemeData(fillColor: WidgetStatePropertyAll(c.brass));

TooltipThemeData _tooltipTheme(UsaydColors c, UsaydTypography t) =>
    TooltipThemeData(
      decoration: BoxDecoration(
        color: c.bgBrand,
        borderRadius: BorderRadius.circular(UsaydRadius.sm),
      ),
      textStyle: t.labelS.copyWith(color: c.txOnBrand),
    );
