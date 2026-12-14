import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：为分步骤表单提供 iOS 风格及上一步和下一步操作。

extension StepperUi on material.Stepper {
  /// Presents the workflow with iOS list rows or a scrollable step strip.
  /// Supplied content, control builders and custom markers keep their widgets.
  Widget get ui => useCupertinoUi ? _CupertinoStepper(this) : this;
}

class _CupertinoStepper extends StatelessWidget {
  _CupertinoStepper(this.source)
    : super(
        key: source.key,
      );

  final material.Stepper source;

  static const _transition = Duration(
    milliseconds: 200,
  );

  @override
  Widget build(BuildContext context) {
    // Cupertino has a cancel label but no common continue label. Retain the
    // source Stepper's localized controls even in a standalone CupertinoApp.
    final localizations = Localizations.of<material.MaterialLocalizations>(
      context,
      material.MaterialLocalizations,
    );
    if (localizations == null) {
      return Localizations.override(
        context: context,
        delegates: const [material.GlobalMaterialLocalizations.delegate],
        child: Builder(
          builder: _buildStepper,
        ),
      );
    }
    return _buildStepper(context);
  }

  Widget _buildStepper(BuildContext context) {
    // A transparent Material surface keeps source-supplied controls usable.
    return material.Material(
      type: material.MaterialType.transparency,
      textStyle: cupertino.CupertinoTheme.of(context).textTheme.textStyle,
      child: switch (source.type) {
        material.StepperType.vertical => _vertical(),
        material.StepperType.horizontal => _horizontal(context),
      },
    );
  }

