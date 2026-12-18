import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/firebase_service.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';

/// E5 · Vérification du numéro. Renvoie `true` si le client est vérifié,
/// ou le numéro vérifié pour un artisan.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen.client({super.key})
      : artisan = false,
        titre = 'Une dernière étape',
        telephone = null;
  const VerificationScreen.artisan({super.key, this.telephone})
      : artisan = true,
        titre = 'Connexion artisan';
  const VerificationScreen.equipe({super.key})
      : artisan = true,
        titre = 'Connexion de l\'équipe',
        telephone = ServiceFirebase.telEquipe;

  final bool artisan;
  final String titre;

  /// Numéro déjà saisi : le code est demandé tout de suite.
  final String? telephone;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _nom = TextEditingController();
  late final _tel = TextEditingController(text: widget.telephone);
  final _code = TextEditingController();
  final _focusCode = FocusNode();
  Timer? _minuteur;
  int _attente = 0;
  bool _demande = false;
  bool _occupe = false;
  bool _verification = false;
  String? _codeDemo;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    if (widget.telephone != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _demander());
    }
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    for (final c in [_nom, _tel, _code]) {
      c.dispose();
    }
    _focusCode.dispose();
    super.dispose();
  }

  Future<void> _demander() async {
    if (_occupe) return;
    if (!widget.artisan && _nom.text.trim().length < 2) {
      setState(() => _erreur = 'Indiquez votre prénom.');
      return;
    }
    setState(() => _occupe = true);
    try {
      final code = await context.app.demanderCode(_tel.text, surAuto: () {
        if (mounted) _verifier(auto: true);
      });
      if (!mounted) return;
      setState(() {
        _demande = true;
        _codeDemo = code;
        _erreur = null;
        _code.clear();
        _attente = AuthService.delaiRenvoi.inSeconds;
      });
      _minuteur?.cancel();
      _minuteur = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_attente <= 1) t.cancel();
        setState(() => _attente--);
      });
      _focusCode.requestFocus();
    } on RegleException catch (e) {
      if (mounted) setState(() => _erreur = e.message);
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _verifier({bool auto = false}) async {
    if (_verification) return;
    final app = context.app;
    setState(() => _verification = _occupe = true);
    try {
      final ok = await app.verifierCode(_tel.text, auto ? null : _code.text);
      if (!mounted) return;
      if (ok) {
        if (widget.artisan) {
          Navigator.pop(context, _tel.text);
        } else {
          app.identifierClient(_tel.text, _nom.text);
          Navigator.pop(context, true);
        }
      } else {
        setState(() {
          _erreur = 'Code incorrect. Vérifiez les six chiffres.';
          _code.clear();
        });
      }
    } on RegleException catch (e) {
      if (mounted) setState(() => _erreur = e.message);
    } finally {
      if (mounted) setState(() => _verification = _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final demande = _demande;
    final valide = AuthService.telephoneValide(_tel.text);
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(context.tr('Confirmer votre numéro')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
              context.tr(widget.titre),
              style: context.textes.headlineSmall),
          const SizedBox(height: 4),
          Text(
              context.tr(widget.artisan
                  ? 'Nous vérifions que ce numéro est bien le vôtre.'
                  : 'Nous vérifions votre numéro pour garantir un seul avis par client et par artisan.'),
              style: context.textes.bodyMedium!.copyWith(color: C.ardoise)),
          if (!widget.artisan)
            ChampLabel(
              context.tr('Votre prénom'),
              aide: context.tr('Affiché sur vos avis et vos demandes.'),
              child: TextField(
                  controller: _nom,
                  enabled: !demande,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 30,
                  buildCounter: (_,
                          {required currentLength,
                          required isFocused,
                          maxLength}) =>
                      null,
                  decoration:
                      InputDecoration(hintText: context.tr('Ex. : Sarra M.'))),
            ),
          ChampLabel(
            context.tr('Numéro de téléphone'),
            child: ChampTelephone(
                controller: _tel,
                enabled: !demande,
                onChanged: (_) => setState(() {})),
          ),
          if (demande) ...[
            if (_codeDemo case final code?) ...[
              const SizedBox(height: 14),
              Note(
                  context.tr(
                      'Mode démonstration, aucun SMS envoyé. Votre code : {code}',
                      {'code': code}),
                  icone: Icons.science_outlined,
                  fond: C.jaunePale,
                  couleur: C.anthracite),
            ],
            ChampLabel(
              context.tr('Code reçu par SMS'),
              child: _CasesCode(
                  controller: _code,
                  focus: _focusCode,
                  onChanged: () => setState(() => _erreur = null),
                  onComplet: _verifier),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: _attente > 0 || _occupe ? null : _demander,
                child: Text(_attente > 0
                    ? context.tr('Renvoyer le code dans {n} s', {'n': _attente})
                    : context.tr('Renvoyer le code')),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (_erreur != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Note(context.tr(_erreur!),
                    icone: Icons.error_outline,
                    fond: C.jaunePale,
                    couleur: C.anthracite),
              ),
            ),
          if (!widget.artisan) ...[
            const SizedBox(height: 10),
            Note(
                context.tr(
                    'Votre numéro n\'est jamais affiché publiquement sur votre avis.'),
                icone: Icons.lock_outline),
          ],
        ],
      ),
      bottomNavigationBar: BarreAction(children: [
        FilledButton(
          onPressed: _occupe
              ? null
              : demande
              ? (_code.text.length == 6 ? _verifier : null)
              : (valide ? _demander : null),
          child: Text(context.tr(_occupe
              ? 'Un instant…'
              : demande
                  ? 'Vérifier et continuer'
                  : 'Recevoir le code')),
        ),
        if (demande && widget.telephone == null)
          TextButton(
              onPressed: _occupe ? null : () => setState(() {
                    _minuteur?.cancel();
                    _demande = false;
                    _codeDemo = null;
                    _erreur = null;
                  }),
              child: Text(context.tr('Modifier le numéro'))),
      ]),
    );
  }
}

