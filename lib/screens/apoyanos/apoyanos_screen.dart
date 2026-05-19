import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ApoyanosScreen extends StatelessWidget {
  const ApoyanosScreen({super.key});

  static const _wallets = [
    _WalletData(currency: 'Bitcoin', symbol: 'BTC', address: '18F5ZyrLqUXb4jawD2NXq49QTVJeGsQWyX'),
    _WalletData(currency: 'Ethereum', symbol: 'ETH', address: '0x2bf3b3f3b66c23f7fa2901f8c26bc6b1c640e167'),
    _WalletData(currency: 'Binance', symbol: 'USER ID', address: '897074852'),
    _WalletData(currency: 'USDT (TRC20)', symbol: 'USDT', address: 'TQf6it46pFjurfGMtEpQWYhcdbpkmrXLsq'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Apóyanos')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.favorite, color: colorScheme.primary, size: 36),
                ),
                const SizedBox(height: 16),
                Text('Apoya Nuestro Proyecto',
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Tu apoyo nos ayuda a seguir mejorando y manteniendo esta plataforma. ¡Cualquier contribución es apreciada!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 1200 ? 4 : constraints.maxWidth > 840 ? 3 : constraints.maxWidth > 600 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                itemCount: _wallets.length,
                itemBuilder: (context, index) {
                  final w = _wallets[index];
                  return _WalletCard(wallet: w);
                },
              );
            },
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFF5C5C).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFF5C5C).withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.warning_amber_rounded, color: const Color(0xFFFF5C5C), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Importante', style: theme.textTheme.labelLarge?.copyWith(color: const Color(0xFFFF5C5C))),
                      const SizedBox(height: 4),
                      Text(
                        '• Asegúrate de enviar solo ${_wallets.map((w) => w.symbol).join('/')} a estas direcciones\n'
                        '• Las transacciones en blockchain son irreversibles\n'
                        '• Verifica 3 veces la dirección antes de enviar',
                        style: theme.textTheme.bodyMedium?.copyWith(color: const Color(0xFFFF5C5C)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletData {
  final String currency;
  final String symbol;
  final String address;
  const _WalletData({required this.currency, required this.symbol, required this.address});
}

class _WalletCard extends StatefulWidget {
  final _WalletData wallet;
  const _WalletCard({required this.wallet});

  @override
  State<_WalletCard> createState() => _WalletCardState();
}

class _WalletCardState extends State<_WalletCard> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = widget.wallet;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.account_balance_wallet, color: theme.colorScheme.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.currency, style: theme.textTheme.labelLarge),
                      Text(w.symbol, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(w.address,
                style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'monospace', fontSize: 11),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: w.address));
                  setState(() => _copied = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Dirección ${w.symbol} copiada'),
                      backgroundColor: const Color(0xFF00C48C),
                    ),
                  );
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) setState(() => _copied = false);
                  });
                },
                child: Text(_copied ? 'Copiado' : 'Copiar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
