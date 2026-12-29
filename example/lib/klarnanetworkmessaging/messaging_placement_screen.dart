import 'package:flutter/material.dart';
import 'package:klarna_network_core/klarna_network_core.dart';
import 'package:klarna_network_messaging/klarna_network_messaging.dart';

import 'prequalification_display.dart';

/// Demonstrates the Klarna messaging operations: the native placement (with
/// pickers for the placement type, theme and style) and prequalification,
/// sharing one amount/currency input.
enum _PlacementKind { autoSize, badge }

const _kDemoFontAsset = 'assets/fonts/Pacifico-Regular.ttf';

const _kUndeclaredFontAsset = 'assets/fonts/Missing.ttf';

enum _Operation { placement, prequalification }

class MessagingPlacementScreen extends StatefulWidget {
  const MessagingPlacementScreen({super.key, required this.klarna});

  final Klarna klarna;

  @override
  State<MessagingPlacementScreen> createState() =>
      _MessagingPlacementScreenState();
}

class _MessagingPlacementScreenState extends State<MessagingPlacementScreen> {
  _Operation _operation = _Operation.placement;
  _PlacementKind _kind = _PlacementKind.autoSize;
  KlarnaTheme _theme = KlarnaTheme.automatic;
  final _amountController = TextEditingController(text: '19900');
  final _currencyController = TextEditingController(text: 'EUR');
  String _status = 'Ready';

  KlarnaMessagingPlacementConfiguration? _rendered;
  _PlacementKind _renderedKind = _PlacementKind.autoSize;

  KlarnaMessagingTextAlignment? _textAlignment;
  KlarnaMessagingBadgeAlignment? _badgeAlignment;
  String? _fontAsset;
  double? _fontSize;
  Color? _textColor;
  Color? _backgroundColor;

  bool _prequalifying = false;
  String? _prequalificationResult;
  String? _prequalificationError;