  Widget _vertical() {
    return ListView(
      controller: source.controller,
      physics: source.physics,
      shrinkWrap: true,
      padding: source.margin,
      children: [
        for (final (index, step) in source.steps.indexed)
          Column(
            children: [
              Builder(
                builder: (context) {
                  final enabled = step.state != material.StepState.disabled;
                  return Semantics(
                    button: true,
                    enabled: enabled,
                    selected: index == source.currentStep,
                    child: cupertino.CupertinoListTile(
                      title: _stepLabel(context, step, step.title),
                      subtitle: step.subtitle == null
                          ? null
                          : _stepLabel(
                              context,
                              step,
                              step.subtitle!,
                            ),
                      leadingSize: source.stepIconWidth ?? 24,
                      leading: _marker(context, index),
                      padding: source.headerPadding,
                      onTap: enabled
                          ? () {
                              Scrollable.ensureVisible(
                                context,
                                duration: _transition,
                                curve: Curves.easeInOut,
                              );
                              source.onStepTapped?.call(index);
                            }
                          : null,
                    ),
                  );
                },
              ),
              AnimatedSize(
                duration: _transition,
                curve: Curves.easeInOut,
                child: Visibility(
                  visible: index == source.currentStep,
                  maintainState: true,
                  child: Builder(
                    builder: (context) => Padding(
                      padding:
                          source.contentPadding ??
                          const EdgeInsetsDirectional.fromSTEB(
                            48,
                            6,
                            16,
                            16,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_content(step), _controls(context, index)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _horizontal(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding:
              source.headerPadding ??
              const EdgeInsets.symmetric(
                horizontal: 12,
              ),
          child: Row(
            children: [
              for (final (index, step) in source.steps.indexed) ...[
                if (index != 0)
                  _connector(
                    context,
                    source.steps[index - 1],
                  ),
                _horizontalHeader(context, index, step),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: source.controller,
            physics: source.physics,
            padding: source.contentPadding ?? const EdgeInsets.all(16),
            children: [
              AnimatedSize(
                duration: _transition,
                curve: Curves.easeInOut,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, step) in source.steps.indexed)
                      Visibility(
                        visible: index == source.currentStep,
                        maintainState: true,
                        child: _content(step),
                      ),
                  ],
                ),
              ),
              Builder(
                builder: (context) => _controls(context, source.currentStep),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _horizontalHeader(
    BuildContext context,
    int index,
    material.Step step,
  ) {
    final enabled = step.state != material.StepState.disabled;
    return Semantics(
      selected: index == source.currentStep,
      child: cupertino.CupertinoButton(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        onPressed: enabled ? () => source.onStepTapped?.call(index) : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _marker(context, index),
                if (step.label != null)
                  _stepLabel(
                    context,
                    step,
                    step.label!,
                  ),
              ],
            ),
            const SizedBox(
              width: 8,
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stepLabel(context, step, step.title),
                if (step.subtitle != null)
                  _stepLabel(
                    context,
                    step,
                    step.subtitle!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepLabel(
    BuildContext context,
    material.Step step,
    Widget child,
  ) {
    final color = switch (step.state) {
      material.StepState.disabled => cupertino.CupertinoColors.secondaryLabel,
      material.StepState.error => cupertino.CupertinoColors.systemRed,
      _ => null,
    };
    if (color == null) {
      return child;
    }
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: cupertino.CupertinoDynamicColor.resolve(color, context),
      ),
      child: child,
    );
  }

  Widget _connector(BuildContext context, material.Step previous) {
    final color =
        previous.stepStyle?.connectorColor ??
        source.connectorColor?.resolve({
          if (previous.isActive) WidgetState.selected,
          if (previous.state == material.StepState.disabled)
            WidgetState.disabled,
        }) ??
        cupertino.CupertinoColors.separator;
    return SizedBox(
      width: 12,
      height:
          previous.stepStyle?.connectorThickness ??
          source.connectorThickness ??
          1,
      child: ColoredBox(
        color: cupertino.CupertinoDynamicColor.resolve(color, context),
      ),
    );
  }

  Widget _marker(BuildContext context, int index) {
    final step = source.steps[index];
    final style = step.stepStyle;
    final theme = cupertino.CupertinoTheme.of(context);
    final active = step.isActive || source.currentStep == index;
    final error = step.state == material.StepState.error;
    final disabled = step.state == material.StepState.disabled;
    final background = error
        ? style?.errorColor ?? cupertino.CupertinoColors.systemRed
        : style?.color ??
              (active && !disabled
                  ? theme.primaryColor
                  : cupertino.CupertinoColors.tertiarySystemFill);
    final foreground = (active && !disabled) || error
        ? theme.primaryContrastingColor
        : cupertino.CupertinoColors.secondaryLabel;
    final icon = source.stepIconBuilder?.call(index, step.state);
    final glyph = switch (step.state) {
      material.StepState.editing => cupertino.CupertinoIcons.pencil,
      material.StepState.complete => cupertino.CupertinoIcons.check_mark,
      material.StepState.error => cupertino.CupertinoIcons.exclamationmark,
      _ => null,
    };
    final resolvedForeground = cupertino.CupertinoDynamicColor.resolve(
      foreground,
      context,
    );
    return Padding(
      padding: source.stepIconMargin ?? EdgeInsets.zero,
      child: SizedBox(
        width: source.stepIconWidth ?? 24,
        height: source.stepIconHeight ?? 24,
        child:
            icon ??
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cupertino.CupertinoDynamicColor.resolve(
                  background,
                  context,
                ),
                gradient: style?.gradient,
                border: style?.border,
                boxShadow: style?.boxShadow == null
                    ? null
                    : [style!.boxShadow!],
              ),
              child: Center(
                child: glyph == null
                    ? Text(
                        '${index + 1}',
                        style:
                            style?.indexStyle ??
                            TextStyle(
                              color: resolvedForeground,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                      )
                    : Icon(
                        glyph,
                        color: resolvedForeground,
                        size: 14,
                      ),
              ),
            ),
      ),
    );
  }

  Widget _content(material.Step step) => ClipRect(
    clipBehavior: source.clipBehavior,
    child: step.content,
  );

  Widget _controls(BuildContext context, int index) {
    final builder = source.controlsBuilder;
    if (builder != null) {
      return builder(
        context,
        material.ControlsDetails(
          currentStep: source.currentStep,
          stepIndex: index,
          onStepContinue: source.onStepContinue,
          onStepCancel: source.onStepCancel,
        ),
      );
    }
    final localizations =
        Localizations.of<material.MaterialLocalizations>(
          context,
          material.MaterialLocalizations,
        ) ??
        const material.DefaultMaterialLocalizations();
    return Padding(
      padding: const EdgeInsets.only(
        top: 12,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          cupertino.CupertinoButton.filled(
            onPressed: source.onStepContinue,
            child: Text(localizations.continueButtonLabel),
          ),
          cupertino.CupertinoButton(
            onPressed: source.onStepCancel,
            child: Text(localizations.cancelButtonLabel),
          ),
        ],
      ),
    );
  }
}
