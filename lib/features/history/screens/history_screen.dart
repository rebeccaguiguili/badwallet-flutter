import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/history_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/transaction.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final phone = context.read<AuthProvider>().phone ?? '';
      context.read<HistoryProvider>().loadHistory(phone);
    });
  }

  String _formatXof(double amount) {
    return NumberFormat.currency(
            locale: 'fr_SN', symbol: 'XOF', decimalDigits: 0)
        .format(amount);
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd MMM yyyy · HH:mm', 'fr_FR').format(dt);
    } catch (_) {
      return raw;
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'DEPOSIT':
        return Icons.arrow_downward_rounded;
      case 'WITHDRAW':
        return Icons.arrow_upward_rounded;
      case 'TRANSFER_OUT':
      case 'SENT':
        return Icons.send_rounded;
      case 'TRANSFER_IN':
      case 'RECEIVED':
        return Icons.call_received_rounded;
      case 'PAYMENT':
        return Icons.receipt_rounded;
      default:
        return Icons.swap_horiz_rounded;
    }
  }

  String _labelForType(String type) {
    switch (type) {
      case 'DEPOSIT':
        return 'Dépôt reçu';
      case 'WITHDRAW':
        return 'Retrait';
      case 'TRANSFER_OUT':
      case 'SENT':
        return 'Transfert envoyé';
      case 'TRANSFER_IN':
      case 'RECEIVED':
        return 'Transfert reçu';
      case 'PAYMENT':
        return 'Paiement facture';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final auth = context.watch<AuthProvider>();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AppBar custom
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
                              color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('Historique',
                        style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => history.loadHistory(auth.phone ?? ''),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.refresh_rounded,
                            color: AppTheme.primaryLight, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              // Filtres
              _buildFilters(history),
              const SizedBox(height: 8),
              // Liste
              Expanded(child: _buildList(history)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(HistoryProvider history) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: HistoryProvider.filterTypes.map((type) {
          final isSelected = type == history.filterType;
          return GestureDetector(
            onTap: () => history.setFilter(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark])
                    : null,
                color: isSelected ? null : AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : AppTheme.primary.withValues(alpha: 0.2),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          spreadRadius: 1,
                        )
                      ]
                    : [],
              ),
              child: Text(type,
                  style: GoogleFonts.spaceGrotesk(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  )),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildList(HistoryProvider history) {
    if (history.state == HistoryState.loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.primary));
    }
    if (history.state == HistoryState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,
                color: AppTheme.error.withValues(alpha: 0.7), size: 56),
            const SizedBox(height: 16),
            Text(history.errorMessage,
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.error, fontSize: 14),
                textAlign: TextAlign.center),
          ],
        ),
      );
    }
    if (history.transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded,
                color: AppTheme.textSecondary.withValues(alpha: 0.3), size: 72),
            const SizedBox(height: 16),
            Text('Aucune transaction',
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Vos opérations apparaîtront ici',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: history.transactions.length,
      itemBuilder: (_, i) {
        final t = history.transactions[i];
        return _buildCard(t);
      },
    );
  }

  Widget _buildCard(Transaction t) {
    final isCredit = t.isCredit;
    // Rouge pour débits/transferts envoyés, vert pour crédits/transferts reçus
    final color = isCredit ? AppTheme.success : AppTheme.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(_iconForType(t.type), color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.description.isNotEmpty
                      ? t.description
                      : _labelForType(t.type),
                  style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(_formatDate(t.date),
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'}${_formatXof(t.amount)}',
                style: GoogleFonts.spaceGrotesk(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isCredit ? 'Crédit' : 'Débit',
                  style: GoogleFonts.spaceGrotesk(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
