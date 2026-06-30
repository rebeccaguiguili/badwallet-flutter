import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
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
    return NumberFormat.currency(locale: 'fr_SN', symbol: 'XOF', decimalDigits: 0)
        .format(amount);
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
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
        return 'Dépôt';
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
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: AppTheme.background,
        leading: const BackButton(color: AppTheme.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
            onPressed: () => history.loadHistory(auth.phone ?? ''),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(history),
          Expanded(child: _buildList(history)),
        ],
      ),
    );
  }

  Widget _buildFilters(HistoryProvider history) {
    return Container(
      height: 46,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: HistoryProvider.filterTypes.map((type) {
          final isSelected = type == history.filterType;
          return GestureDetector(
            onTap: () => history.setFilter(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                type,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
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
            const Icon(Icons.error_outline, color: AppTheme.error, size: 48),
            const SizedBox(height: 12),
            Text(history.errorMessage,
                style: const TextStyle(color: AppTheme.error),
                textAlign: TextAlign.center),
          ],
        ),
      );
    }
    if (history.transactions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, color: AppTheme.textSecondary, size: 64),
            SizedBox(height: 16),
            Text('Aucune transaction',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 18)),
            SizedBox(height: 8),
            Text('Vos opérations apparaîtront ici',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: history.transactions.length,
      itemBuilder: (_, i) {
        final t = history.transactions[i];
        return _buildTransactionCard(t);
      },
    );
  }

  Widget _buildTransactionCard(Transaction t) {
    final isCredit = t.isCredit;
    final color = isCredit ? AppTheme.success : AppTheme.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_iconForType(t.type), color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.description.isNotEmpty ? t.description : _labelForType(t.type),
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        color: AppTheme.textSecondary, size: 12),
                    const SizedBox(width: 4),
                    Text(_formatDate(t.date),
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'}${_formatXof(t.amount)}',
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isCredit ? 'Crédit' : 'Débit',
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
