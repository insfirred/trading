import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/mock_market/mock_market.dart';
import '../../../../core/portfolio/portfolio_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';
import 'order_confirmation_page.dart';

class TicketPage extends StatefulWidget {
  final String symbol;

  const TicketPage({super.key, required this.symbol});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage>
    with SingleTickerProviderStateMixin {
  bool _isBuy = true;
  int _quantity = 1;
  bool _navigatedToConfirmation = false;
  late final AnimationController _flashController;
  late Animation<Color?> _flashAnimation;
  int? _lastPrice;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _flashAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_flashController);
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  void _triggerFlash(int newPrice) {
    if (_lastPrice != null && newPrice != _lastPrice) {
      final color =
          newPrice > _lastPrice! ? AppColors.greenFlashLight : AppColors.redFlash;
      _flashAnimation = ColorTween(
        begin: color,
        end: Colors.transparent,
      ).animate(_flashController);
      _flashController.forward(from: 0);
    }
    _lastPrice = newPrice;
  }

  String? _validateBuy(int price, int balance) {
    if (_quantity <= 0) return 'Enter a quantity of at least 1';
    final value = _quantity * price;
    if (value > balance) {
      return 'Needs ₹${formatPrice(value)}, you have ₹${formatPrice(balance)}';
    }
    return null;
  }

