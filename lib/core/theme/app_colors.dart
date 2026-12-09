import 'package:flutter/material.dart';

/// Raw palette from master §8.2. Widgets read [KraftColors], never raw values.
abstract final class AppColors {
  // Light
  static const paper = Color(0xFFF7F2E8);
  static const paperRaised = Color(0xFFFFFDF7);
  static const ink = Color(0xFF16201A);
  static const inkSoft = Color(0xFF4E5A50);
  static const inkMuted = Color(0xFF626B61);
  static const rule = Color(0xFFD8CEBB);
  static const ruleStrong = Color(0xFFB9AC94);
  static const moss = Color(0xFF1F4D36);
  static const mossDeep = Color(0xFF143324);
  static const mossSoft = Color(0xFFDDE7DC);
  static const ochre = Color(0xFFB4740A);
  static const ochreInk = Color(0xFF8A5A00);
  static const ochreSoft = Color(0xFFF2E3C4);
  static const kraft = Color(0xFFE6D7BB);
  static const rust = Color(0xFFA33A24);
  static const rustSoft = Color(0xFFF3DDD6);
  static const teal = Color(0xFF2C5F63);
  static const tealSoft = Color(0xFFDCE8E8);

  // Dark
  static const night = Color(0xFF10140E);
  static const nightRaised = Color(0xFF191F17);
  static const nightSurface = Color(0xFF1F261D);
  static const paperText = Color(0xFFEFE9DA);
  static const textSoft = Color(0xFFC3CABD);
  static const textMuted = Color(0xFF9DA695);
  static const nightRule = Color(0xFF343C32);
  static const mossLight = Color(0xFF8FC29B);
  static const ochreLight = Color(0xFFE8B65E);
  static const rustLight = Color(0xFFE68E77);
  static const tealLight = Color(0xFF8CC3C7);
}

/// Semantic colours for the active theme.
class KraftColors extends ThemeExtension<KraftColors> {
  const KraftColors({
    required this.paper,
    required this.paperRaised,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.rule,
    required this.ruleStrong,
    required this.moss,
    required this.mossDeep,
    required this.mossSoft,
    required this.ochre,
    required this.ochreInk,
    required this.ochreSoft,
    required this.kraft,
    required this.rust,
    required this.rustSoft,
    required this.teal,
    required this.tealSoft,
  });

  final Color paper;
  final Color paperRaised;
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;
  final Color rule;
  final Color ruleStrong;
  final Color moss;
  final Color mossDeep;
  final Color mossSoft;
  final Color ochre;
  final Color ochreInk;
  final Color ochreSoft;
  final Color kraft;
  final Color rust;
  final Color rustSoft;
  final Color teal;
  final Color tealSoft;

  bool get isDark => paper.computeLuminance() < 0.2;

  static const light = KraftColors(
    paper: AppColors.paper,
    paperRaised: AppColors.paperRaised,
    ink: AppColors.ink,
    inkSoft: AppColors.inkSoft,
    inkMuted: AppColors.inkMuted,
    rule: AppColors.rule,
    ruleStrong: AppColors.ruleStrong,
    moss: AppColors.moss,
    mossDeep: AppColors.mossDeep,
    mossSoft: AppColors.mossSoft,
    ochre: AppColors.ochre,
    ochreInk: AppColors.ochreInk,
    ochreSoft: AppColors.ochreSoft,
    kraft: AppColors.kraft,
    rust: AppColors.rust,
    rustSoft: AppColors.rustSoft,
    teal: AppColors.teal,
    tealSoft: AppColors.tealSoft,
  );

  static const dark = KraftColors(
    paper: AppColors.night,
    paperRaised: AppColors.nightRaised,
    ink: AppColors.paperText,
    inkSoft: AppColors.textSoft,
    inkMuted: AppColors.textMuted,
    rule: AppColors.nightRule,
    ruleStrong: Color(0xFF4A5548),
    moss: AppColors.mossLight,
    mossDeep: Color(0xFFB7E2BF),
    mossSoft: Color(0xFF223026),
    ochre: AppColors.ochreLight,
    ochreInk: AppColors.ochreLight,
    ochreSoft: Color(0xFF332A18),
    kraft: Color(0xFF2A332A),
    rust: AppColors.rustLight,
    rustSoft: Color(0xFF3A241F),
    teal: AppColors.tealLight,
    tealSoft: Color(0xFF1F3032),
  );

  @override
  KraftColors copyWith({
    Color? paper,
    Color? paperRaised,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? rule,
    Color? ruleStrong,
    Color? moss,
    Color? mossDeep,
    Color? mossSoft,
    Color? ochre,
    Color? ochreInk,
    Color? ochreSoft,
    Color? kraft,
    Color? rust,
    Color? rustSoft,
    Color? teal,
    Color? tealSoft,
  }) =>
      KraftColors(
        paper: paper ?? this.paper,
        paperRaised: paperRaised ?? this.paperRaised,
        ink: ink ?? this.ink,
        inkSoft: inkSoft ?? this.inkSoft,
        inkMuted: inkMuted ?? this.inkMuted,
        rule: rule ?? this.rule,
        ruleStrong: ruleStrong ?? this.ruleStrong,
        moss: moss ?? this.moss,
        mossDeep: mossDeep ?? this.mossDeep,
        mossSoft: mossSoft ?? this.mossSoft,
        ochre: ochre ?? this.ochre,
        ochreInk: ochreInk ?? this.ochreInk,
        ochreSoft: ochreSoft ?? this.ochreSoft,
        kraft: kraft ?? this.kraft,
        rust: rust ?? this.rust,
        rustSoft: rustSoft ?? this.rustSoft,
        teal: teal ?? this.teal,
        tealSoft: tealSoft ?? this.tealSoft,
      );

  @override
  KraftColors lerp(ThemeExtension<KraftColors>? other, double t) {
    if (other is! KraftColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return KraftColors(
      paper: mix(paper, other.paper),
      paperRaised: mix(paperRaised, other.paperRaised),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      inkMuted: mix(inkMuted, other.inkMuted),
      rule: mix(rule, other.rule),
      ruleStrong: mix(ruleStrong, other.ruleStrong),
      moss: mix(moss, other.moss),
      mossDeep: mix(mossDeep, other.mossDeep),
      mossSoft: mix(mossSoft, other.mossSoft),
      ochre: mix(ochre, other.ochre),
      ochreInk: mix(ochreInk, other.ochreInk),
      ochreSoft: mix(ochreSoft, other.ochreSoft),
      kraft: mix(kraft, other.kraft),
      rust: mix(rust, other.rust),
      rustSoft: mix(rustSoft, other.rustSoft),
      teal: mix(teal, other.teal),
      tealSoft: mix(tealSoft, other.tealSoft),
    );
  }
}
