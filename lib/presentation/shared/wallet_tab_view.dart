import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../../core/repository/app_repository.dart';
import '../../core/utils/data_state.dart';
import '../widgets/app/shell_chrome.dart';
import '../widgets/custom_widgets/custom_button.dart';

class WalletTabView extends StatelessWidget {
  final UserRole role;

  const WalletTabView({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    if (role == UserRole.driver) {
      return const _DriverEarningsView();
    }
    return _OwnerWalletView(isFleet: role == UserRole.fleetOwner);
  }
}

class _DriverEarningsView extends StatefulWidget {
  const _DriverEarningsView();

  @override
  State<_DriverEarningsView> createState() => _DriverEarningsViewState();
}

class _DriverEarningsViewState extends State<_DriverEarningsView> {
  int period = 0;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        const BrandHeader(avatarLetter: 'R'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Text(
            StringConstants.myEarnings,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px24,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: ColorConstants.dootxFieldBg,
              borderRadius: BorderRadius.circular(Dimensions.px10),
            ),
            child: Row(
              children: [
                _PeriodChip(
                  label: StringConstants.daily,
                  selected: period == 0,
                  onTap: () => setState(() => period = 0),
                ),
                _PeriodChip(
                  label: StringConstants.weekly,
                  selected: period == 1,
                  onTap: () => setState(() => period = 1),
                ),
                _PeriodChip(
                  label: StringConstants.monthly,
                  selected: period == 2,
                  onTap: () => setState(() => period = 2),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Dimensions.px20),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px16),
              border: Border.all(color: ColorConstants.dootxBorderGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WalletBalance(
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px32,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                Text(
                  '+12% from yesterday',
                  style: AppTextStyles.mediumText(
                    fontSize: Dimensions.px12,
                    color: ColorConstants.laPalma,
                  ),
                ),
                const SizedBox(height: Dimensions.px14),
                CustomButton(
                  label: StringConstants.withdrawToBank,
                  btnColor: ColorConstants.dootxOrange,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px48,
                  icon: Icons.account_balance_outlined,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: const [
              Expanded(
                child: _MiniStat(
                  label: StringConstants.completedTrips,
                  value: '14 today',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  label: StringConstants.activeHours,
                  value: '8.5 hrs',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Text(
                StringConstants.recentPayouts,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const Spacer(),
              Text(
                StringConstants.viewAll,
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px10),
        ...MockLogisticsData.walletTxns
            .take(2)
            .map(
              (txn) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: _TxnTile(txn: txn),
              ),
            ),
      ],
    );
  }
}

class _OwnerWalletView extends StatelessWidget {
  final bool isFleet;

  const _OwnerWalletView({required this.isFleet});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        BrandHeader(avatarLetter: isFleet ? 'K' : 'C'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Dimensions.px20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1C1C1E), Color(0xFF2C2C2E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(Dimensions.px18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      StringConstants.totalBalance,
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px13,
                        color: ColorConstants.dootxMutedGray,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: ColorConstants.white,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _WalletBalance(
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px28,
                    color: ColorConstants.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ColorConstants.dootxSuccessSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '↑ +₹ 12,400 today',
                    style: AppTextStyles.mediumText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.laPalma,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _ActionCircle(
                label: StringConstants.addMoney,
                icon: Icons.add,
                color: ColorConstants.dootxOrange,
              ),
              _ActionCircle(
                label: StringConstants.withdraw,
                icon: Icons.arrow_upward,
                color: ColorConstants.dootxDarkText,
              ),
              _ActionCircle(
                label: StringConstants.transfer,
                icon: Icons.swap_horiz,
                color: ColorConstants.dootxDarkText,
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Text(
                StringConstants.recentTransactions,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const Spacer(),
              Text(
                '${StringConstants.viewAll} >',
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px10),
        ...MockLogisticsData.walletTxns.map(
          (txn) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: _TxnTile(txn: txn),
          ),
        ),
      ],
    );
  }
}

class _WalletBalance extends StatefulWidget {
  final TextStyle style;

  const _WalletBalance({required this.style});

  @override
  State<_WalletBalance> createState() => _WalletBalanceState();
}

class _WalletBalanceState extends State<_WalletBalance> {
  double? _balance;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final userId = await SharedPrefHelper.getString(SharedPrefs.userId);
      if (userId == null || userId.trim().isEmpty) {
        throw StateError('User ID is missing. Please sign in again.');
      }

      final result = await injector<AppRepository>().getWalletByUserId(
        userId: userId,
      );
      if (result is DataFailed<Map<String, dynamic>>) {
        throw StateError(result.error ?? 'Could not load wallet balance.');
      }

      final rows = result.data?['data'];
      if (rows is! List || rows.isEmpty || rows.first is! Map) {
        throw const FormatException(
          'Wallet response did not contain a balance.',
        );
      }
      final wallet = Map<String, dynamic>.from(rows.first as Map);
      dynamic value;
      for (final entry in wallet.entries) {
        if (entry.key.toLowerCase() == 'currentbalance') {
          value = entry.value;
          break;
        }
      }
      final balance = value is num
          ? value.toDouble()
          : double.tryParse(value?.toString() ?? '');
      if (balance == null) {
        throw const FormatException(
          'Wallet response contained an invalid balance.',
        );
      }
      if (mounted) setState(() => _balance = balance);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SizedBox(
        height: 28,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.style.color,
            ),
          ),
        ),
      );
    }
    if (_error != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              'Balance unavailable',
              style: widget.style.copyWith(fontSize: 14),
            ),
          ),
          IconButton(
            onPressed: _loadBalance,
            tooltip: _error,
            icon: Icon(Icons.refresh, color: widget.style.color),
          ),
        ],
      );
    }
    return Text(
      NumberFormat.currency(
        locale: 'en_IN',
        symbol: '₹ ',
        decimalDigits: 2,
      ).format(_balance),
      style: widget.style,
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? ColorConstants.white : ColorConstants.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: selected
                ? AppTextStyles.boldText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxDarkText,
                  )
                : AppTextStyles.regularText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxTextGray,
                  ),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px12),
        border: Border.all(color: ColorConstants.dootxBorderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px12,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px16,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _ActionCircle({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: color,
          child: Icon(icon, color: ColorConstants.white),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.mediumText(
            fontSize: Dimensions.px12,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ],
    );
  }
}

class _TxnTile extends StatelessWidget {
  final WalletTxn txn;

  const _TxnTile({required this.txn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px12),
        border: Border.all(color: ColorConstants.dootxBorderGray),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: ColorConstants.dootxFieldBg,
            child: Icon(
              txn.isCredit
                  ? Icons.local_shipping_outlined
                  : Icons.account_balance_outlined,
              color: ColorConstants.dootxDarkText,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.title,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px14,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                Text(
                  txn.subtitle,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px12,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                txn.amount,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px14,
                  color: txn.isCredit
                      ? ColorConstants.laPalma
                      : ColorConstants.persianRed,
                ),
              ),
              Text(
                txn.status,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px11,
                  color: ColorConstants.laPalma,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
