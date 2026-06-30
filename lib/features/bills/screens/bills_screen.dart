import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/bills_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/facture.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillsProvider>().loadFactures('WOYAFAL');
    });
  }

  String _formatXof(double amount) {
    return NumberFormat.currency(locale: 'fr_SN', symbol: 'XOF', decimalDigits: 0)
        .format(amount);
  }

  Future<void> _paySelected() async {
    final phone = context.read<AuthProvider>().phone ?? '';
    final billsProvider = context.read<BillsProvider>();
    final dashProvider = context.read<DashboardProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (billsProvider.selectedFactures.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Sélectionnez au moins une facture'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Confirmer le paiement',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Payer ${billsProvider.selectedFactures.length} facture(s) pour un total de ${_formatXof(billsProvider.totalSelected)} ?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Payer')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final success = await billsProvider.paySelected(phone);
    if (!mounted) return;
    if (success) {
      await dashProvider.refreshBalance(phone);
      messenger.showSnackBar(SnackBar(
        content: const Text('Factures payées avec succès !'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(billsProvider.errorMessage),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Paiement de factures'),
        backgroundColor: AppTheme.background,
        leading: const BackButton(color: AppTheme.textPrimary),
      ),
      body: Column(
        children: [
          _buildFournisseurSelector(bills),
          Expanded(child: _buildFacturesList(bills)),
          if (bills.factures.isNotEmpty) _buildPayButton(bills),
        ],
      ),
    );
  }

  Widget _buildFournisseurSelector(BillsProvider bills) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppConstants.fournisseurs.length,
        itemBuilder: (_, i) {
          final f = AppConstants.fournisseurs[i];
          final isSelected = f == bills.selectedFournisseur;
          return GestureDetector(
            onTap: () => bills.selectFournisseur(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : AppTheme.surface,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.card,
                ),
              ),
              child: Text(f,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 13,
                  )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFacturesList(BillsProvider bills) {
    if (bills.state == BillsState.loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.primary));
    }
    if (bills.state == BillsState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error, size: 48),
            const SizedBox(height: 12),
            Text(bills.errorMessage,
                style: const TextStyle(color: AppTheme.error),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => bills.loadFactures(bills.selectedFournisseur),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (bills.factures.isEmpty && bills.state == BillsState.loaded) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, color: AppTheme.success, size: 64),
            SizedBox(height: 16),
            Text('Aucune facture impayée !',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 18)),
            SizedBox(height: 8),
            Text('Tout est à jour pour ce fournisseur',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Checkbox(
                value: bills.factures.isNotEmpty &&
                    bills.factures.every((f) => f.isSelected),
                onChanged: (v) => bills.toggleAll(v ?? false),
                activeColor: AppTheme.primary,
              ),
              const Text('Tout sélectionner',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const Spacer(),
              Text('${bills.selectedFactures.length} sélectionné(s)',
                  style: const TextStyle(
                      color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: bills.factures.length,
            itemBuilder: (_, i) => _FactureTile(
              facture: bills.factures[i],
              onTap: () => bills.toggleFacture(bills.factures[i]),
              formatXof: _formatXof,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPayButton(BillsProvider bills) {
    final isPaying = bills.state == BillsState.paying;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total à payer',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              Text(
                _formatXof(bills.totalSelected),
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: isPaying ? null : _paySelected,
              icon: isPaying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.payment_rounded),
              label: Text(isPaying ? 'Paiement...' : 'Payer les factures sélectionnées',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactureTile extends StatelessWidget {
  final Facture facture;
  final VoidCallback onTap;
  final String Function(double) formatXof;

  const _FactureTile(
      {required this.facture, required this.onTap, required this.formatXof});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: facture.isSelected
              ? AppTheme.primary.withValues(alpha: 0.15)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: facture.isSelected ? AppTheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: facture.isSelected,
              onChanged: (_) => onTap(),
              activeColor: AppTheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(facture.fournisseur,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('Réf: ${facture.reference} · ${facture.periode}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Text(formatXof(facture.montant),
                style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
