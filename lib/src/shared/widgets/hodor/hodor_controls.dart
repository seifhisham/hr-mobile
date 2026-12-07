// HODOR controls: icon chip, gradient button, glass circle button, toggle,
// login input, list row, info tile, pulse ring.
import 'package:hodour/src/imports/imports.dart';

// ---------------------------------------------------------------------------
// Icon chip: gradient tile + white glyph + breathing glow (spec §5.3).
// [size] is the outer box; the tile is 75 % of it, like the 48/36 template.
// ---------------------------------------------------------------------------
class IconChip extends StatelessWidget {
  const IconChip(this.icon,
      {super.key,
      this.size = 44,
      this.breathe = true,
      this.phase = Duration.zero,
      this.danger = false});
  final String icon;
  final double size;
  final bool breathe;

  /// Offset alternate chips by ~1200 ms so they don't pulse in unison.
  final Duration phase;

  /// Red "Sign out" tile.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tile = size * 36 / 48;
    final r = BorderRadius.circular(tile * .3);

    if (danger) {
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: Container(
            width: tile,
            height: tile,
            decoration: BoxDecoration(
              borderRadius: r,
              color: HodorColors.dangerBg,
              border: Border.all(color: HodorColors.dangerBorder),
            ),
            alignment: Alignment.center,
            child:
                HodorIcon(icon, size: tile * .58, color: context.hodor.danger),
          ),
        ),
      );
    }

    Widget glow(double t) => Container(
          width: tile,
          height: tile,
          decoration: BoxDecoration(
            borderRadius: r,
            boxShadow: [
              BoxShadow(
                color: Color.lerp(
                    const Color(0x6600B4FF), const Color(0xBF00D8FF), t)!,
                blurRadius: 6 + 7 * t,
              ),
            ],
          ),
        );

    Widget glowLayer = glow(.5);
    if (breathe && context.playLoops) {
      glowLayer = const SizedBox()
          .animate(delay: phase, onPlay: (c) => c.repeat(reverse: true))
          .custom(
            duration: const Duration(milliseconds: 1800),
            curve: Curves.easeInOut,
            builder: (context, v, _) => glow(v),
          );
    }

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(alignment: Alignment.center, children: [
          RepaintBoundary(child: glowLayer),
          Container(
            width: tile,
            height: tile,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: HodorGradients.chip,
              border: Border.all(color: const Color(0x59FFFFFF), width: .8),
            ),
            child: ClipRRect(
              borderRadius: r,
              child: Stack(children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x52FFFFFF), Color(0x00FFFFFF)],
                        stops: [0, .5],
                      ),
                    ),
                  ),
                ),
                Center(
                    child:
                        HodorIcon(icon, size: tile * .61, color: Colors.white)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Primary pill button: gradient, highlight, light sweep every 4.8 s.
// ---------------------------------------------------------------------------
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.trailing,
    this.danger = false,
    this.isLoading = false,
    this.height = HodorSize.buttonHeight,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Asset icon name shown before the label.
  final String? icon;

  /// Any widget shown before the label (used when [icon] is null).
  final Widget? leading;

  /// Shown after the label, e.g. the arrow circle on Log in.
  final Widget? trailing;

  /// "Sign out" style.
  final bool danger;
  final bool isLoading;
  final double height;
  final double fontSize;

  /// The 30 px arrow circle used on the Log in button.
  static Widget arrowCircle() => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: .2),
          border: Border.all(color: Colors.white.withValues(alpha: .4)),
        ),
        alignment: Alignment.center,
        child: const HodorIcon('arrowR', size: 16, color: Colors.white),
      );

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4800));
  bool _down = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _syncShine() {
    if (!context.playLoops || !_enabled) {
      _shine.stop();
      _shine.value = 0;
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShine();
  }

  @override
  void didUpdateWidget(GradientButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncShine();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.height / 2);
    final danger = widget.danger;
    final fg = danger ? context.hodor.danger : Colors.white;
    final label = Text(widget.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.hodorText.button
            .copyWith(color: fg, fontSize: widget.fontSize));

    return Semantics(
      button: true,
      enabled: _enabled,
      child: AnimatedOpacity(
        duration: HodorMotion.press,
        opacity: widget.onPressed == null && !widget.isLoading ? .55 : 1,
        child: AnimatedScale(
          scale: _down ? .97 : 1,
          duration: HodorMotion.press,
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: danger ? null : HodorGradients.primary,
              color: danger ? HodorColors.dangerBg : null,
              border:
                  danger ? Border.all(color: HodorColors.dangerBorder) : null,
              boxShadow: danger
                  ? const [
                      BoxShadow(
                          color: Color(0x26FF3C50),
                          blurRadius: 30,
                          offset: Offset(0, 10))
                    ]
                  : const [
                      BoxShadow(
                          color: Color(0x660078FF),
                          blurRadius: 30,
                          offset: Offset(0, 12)),
                      BoxShadow(color: Color(0x3300D8FF), blurRadius: 34),
                    ],
            ),
            child: ClipRRect(
              borderRadius: r,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: _enabled ? widget.onPressed : null,
                  onHighlightChanged: (v) => setState(() => _down = v),
                  splashFactory: NoSplash.splashFactory,
                  highlightColor: Colors.white.withValues(alpha: .06),
                  child: LayoutBuilder(builder: (context, c) {
                    final width = c.maxWidth.isFinite ? c.maxWidth : 320.0;
                    return Stack(alignment: Alignment.center, children: [
                      if (!danger)
                        const Positioned.fill(
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: HodorGradients.topHighlight)),
                        ),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _shine,
                            builder: (context, _) {
                              final v = _shine.value;
                              if (v < .55) return const SizedBox.shrink();
                              final t = (v - .55) / .45;
                              final x = -90 + t * (width * 1.15 + 90);
                              return Stack(children: [
                                Positioned(
                                  left: x,
                                  top: 0,
                                  bottom: 0,
                                  width: 70,
                                  child: Transform(
                                    transform: Matrix4.skewX(-0.35),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: danger
                                            ? const LinearGradient(colors: [
                                                Color(0x00FFFFFF),
                                                Color(0x2EFFB4B4),
                                                Color(0x00FFFFFF),
                                              ])
                                            : const LinearGradient(colors: [
                                                Color(0x00FFFFFF),
                                                Color(0x6BFFFFFF),
                                                Color(0x00FFFFFF),
                                              ]),
                                      ),
                                    ),
                                  ),
                                ),
                              ]);
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: widget.isLoading
                            ? SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: fg))
                            : Row(mainAxisSize: MainAxisSize.min, children: [
                                if (widget.icon != null) ...[
                                  HodorIcon(widget.icon!, size: 20, color: fg),
                                  const SizedBox(width: 10),
                                ] else if (widget.leading != null) ...[
                                  IconTheme.merge(
                                      data: IconThemeData(color: fg, size: 20),
                                      child: widget.leading!),
                                  const SizedBox(width: 10),
                                ],
                                Flexible(child: label),
                                if (widget.trailing != null) ...[
                                  const SizedBox(width: 14),
                                  widget.trailing!
                                ],
                              ]),
                      ),
                    ]);
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Glass circle button (theme toggle, bell). [onBlue] is for hero cards.
// ---------------------------------------------------------------------------
class HodorCircleButton extends StatelessWidget {
  const HodorCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 44,
    this.iconColor,
    this.onBlue = false,
  });
  final String icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final Color? iconColor;
  final bool onBlue;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final glassy = onBlue || p.isDark;
    final fill = glassy
        ? Colors.white.withValues(alpha: onBlue ? .12 : .07)
        : Colors.white.withValues(alpha: .75);
    final border = glassy
        ? Colors.white.withValues(alpha: onBlue ? .3 : .18)
        : HodorColors.electric.withValues(alpha: .12);
    final fg = iconColor ?? (glassy ? Colors.white : p.text);
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        enabled: onPressed != null,
        excludeSemantics: true,
        child: HodorPressable(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: border),
              boxShadow: onBlue
                  ? null
                  : [
                      BoxShadow(
                          color: HodorColors.electric
                              .withValues(alpha: glassy ? .25 : .1),
                          blurRadius: 18)
                    ],
            ),
            alignment: Alignment.center,
            child: HodorIcon(icon,
                size: size * .5,
                color: onPressed == null ? fg.withValues(alpha: .5) : fg),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Toggle (spec §5.9): 52 × 30, gradient track when on.