  String? _validateSell(int heldQty) {
    if (_quantity <= 0) return 'Enter a quantity of at least 1';
    if (_quantity > heldQty) {
      return 'You hold $heldQty ${widget.symbol}. Enter $heldQty or fewer to sell.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final openPrice = MockMarket.initialPrices[widget.symbol] ?? 0;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is OrderPlaced &&
            state.order.symbol == widget.symbol &&
            !_navigatedToConfirmation) {
          _navigatedToConfirmation = true;
          setState(() => _quantity = 1);
          final holding = state.holdings[widget.symbol];
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderConfirmationPage(
                order: state.order,
                balancePaise: state.balancePaise,
                holdingQty: holding?.quantity ?? 0,
                holdingAvgCost: holding?.avgCostPaise ?? 0,
              ),
            ),
          ).then((_) => _navigatedToConfirmation = false);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: StreamBuilder<Map<String, int>>(
          stream: MockMarket.stream,
          builder: (context, snapshot) {
            final prices = snapshot.data ?? MockMarket.initialPrices;
            final currentPrice = prices[widget.symbol] ?? 0;
            _triggerFlash(currentPrice);

            final change = currentPrice - openPrice;
            final changePct =
                openPrice > 0 ? (change / openPrice) * 100 : 0.0;
            final isPositive = change >= 0;
            final changeColor = isPositive ? AppColors.green : AppColors.red;
            final changeSign = isPositive ? '+' : '−';
            final changeText =
                '$changeSign${formatPrice(change.abs())} ($changeSign${changePct.abs().toStringAsFixed(2)}%) today';

            return BlocBuilder<PortfolioBloc, PortfolioState>(
              builder: (context, pState) {
                int balance = 0;
                int heldQty = 0;
                if (pState is PortfolioLoaded) {
                  balance = pState.balancePaise;
                  heldQty = pState.heldQty(widget.symbol);
                } else if (pState is OrderPlaced) {
                  balance = pState.balancePaise;
                  heldQty = pState.heldQty(widget.symbol);
                }

                final error = _isBuy
                    ? _validateBuy(currentPrice, balance)
                    : _validateSell(heldQty);
                final orderValue = _quantity * currentPrice;
                final maxBuy =
                    currentPrice > 0 ? balance ~/ currentPrice : 0;

                return Column(
                  children: [
                    _buildTopBar(context),
                    _buildLtpSection(currentPrice, changeText, changeColor),
                    _buildSideToggle(),
                    _buildQuantitySection(heldQty, maxBuy),
                    _buildOrderSummary(
                        currentPrice, orderValue, balance, heldQty),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Fills at the LTP at the instant you confirm. Price and order value refresh on every tick.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _buildSubmitButton(context, currentPrice, error),
                  ],
                );
              },
            );
          },
        ),
      ),
    ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.chevron_left,
                size: 24, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.symbol,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NSE · Market order',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.greenBadge,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLtpSection(
      int currentPrice, String changeText, Color changeColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LAST TRADED PRICE',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _flashAnimation,
            builder: (context, child) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _flashAnimation.value ?? Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: child,
              );
            },
            child: Text(
              '₹${formatPrice(currentPrice)}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            changeText,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: changeColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isBuy = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: _isBuy ? AppColors.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Buy',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _isBuy ? AppColors.onGreen : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isBuy = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: !_isBuy ? AppColors.red : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Sell',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color:
                          !_isBuy ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantitySection(int heldQty, int maxBuy) {
    final error = _isBuy
        ? (_quantity <= 0 ? 'Enter a quantity of at least 1' : null)
        : _validateSell(heldQty);

    final infoText = _isBuy
        ? 'Held $heldQty · Max buy $maxBuy'
        : 'Held $heldQty';

    final presets = _isBuy
        ? [10, 25, 50, maxBuy]
        : [
            if (heldQty > 0) ...[
              if (heldQty >= 10) 10,
              if (heldQty >= 25) 25,
              heldQty,
            ],
          ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quantity',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                infoText,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Stepper
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: error != null ? AppColors.red : AppColors.blue,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                _stepperButton('−', () {
                  if (_quantity > 1) setState(() => _quantity--);
                }),
                Expanded(
                  child: Center(
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                _stepperButton('+', () {
                  setState(() => _quantity++);
                }),
              ],
            ),
          ),
          if (error != null && _quantity > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.error_outline, size: 16, color: AppColors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          // Quick select chips
          Wrap(
            spacing: 8,
            children: presets.map((v) {
              final isSelected = v == _quantity;
              final label = (_isBuy && v == maxBuy) ? 'Max $v' : '$v';
              return GestureDetector(
                onTap: () => setState(() => _quantity = v),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.blueBadge : Colors.transparent,
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? AppColors.blue : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceHighlight,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(
      int price, int orderValue, int balance, int heldQty) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            _summaryRow('Price (live LTP)', '₹${formatPrice(price)}'),
            const SizedBox(height: 12),
            _summaryRow('Quantity', '$_quantity'),
            const SizedBox(height: 12),
            _summaryRow(
              'Order value',
              '₹${formatPrice(orderValue)}',
              valueBold: true,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: AppColors.border, height: 1),
            ),
            if (_isBuy) ...[
              _summaryRow(
                  'Available balance', '₹${formatPrice(balance)}'),
              const SizedBox(height: 12),
              _summaryRow(
                'Balance after order',
                '₹${formatPrice(balance - orderValue)}',
              ),
            ] else ...[
              _summaryRow('Shares held', '$heldQty'),
              const SizedBox(height: 12),
              _summaryRow(
                'Shares after order',
                _quantity <= heldQty ? '${heldQty - _quantity}' : '—',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool valueBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: valueBold ? 16 : 14,
            fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
      BuildContext context, int currentPrice, String? error) {
    final enabled = error == null && _quantity > 0;
    final buttonColor = _isBuy ? AppColors.green : AppColors.red;
    final textColor = _isBuy ? AppColors.onGreen : Colors.white;

    final buttonText = _isBuy
        ? 'Buy $_quantity ${widget.symbol}  ·  ₹${formatPrice(_quantity * currentPrice)}'
        : 'Sell $_quantity ${widget.symbol}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 34),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: enabled
              ? () {
                  context.read<PortfolioBloc>().add(PlaceOrder(
                        symbol: widget.symbol,
                        isBuy: _isBuy,
                        quantity: _quantity,
                        pricePaise: currentPrice,
                      ));
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: textColor,
            disabledBackgroundColor: buttonColor.withValues(alpha: 0.3),
            disabledForegroundColor: textColor.withValues(alpha: 0.5),
          ),
          child: Text(buttonText),
        ),
      ),
    );
  }
}