class ChampTelephone extends StatelessWidget {
  const ChampTelephone(
      {super.key,
      required this.controller,
      this.enabled = true,
      this.onChanged});
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          onChanged: onChanged,
          decoration: InputDecoration(
            // Toujours visible, contrairement à `prefixText`.
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 10),
              child: Text('+216',
                  style: context.textes.bodyLarge!.copyWith(color: C.ardoise)),
            ),
            prefixIconConstraints: const BoxConstraints(),
            hintText: '98 123 456',
            suffixIcon: AuthService.telephoneValide(controller.text)
                ? const Icon(Icons.check_circle_outline, color: C.sarcelle)
                : null,
          ),
        ),
      );
}

/// Six cases alimentées par un seul champ : compatible avec le remplissage
/// automatique des SMS.
class _CasesCode extends StatelessWidget {
  const _CasesCode(
      {required this.controller,
      required this.focus,
      required this.onChanged,
      required this.onComplet});
  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onChanged;
  final VoidCallback onComplet;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          height: 56,
          child: Stack(children: [
            ExcludeSemantics(
              child: Row(children: [
                for (var i = 0; i < 6; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: controller.text.length == i
                                ? C.jaune
                                : C.trait,
                            width: controller.text.length == i ? 2.5 : 1),
                      ),
                      child: Text(
                          i < controller.text.length
                              ? controller.text[i]
                              : '',
                          style: context.textes.headlineSmall),
                    ),
                  ),
                ],
              ]),
            ),
            Positioned.fill(
              child: TextField(
                controller: controller,
                focusNode: focus,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                style: const TextStyle(color: Colors.transparent, fontSize: 20),
                onChanged: (v) {
                  onChanged();
                  if (v.length == 6) onComplet();
                },
                decoration: InputDecoration(
                    labelText: context.tr('Code à six chiffres'),
                    labelStyle: const TextStyle(color: Colors.transparent),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none),
              ),
            ),
          ]),
        ),
      );
}