// ---------------------------------------------------------------------------
class HodorToggle extends StatelessWidget {
  const HodorToggle(
      {super.key, required this.value, required this.onChanged, this.label});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final d = context.reduceMotion ? Duration.zero : AppDurations.fast;
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: label,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Opacity(
          opacity: onChanged == null ? .5 : 1,
          child: AnimatedContainer(
            duration: d,
            width: 52,
            height: 30,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: value ? HodorGradients.primary : null,
              color: switch ((value, p.isDark)) {
                (true, _) => null,
                (false, true) => Colors.white.withValues(alpha: .1),
                (false, false) => p.text.withValues(alpha: .08),
              },
              border: Border.all(
                  color: value
                      ? Colors.white.withValues(alpha: .3)
                      : (p.isDark
                          ? Colors.white.withValues(alpha: .22)
                          : p.text.withValues(alpha: .14))),
              boxShadow: value
                  ? const [BoxShadow(color: Color(0x7300B4FF), blurRadius: 16)]
                  : null,
            ),
            child: AnimatedAlign(
              duration: d,
              curve: Curves.easeOutBack,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? Colors.white : p.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Input field (spec §5.5): icon chip, small label above the value, gradient
// border and glow when focused.
// ---------------------------------------------------------------------------
class HodorField extends StatefulWidget {
  const HodorField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.enabled = true,
    this.password = false,
    this.onFieldSubmitted,
    this.hint,
  });

  final String label;
  final String icon;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool password;
  final ValueChanged<String>? onFieldSubmitted;
  final String? hint;

  @override
  State<HodorField> createState() => _HodorFieldState();
}

class _HodorFieldState extends State<HodorField> {
  final _focus = FocusNode();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final focused = _focus.hasFocus;
    final r = BorderRadius.circular(HodorSize.rField);
    final d = context.reduceMotion ? Duration.zero : AppDurations.fast;

