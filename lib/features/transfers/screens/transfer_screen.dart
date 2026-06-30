import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/transfer_provider.dart';
import '../../../core/theme/app_theme.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _receiverController = TextEditingController();
  final _descController = TextEditingController();
  String _amount = '';

  String _formatXof(double amount) {
    return NumberFormat.currency(locale: 'fr_SN', symbol: 'XOF', decimalDigits: 0)
        .format(amount);
  }

  void _onNumpadKey(String key) {
    setState(() {
      if (key == '⌫') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
      } else if (key == '000') {
        if (_amount.isNotEmpty) _amount += '000';
      } else {
        if (_amount.length < 9) _amount += key;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_amount.isEmpty || int.tryParse(_amount) == null || int.parse(_amount) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        _snackBar('Entrez un montant valide', isError: true),
      );
      return;
    }
    final phone = context.read<AuthProvider>().phone ?? '';
    final receiver = _receiverController.text.trim();
    if (receiver == phone) {
      ScaffoldMessenger.of(context).showSnackBar(
        _snackBar('Vous ne pouvez pas vous envoyer de l\'argent', isError: true),
      );
      return;
    }

    final confirm = await _showConfirmDialog();
    if (!mounted) return;
    if (!confirm) return;

    final transferProvider = context.read<TransferProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await transferProvider.transfer(
      senderPhone: phone,
      receiverPhone: receiver,
      amount: double.parse(_amount),
      description: _descController.text.trim(),
    );
    if (!mounted) return;
    if (success) {
      await dashboardProvider.refreshBalance(phone);
      messenger.showSnackBar(
        _snackBar('Transfert effectué avec succès !', isError: false),
      );
      setState(() => _amount = '');
      _receiverController.clear();
      _descController.clear();
      transferProvider.reset();
    } else {
      messenger.showSnackBar(
        _snackBar(transferProvider.errorMessage, isError: true),
      );
    }
  }

  Future<bool> _showConfirmDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.surface,
            title: const Text('Confirmer le transfert',
                style: TextStyle(color: AppTheme.textPrimary)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _confirmRow('Destinataire', '+221 ${_receiverController.text}'),
                const SizedBox(height: 8),
                _confirmRow('Montant', _formatXof(double.parse(_amount))),
                if (_descController.text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _confirmRow('Description', _descController.text),
                ],
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Confirmer')),
            ],
          ),
        ) ??
        false;
  }

  Widget _confirmRow(String label, String value) {
    return Row(
      children: [
        Text('$label : ',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        Flexible(
          child: Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  SnackBar _snackBar(String msg, {required bool isError}) {
    return SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppTheme.error : AppTheme.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  void dispose() {
    _receiverController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transfer = context.watch<TransferProvider>();
    final displayAmount = _amount.isEmpty
        ? '0'
        : NumberFormat('#,###', 'fr_SN').format(int.parse(_amount));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Transfert d\'argent'),
        backgroundColor: AppTheme.background,
        leading: const BackButton(color: AppTheme.textPrimary),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Affichage du montant saisi
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          children: [
                            Text(
                              '$displayAmount XOF',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('Montant à envoyer',
                                style: TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Numéro du destinataire
                      TextFormField(
                        controller: _receiverController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Numéro du destinataire',
                          hintText: '771234567',
                          prefixIcon:
                              Icon(Icons.person_outline, color: AppTheme.primary),
                          prefixText: '+221 ',
                          prefixStyle: TextStyle(color: AppTheme.textPrimary),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Entrez le numéro du destinataire';
                          }
                          if (v.length < 9) return 'Numéro invalide (9 chiffres)';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      // Description optionnelle
                      TextFormField(
                        controller: _descController,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Description (optionnel)',
                          hintText: 'Ex: Remboursement loyer',
                          prefixIcon: Icon(Icons.edit_note_rounded,
                              color: AppTheme.primary),
                        ),
                        maxLength: 80,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Pavé numérique personnalisé
            _buildNumpad(transfer),
          ],
        ),
      ),
    );
  }

  Widget _buildNumpad(TransferProvider transfer) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['000', '0', '⌫'],
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          ...keys.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: row.map((key) {
                    final isBackspace = key == '⌫';
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: GestureDetector(
                          onTap: () => _onNumpadKey(key),
                          child: Container(
                            height: 58,
                            decoration: BoxDecoration(
                              color: isBackspace
                                  ? AppTheme.error.withValues(alpha: 0.15)
                                  : AppTheme.card,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: isBackspace
                                  ? const Icon(Icons.backspace_outlined,
                                      color: AppTheme.error, size: 22)
                                  : Text(
                                      key,
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              )),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: transfer.state == TransferState.loading ? null : _submit,
              icon: transfer.state == TransferState.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send_rounded),
              label: Text(
                transfer.state == TransferState.loading
                    ? 'Envoi en cours...'
                    : 'Envoyer',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
