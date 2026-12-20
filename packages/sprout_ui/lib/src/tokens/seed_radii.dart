import 'package:material_ui/material_ui.dart';

@immutable
class SeedRadii extends ThemeExtension<SeedRadii> {
  const SeedRadii({
    this.r05 = 2,
    this.r1 = 4,
    this.r15 = 6,
    this.r2 = 8,
    this.r25 = 10,
    this.r3 = 12,
    this.r35 = 14,
    this.r4 = 16,
    this.r5 = 20,
    this.r6 = 24,
    this.full = 9999,
  });

  static const SeedRadii standard = SeedRadii();

  static SeedRadii of(BuildContext context) {
    return Theme.of(context).extension<SeedRadii>() ?? standard;
  }

  final double r05;
  final double r1;
  final double r15;
  final double r2;
  final double r25;
  final double r3;
  final double r35;
  final double r4;
  final double r5;
  final double r6;
  final double full;

  double get xxs => r05;
  double get xs => r1;
  double get sm => r2;
  double get md => r3;
  double get lg => r4;
  double get xl => r5;
  double get xxl => r6;

  static const double none = 0;

  @override
  SeedRadii copyWith({
    double? r05,
    double? r1,
    double? r15,
    double? r2,
    double? r25,
    double? r3,
    double? r35,
    double? r4,
    double? r5,
    double? r6,
    double? full,
  }) {
    return SeedRadii(
      r05: r05 ?? this.r05,
      r1: r1 ?? this.r1,
      r15: r15 ?? this.r15,
      r2: r2 ?? this.r2,
      r25: r25 ?? this.r25,
      r3: r3 ?? this.r3,
      r35: r35 ?? this.r35,
      r4: r4 ?? this.r4,
      r5: r5 ?? this.r5,
      r6: r6 ?? this.r6,
      full: full ?? this.full,
    );
  }

  @override
  SeedRadii lerp(covariant SeedRadii? other, double t) {
    if (other == null) {
      return this;
    }
    return SeedRadii(
      r05: lerpDouble(r05, other.r05, t),
      r1: lerpDouble(r1, other.r1, t),
      r15: lerpDouble(r15, other.r15, t),
      r2: lerpDouble(r2, other.r2, t),
      r25: lerpDouble(r25, other.r25, t),
      r3: lerpDouble(r3, other.r3, t),
      r35: lerpDouble(r35, other.r35, t),
      r4: lerpDouble(r4, other.r4, t),
      r5: lerpDouble(r5, other.r5, t),
      r6: lerpDouble(r6, other.r6, t),
      full: lerpDouble(full, other.full, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedRadii &&
        other.r05 == r05 &&
        other.r1 == r1 &&
        other.r15 == r15 &&
        other.r2 == r2 &&
        other.r25 == r25 &&
        other.r3 == r3 &&
        other.r35 == r35 &&
        other.r4 == r4 &&
        other.r5 == r5 &&
        other.r6 == r6 &&
        other.full == full;
  }

  @override
  int get hashCode =>
      Object.hash(r05, r1, r15, r2, r25, r3, r35, r4, r5, r6, full);
}