    return FormField<String>(
      // Read the controller so autofill and programmatic changes validate.
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (field) {
        final error = field.errorText;
        final inner = Container(
          constraints: const BoxConstraints(minHeight: HodorSize.fieldHeight),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 6, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HodorSize.rField - 1.5),
            gradient: focused ? null : p.field,
            color: focused ? p.fieldFocused : null,
          ),
          child: Row(children: [
            IconChip(widget.icon, size: 42, breathe: false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: t.label.copyWith(fontSize: 11.5)),
                  const SizedBox(height: 2),
                  // Validation is handled by the outer FormField so the error
                  // can sit under the whole box.
                  TextFormField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    autofillHints: widget.autofillHints,
                    obscureText: widget.password && _obscure,
                    onChanged: field.didChange,
                    onFieldSubmitted: widget.onFieldSubmitted,
                    cursorColor: HodorColors.cyan,
                    style: t.value
                        .copyWith(fontSize: 15.5, fontWeight: FontWeight.w600),
                    // Explicitly bare: the theme's filled, outlined input
                    // style must not show inside this field.
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      hintText: widget.hint,
                      hintStyle: t.value.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: p.dim),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.password)
              IconButton(
                tooltip:
                    (_obscure ? 'auth.show_password' : 'auth.hide_password')
                        .tr(),
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: p.text.withValues(alpha: .8)),
              ),
          ]),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: widget.enabled ? _focus.requestFocus : null,
              child: AnimatedContainer(
                duration: d,
                padding: EdgeInsets.all(focused ? 1.5 : 1),
                decoration: BoxDecoration(
                  borderRadius: r,
                  gradient:
                      focused && error == null ? HodorGradients.primary : null,
                  color: error != null
                      ? HodorColors.dangerBorder
                      : focused
                          ? null
                          : p.fieldBorder,
                  boxShadow: focused
                      ? const [
                          BoxShadow(color: Color(0x4000B4FF), blurRadius: 26),
                          BoxShadow(color: Color(0x1F00B4FF), spreadRadius: 4),
                        ]
                      : null,
                ),
                child: Opacity(opacity: widget.enabled ? 1 : .6, child: inner),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, top: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(error,
                      style: t.small.copyWith(
                          color: p.danger, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// List row (spec §5.8): icon chip, title, optional subtitle, chevron.
// ---------------------------------------------------------------------------
class HodorListRow extends StatelessWidget {
  const HodorListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.titleColor,
    this.chevron = true,
    this.chipSize = 46,
  });
  final String icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final Color? titleColor;
  final bool chevron;
  final double chipSize;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final row = Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        IconChip(icon, size: chipSize, danger: danger),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: t.value
                    .copyWith(color: danger ? p.danger : titleColor ?? p.text)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: t.small.copyWith(fontSize: 12.5)),
            ],
          ]),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        if (trailing == null && chevron && onTap != null && !danger)
          HodorIcon('chevR', size: 18, color: p.muted),
      ]),
    );
    return Semantics(
      button: onTap != null,
      child: HodorPressable(
          onTap: onTap, borderRadius: BorderRadius.circular(20), child: row),
    );
  }
}

// ---------------------------------------------------------------------------
// Info tile (spec §5.7): chip on top, label + value at the bottom.
// ---------------------------------------------------------------------------
class HodorInfoTile extends StatelessWidget {
  const HodorInfoTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      this.phase = Duration.zero});
  final String icon, label, value;
  final Duration phase;

  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    return GlassCard(
      radius: HodorSize.rTile,
      blur: false,
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 88),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconChip(icon, size: 40, phase: phase),
            const SizedBox(height: 12),
            Text(label, style: t.label),
            const SizedBox(height: 4),
            SelectableText(value, style: t.value.copyWith(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pulse ring behind the Check in button.
// ---------------------------------------------------------------------------
class PulseRing extends StatelessWidget {
  const PulseRing({super.key, required this.size, this.delay = Duration.zero});
  final double size;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x9900D8FF), width: 1.5),
      ),
    );
    if (!context.playLoops) return const SizedBox.shrink();
    return RepaintBoundary(
      child: ring
          .animate(delay: delay, onPlay: (c) => c.repeat())
          .scaleXY(
              begin: .9,
              end: 1.15,
              duration: const Duration(milliseconds: 2400),
              curve: Curves.easeOut)
          .fadeOut(
              duration: const Duration(milliseconds: 2400),
              curve: Curves.easeOut),
    );
  }
}
