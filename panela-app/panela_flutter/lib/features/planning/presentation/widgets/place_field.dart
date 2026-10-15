import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/motion.dart';
import '../../data/place_repository.dart';

/// Campo "Local" do evento com sugestões de lugar enquanto digita
/// (OpenStreetMap, pela nossa API). Escolher uma sugestão preenche o campo;
/// não escolher nenhuma vale o que a pessoa digitou ("Casa da vó", "Sítio
/// do Léo"): a busca só ajuda, nunca obriga.
///
/// As sugestões aparecem **embaixo** do campo (inserir algo acima de um
/// campo de texto na mesma coluna derruba o foco, ver PROGRESS).
class PlaceField extends StatefulWidget {
  const PlaceField({super.key, required this.controller, this.repository});

  final TextEditingController controller;
  final PlaceRepository? repository;

  /// Espera a pessoa parar de digitar (uso "justo" do serviço público).
  static const debounce = Duration(milliseconds: 450);

  @override
  State<PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<PlaceField> {
  late final PlaceRepository _repository = widget.repository ?? PlaceRepository();
  Timer? _debounce;
  List<PlaceSuggestion> _suggestions = const [];

  /// Texto que veio de uma sugestão escolhida: não busca de novo por ele.
  String? _chosen;
  int _seq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < 3 || q == _chosen) {
      if (_suggestions.isNotEmpty) setState(() => _suggestions = const []);
      return;
    }
    _debounce = Timer(PlaceField.debounce, () => _search(q));
  }

  Future<void> _search(String q) async {
    final seq = ++_seq;
    try {
      final result = await _repository.search(q);
      if (!mounted || seq != _seq || widget.controller.text.trim() != q) return;
      setState(() => _suggestions = result);
    } catch (_) {
      // Sem sugestões (offline, serviço fora): o campo segue livre.
      if (mounted && seq == _seq) setState(() => _suggestions = const []);
    }
  }

  void _choose(PlaceSuggestion s) {
    AppHaptics.selection();
    _chosen = s.texto;
    _seq++;
    widget.controller.value = TextEditingValue(
      text: s.texto,
      selection: TextSelection.collapsed(offset: s.texto.length),
    );
    setState(() => _suggestions = const []);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInput(
          label: 'Local',
          controller: widget.controller,
          prefixIcon: LucideIcons.mapPin,
          hint: 'Onde vai ser? Busque ou escreva',
          textCapitalization: TextCapitalization.sentences,
          onChanged: _onChanged,
        ),
        RevealSize(
          visible: _suggestions.isNotEmpty,
          child: Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _suggestions.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.divider),
                  _SuggestionRow(suggestion: _suggestions[i], onTap: () => _choose(_suggestions[i])),
                ],
                // Atribuição exigida pela licença dos dados (ODbL).
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                  child: Text(
                    'Sugestões do OpenStreetMap. Não achou? Deixe o que você escreveu.',
                    style: AppTypography.listRowSub.copyWith(fontSize: 11).on(colors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.suggestion, required this.onTap});

  final PlaceSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(LucideIcons.mapPin, size: 15, color: colors.textMuted),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                  ),
                  if (suggestion.detalhe != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      suggestion.detalhe!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
