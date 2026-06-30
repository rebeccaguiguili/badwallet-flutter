import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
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
    return NumberFormat.currency(
            locale: 'fr_SN', symbol: 'XOF', decimalDigits: 0)
        .format(amount);
  }

  Future<void> _paySelected() async {
    final phone = context.read<AuthProvider>().phone ?? '';
    final billsProvider = context.read<BillsProvider>();
    final dashProvider = context.read<DashboardProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (billsProvider.selectedFactures.isEmpty) {
      messenger.showSnackBar(SnackBar(
        content: Text('Sélectionnez au moins une facture',
            style: GoogleFonts.spaceGrotesk()),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Confirmer le paiement',
            style: GoogleFonts.spaceGrotesk(
                color: Colors.white, fontWeight: FontWeight.w700)),
        content: Text(
          'Payer ${billsProvider.selectedFactures.length} facture(s)\nTotal : ${_formatXof(billsProvider.totalSelected)}',
          style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 40)),
            child: const Text('Payer'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final success = await billsProvider.paySelected(phone);
    if (!mounted) return;
    if (success) {
      await dashProvider.refreshBalance(phone);
      messenger.showSnackBar(SnackBar(
        content: Text('Factures payées avec succès !',
            style: GoogleFonts.spaceGrotesk()),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(billsProvider.errorMessage,
            style: GoogleFonts.spaceGrotesk()),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<BillsProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0517), Color(0xFF1A0E2E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color:
                                  AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('Paiement de factures',
                        style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              _buildFournisseurSelector(bills),
              const SizedBox(height: 4),
              Expanded(child: _buildFacturesList(bills)),
              if (bills.factures.isNotEmpty) _buildPayButton(bills),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFournisseurSelector(BillsProvider bills) {
    final icons = {
      'WOYAFAL': '🔥',
      'ISM': '🎓',
      'RAPIDO': '🚗',
      'SENELEC': '⚡',
      'SDE': '💧',
      'EXPRESSO': '📡',
    };

    return SizedBox(
      height: 56,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: AppConstants.fournisseurs.length,
        itemBuilder: (_, i) {
          final f = AppConstants.fournisseurs[i];
          final isSelected = f == bills.selectedFournisseur;
          return GestureDetector(
            onTap: () => bills.selectFournisseur(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.accentPink],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : null,
                color: isSelected ? null : AppTheme.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : AppTheme.primary.withValues(alpha: 0.2),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          spreadRadius: 1,
                        )
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  Text(icons[f] ?? '📄', style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(f,
                      style: GoogleFonts.spaceGrotesk(
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      )),
                ],
              ),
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
            Icon(Icons.error_outline,
                color: AppTheme.error.withValues(alpha: 0.7), size: 56),
            const SizedBox(height: 16),
            Text(bills.errorMessage,
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.error, fontSize: 14),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () =>
                  bills.loadFactures(bills.selectedFournisseur),
              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (bills.factures.isEmpty && bills.state == BillsState.loaded) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline,
                  color: AppTheme.success, size: 44),
            ),
            const SizedBox(height: 16),
            Text('Aucune facture impayée !',
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Tout est à jour ✓',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              Transform.scale(
                scale: 0.9,
                child: Checkbox(
                  value: bills.factures.every((f) => f.isSelected),
                  onChanged: (v) => bills.toggleAll(v ?? false),
                  activeColor: AppTheme.primary,
                ),
              ),
              Text('Tout sélectionner',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 13)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${bills.selectedFactures.length} sélectionné(s)',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.primaryLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total à payer',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 14)),
              Text(
                _formatXof(bills.totalSelected),
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: isPaying ? null : _paySelected,
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isPaying
                      ? [Colors.grey, Colors.grey.shade700]
                      : [AppTheme.primary, AppTheme.accentPink],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: isPaying
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.payment_rounded,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text('Payer les factures sélectionnées',
                              style: GoogleFonts.spaceGrotesk(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
              ),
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
              ? AppTheme.primary.withValues(alpha: 0.12)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: facture.isSelected
                ? AppTheme.primary
                : AppTheme.primary.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Transform.scale(
              scale: 0.9,
              child: Checkbox(
                value: facture.isSelected,
                onChanged: (_) => onTap(),
                activeColor: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(facture.fournisseur,
                      style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text('${facture.reference} · ${facture.periode}',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                formatXof(facture.montant),
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