  @override
  void dispose() {
    _amountController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  int? get _amount => int.tryParse(_amountController.text.trim());
  String get _currency => _currencyController.text.trim();
  bool get _canRender =>
      _amount != null && _amount! > 0 && _currency.isNotEmpty;

  void _render() {
    if (!_canRender) {
      final missing = <String>[
        if (_amount == null || _amount! <= 0) 'a valid amount',
        if (_currency.isEmpty) 'a currency',
      ];
      setState(() {
        _rendered = null;
        _status = 'Please enter ${missing.join(' and ')}.';
      });
      return;
    }
    setState(() {
      _status = 'Ready';
      _renderedKind = _kind;
      _rendered = switch (_kind) {
        _PlacementKind.autoSize =>
          KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
            amount: _amount!,
            currency: _currency,
            theme: _theme,
          ),
        _PlacementKind.badge =>
          KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
            amount: _amount!,
            currency: _currency,
            theme: _theme,
          ),
      };
    });
  }

  Future<void> _initiatePrequalification() async {
    if (!_canRender) {
      final missing = <String>[
        if (_amount == null || _amount! <= 0) 'a valid amount',
        if (_currency.isEmpty) 'a currency',
      ];
      setState(() {
        _prequalificationResult = null;
        _prequalificationError = 'Please enter ${missing.join(' and ')}.';
      });
      return;
    }
    setState(() {
      _prequalifying = true;
      _prequalificationResult = null;
      _prequalificationError = null;
    });
    try {
      final result = await widget.klarna.messaging.prequalification.initiate(
        KlarnaMessagingPrequalificationData(
          amount: _amount!,
          currency: _currency,
        ),
      );
      if (!mounted) return;
      setState(() {
        _prequalificationResult = prequalificationResultToDisplayString(result);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _prequalificationError = prequalificationErrorToDisplayString(error);
      });
    } finally {
      if (mounted) setState(() => _prequalifying = false);
    }
  }

  KlarnaMessagingPlacementStyle? get _style {
    final style = KlarnaMessagingPlacementStyle(
      textAlignment: _textAlignment,
      badgeAlignment: _badgeAlignment,
      fontAsset: _fontAsset,
      fontSize: _fontSize,
      textColor: _textColor,
    );
    return style == const KlarnaMessagingPlacementStyle() ? null : style;
  }

  KlarnaMessagingPlacementConfiguration _styled(
    KlarnaMessagingPlacementConfiguration base,
  ) {
    return switch (_renderedKind) {
      _PlacementKind.autoSize =>
        KlarnaMessagingPlacementConfiguration.creditPromotionAutoSize(
          amount: base.amount,
          currency: base.currency,
          theme: base.theme,
          style: _style,
        ),
      _PlacementKind.badge =>
        KlarnaMessagingPlacementConfiguration.creditPromotionBadge(
          amount: base.amount,
          currency: base.currency,
          theme: base.theme,
          style: _style,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final rendered = _rendered;
    final isPlacement = _operation == _Operation.placement;
    return Scaffold(
      appBar: AppBar(title: const Text('Messaging')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<_Operation>(
            segments: const [
              ButtonSegment(
                value: _Operation.placement,
                label: Text('Placement'),
              ),
              ButtonSegment(
                value: _Operation.prequalification,
                label: Text('Prequalification'),
              ),
            ],
            selected: {_operation},
            onSelectionChanged: (selection) =>
                setState(() => _operation = selection.first),
          ),
          const SizedBox(height: 8),
          if (isPlacement) ...[
            _picker<_PlacementKind>(
              'Placement type',
              _PlacementKind.values,
              _kind,
              (v) => setState(() => _kind = v),
            ),
            _picker<KlarnaTheme>(
              'Theme',
              KlarnaTheme.values,
              _theme,
              (v) => setState(() => _theme = v),
            ),
            ..._styleControls(),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (minor units)',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: TextField(
              controller: _currencyController,
              decoration: const InputDecoration(
                labelText: 'Currency (ISO 4217)',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 16),
          if (isPlacement) ...[
            FilledButton(onPressed: _render, child: const Text('Render')),
            const SizedBox(height: 16),
            Text(
              'Status: $_status',
              style: _rendered == null && _status != 'Ready'
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
            const SizedBox(height: 16),
            if (rendered == null)
              const Text('Enter an amount and currency, then tap Render.')
            else
              ColoredBox(
                color: _backgroundColor ?? Colors.transparent,
                child: KlarnaMessagingPlacementView(
                  key: ValueKey(
                    '$_renderedKind-${rendered.theme}-'
                    '${rendered.amount}-${rendered.currency}',
                  ),
                  instance: widget.klarna,
                  configuration: _styled(rendered),
                ),
              ),
          ] else ...[
            const Text(
              'Messaging placements are the recommended surface. Use '
              'prequalification when a placement cannot be rendered.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _prequalifying ||
                      _amountController.text.trim().isEmpty ||
                      _currency.isEmpty
                  ? null
                  : _initiatePrequalification,
              child: Text(
                _prequalifying
                    ? 'Prequalifying...'
                    : 'Initiate prequalification',
              ),
            ),
            const SizedBox(height: 16),
            if (_prequalificationResult != null)
              _panel(
                context,
                title: 'Result',
                text: _prequalificationResult!,
                isError: false,
              ),
            if (_prequalificationError != null)
              _panel(
                context,
                title: 'Error',
                text: _prequalificationError!,
                isError: true,
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _styleControls() => [
        const Divider(),
        Text('Style', style: Theme.of(context).textTheme.titleSmall),
        _optionPicker<KlarnaMessagingTextAlignment>(
          'Text alignment',
          {
            for (final value in KlarnaMessagingTextAlignment.values)
              value.name: value,
          },
          _textAlignment,
          (v) => setState(() => _textAlignment = v),
        ),
        _optionPicker<KlarnaMessagingBadgeAlignment>(
          'Badge alignment',
          {
            for (final value in KlarnaMessagingBadgeAlignment.values)
              value.name: value,
          },
          _badgeAlignment,
          (v) => setState(() => _badgeAlignment = v),
        ),
        _optionPicker<String>(
          'Font',
          const {
            'Pacifico': _kDemoFontAsset,
            'Missing file': _kUndeclaredFontAsset
          },
          _fontAsset,
          (v) => setState(() => _fontAsset = v),
        ),
        _optionPicker<double>(
          'Font size',
          const {'10': 10, '14': 14, '18': 18},
          _fontSize,
          (v) => setState(() => _fontSize = v),
        ),
        _optionPicker<Color>(
          'Text color',
          const {
            'Brand purple': Color(0xFF6B2FBF),
            'Red, 50% alpha': Color(0x80D32F2F),
            'White': Color(0xFFFFFFFF),
          },
          _textColor,
          (v) => setState(() => _textColor = v),
        ),
        _optionPicker<Color>(
          'Background',
          const {
            'Light grey': Color(0xFFF5F5F5),
            'Dark': Color(0xFF1A1A1A),
            'Yellow': Color(0xFFFFE082),
          },
          _backgroundColor,
          (v) => setState(() => _backgroundColor = v),
        ),
        const Divider(),
      ];

  Widget _optionPicker<T extends Object>(
    String label,
    Map<String, T> options,
    T? selected,
    ValueChanged<T?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          DropdownButton<T?>(
            value: selected,
            items: [
              const DropdownMenuItem(value: null, child: Text('unset')),
              for (final entry in options.entries)
                DropdownMenuItem<T?>(
                  value: entry.value,
                  child: Text(entry.key),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _panel(
    BuildContext context, {
    required String title,
    required String text,
    required bool isError,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: isError ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(text),
          ],
        ),
      ),
    );
  }

  Widget _picker<T>(
    String label,
    List<T> values,
    T selected,
    ValueChanged<T> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          DropdownButton<T>(
            value: selected,
            items: [
              for (final value in values)
                DropdownMenuItem<T>(
                  value: value,
                  child: Text(value.toString().split('.').last),
                ),
            ],
            onChanged: (value) {
              if (value != null) onChanged(value);
            },
          ),
        ],
      ),
    );
  }
}
