import 'package:cash_on_board/controllers/ad_controller.dart';
import 'package:cash_on_board/controllers/auth_controller.dart';
import 'package:cash_on_board/controllers/withdraw_controller.dart';
import 'package:cash_on_board/models/user_model.dart';
import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/currency_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  _WalletScreenState createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final authController = Get.find<AuthController>();
  final adController = Get.find<AdController>();
  final withdrawController = Get.find<WithdrawController>();
  Map<String, Map<String, double>> earningStats = {};
  String selectedPeriod = 'daily';

  @override
  void initState() {
    super.initState();
    _fetchEarningStats();
    _listenToEarnings();
  }

  Future<void> _fetchEarningStats() async {
    final user = await authController.getUserInfo();
    if (user != null) {
      final stats = await adController.getEarningStats(user.uid);
      if (mounted) {
        setState(() {
          earningStats = stats;
        });
      }
    }
  }

  void _listenToEarnings() {
    final userId = authController.auth.currentUser?.uid;
    if (userId != null) {
      FirebaseFirestore.instance
          .collection('earnings')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .listen((_) {
        _fetchEarningStats();
      });
    }
  }

  String getTotalEarnings(String period, String currency) {
    final types = ['ad', 'signup', 'referral', 'check_in'];
    final total = types.fold(0.0, (sum, type) => sum + (earningStats[period]?[type] ?? 0.0));
    return CurrencyUtils.formatCurrency(total, currency);
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: ColorUtils.bgcolor,
      body: SafeArea(
        child: Container(
          height: height,
          width: width,
          color: ColorUtils.bgcolor,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Wallet Dashboard',
                      style: TextThemeUtils.largeText(context),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Balance Box
                  Obx(
                    () => authController.isLoading.value
                        ? const Center(child: CircularProgressIndicator())
                        : StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(authController.auth.currentUser?.uid)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              } else if (snapshot.hasError) {
                                return const Center(child: Text('Something went wrong. Please try again later.'));
                              } else if (!snapshot.hasData || !snapshot.data!.exists) {
                                return const Center(child: Text('No history available.'));
                              } else {
                                final userData = snapshot.data!.data() as Map<String, dynamic>;
                                final totalBalance = (userData['balance'] ?? 0).toDouble();
                                final currency = userData['currency'] ?? 'PKR';
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: ColorUtils.backgroundWhite,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 25,
                                        backgroundColor: const Color(0xFFE5DBF6),
                                        child: const Icon(Icons.credit_card, color: ColorUtils.primaryBlue),
                                      ),
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Your Balance',
                                            style: TextThemeUtils.mediumText(context),
                                          ),
                                          Text(
                                            CurrencyUtils.formatCurrency(totalBalance, currency),
                                            style: TextThemeUtils.headingText(context),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                  ),

                  const SizedBox(height: 16),

                  // Withdraw Money Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorUtils.backgroundWhite,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Withdraw Money',
                                style: TextThemeUtils.headingText(context),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Set an amount to withdraw your money',
                                style: TextThemeUtils.smallText(context),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: () async {
                            final user = await authController.getUserInfo();
                            if (user != null) {
                              _showWithdrawDialog(context, user, withdrawController);
                            } else {
                              Get.snackbar(
                                'Error',
                                'Unable to fetch user details. Please try again.',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorUtils.primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Withdraw',
                            style: TextThemeUtils.buttonText(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Earnings Statistics with Line Chart
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorUtils.backgroundWhite,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with Dropdown
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Earnings Statistics',
                              style: TextThemeUtils.headingText(context),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 3,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: DropdownButton<String>(
                                dropdownColor: Colors.white,
                                value: selectedPeriod,
                                underline: const SizedBox(),
                                icon: const Icon(Icons.arrow_drop_down, color: ColorUtils.darkgrey, size: 20),
                                style: TextThemeUtils.smallText(context)?.copyWith(
                                  color: ColorUtils.darkgrey,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: ['daily', 'weekly', 'monthly', 'yearly']
                                    .map((period) => DropdownMenuItem(
                                          value: period,
                                          child: Text(period.capitalizeFirst!),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  if (mounted) {
                                    setState(() {
                                      selectedPeriod = value!;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Earnings Display
                        FutureBuilder<UserModel?>(
                          future: authController.getUserInfo(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final currency = snapshot.data!.currency;
                            return Text(
                              getTotalEarnings(selectedPeriod, currency),
                              style: TextThemeUtils.largeText(context, color: ColorUtils.Gradientcolor2.colors.first),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${selectedPeriod.capitalizeFirst} Earnings',
                          style: TextThemeUtils.smallText(context),
                        ),
                        const SizedBox(height: 16),

                        // Earnings Breakdown
                        FutureBuilder<UserModel?>(
                          future: authController.getUserInfo(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final currency = snapshot.data!.currency;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Breakdown:',
                                  style: TextThemeUtils.mediumText(context),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Ads:',
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                    Text(
                                      CurrencyUtils.formatCurrency(
                                          earningStats[selectedPeriod]?['ad'] ?? 0.0, currency),
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Signup:',
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                    Text(
                                      CurrencyUtils.formatCurrency(
                                          earningStats[selectedPeriod]?['signup'] ?? 0.0, currency),
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Referral:',
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                    Text(
                                      CurrencyUtils.formatCurrency(
                                          earningStats[selectedPeriod]?['referral'] ?? 0.0, currency),
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Check-in:',
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                    Text(
                                      CurrencyUtils.formatCurrency(
                                          earningStats[selectedPeriod]?['check_in'] ?? 0.0, currency),
                                      style: TextThemeUtils.smallText(context),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Line Chart
                        FutureBuilder<UserModel?>(
                          future: authController.getUserInfo(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final currency = snapshot.data!.currency;
                            return SizedBox(
                              height: 200,
                              child: LineChart(
                                LineChartData(
                                  borderData: FlBorderData(show: false),
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 1,
                                        getTitlesWidget: (value, _) {
                                          final periods = ['Daily', 'Weekly', 'Monthly', 'Yearly'];
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8.0, right: 8),
                                            child: Text(
                                              periods[value.toInt()],
                                              style: TextThemeUtils.smallText(context),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 40,
                                        getTitlesWidget: (value, _) {
                                          return Text(
                                            CurrencyUtils.formatCurrency(value, currency).split(' ')[1],
                                            style: TextThemeUtils.smallText(context),
                                          );
                                        },
                                      ),
                                    ),
                                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  ),
                                  gridData: FlGridData(show: true, drawVerticalLine: false),
                                  minX: 0,
                                  maxX: 3,
                                  minY: 0,
                                  maxY: [
                                    double.parse(getTotalEarnings('daily', currency).split(' ')[1]),
                                    double.parse(getTotalEarnings('weekly', currency).split(' ')[1]),
                                    double.parse(getTotalEarnings('monthly', currency).split(' ')[1]),
                                    double.parse(getTotalEarnings('yearly', currency).split(' ')[1]),
                                  ].reduce((a, b) => a > b ? a : b) * 1.2,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: [
                                        FlSpot(0, double.parse(getTotalEarnings('daily', currency).split(' ')[1])),
                                        FlSpot(1, double.parse(getTotalEarnings('weekly', currency).split(' ')[1])),
                                        FlSpot(2, double.parse(getTotalEarnings('monthly', currency).split(' ')[1])),
                                        FlSpot(3, double.parse(getTotalEarnings('yearly', currency).split(' ')[1])),
                                      ],
                                      isCurved: true,
                                      color: ColorUtils.Gradientcolor.colors[1],
                                      barWidth: 4,
                                      dotData: FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: ColorUtils.primaryBlue.withOpacity(0.1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        Container(
                          width: width,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: ColorUtils.backgroundWhite,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Withdrawal History',
                                style: TextThemeUtils.headingText(context),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: height * 0.3,
                                width: width,
                                child: StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('withdrawals')
                                      .where('userId', isEqualTo: authController.auth.currentUser?.uid)
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                      return const Center(child: CircularProgressIndicator());
                                    } else if (snapshot.hasError) {
                                      return Center(
                                        child: Text(
                                          'An error occurred: ${snapshot.error}',
                                          style: const TextStyle(color: Colors.red),
                                        ),
                                      );
                                    } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                      return const Center(child: Text('No withdrawal history found.'));
                                    }

                                    final withdrawals = snapshot.data!.docs;
                                    return ListView.builder(
                                      shrinkWrap: true,
                                      physics: const ClampingScrollPhysics(),
                                      itemCount: withdrawals.length,
                                      itemBuilder: (context, index) {
                                        final doc = withdrawals[index];
                                        final data = doc.data() as Map<String, dynamic>?;

                                        if (data == null) {
                                          return const ListTile(title: Text('Invalid data entry'));
                                        }

                                        final amount = (data['amount'] ?? 0).toDouble();
                                        final currency = data['currency'] ?? 'PKR';
                                        final timestamp = data['createdAt'];
                                        final bank = data['bankName'] ?? 'Unknown Bank';
                                        final status = data['status'] ?? 'Pending';

                                        String formattedDate = 'Unknown Date';
                                        if (timestamp is Timestamp) {
                                          formattedDate = timestamp.toDate().toString().split(' ')[0];
                                        }

                                        return _buildWithdrawalItem(
                                          context,
                                          amount: CurrencyUtils.formatCurrency(amount, currency),
                                          date: formattedDate,
                                          bank: bank,
                                          status: status,
                                          statusColor: _getStatusColor(status),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
              )
              ),
            ),
          ),
        )
      );
  }

  void _showWithdrawDialog(BuildContext context, UserModel user, WithdrawController controller) {
    if (user.bankName == null || user.accountholderName == null || user.accountNumber == null) {
      _showAddBankDetailsDialog(context, user, controller);
    } else {
      _showWithdrawAmountDialog(context, user, controller);
    }
  }

  void _showAddBankDetailsDialog(BuildContext context, UserModel user, WithdrawController controller) {
    final bankNameController = TextEditingController();
    final accountHolderNameController = TextEditingController();
    final accountNumberController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text(
          'Add Bank Details',
          style: TextThemeUtils.headingText(context),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bankNameController,
                decoration: InputDecoration(
                  labelText: 'Bank Name',
                  labelStyle: TextThemeUtils.smallText(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: accountHolderNameController,
                decoration: InputDecoration(
                  labelText: 'Account Holder Name',
                  labelStyle: TextThemeUtils.smallText(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: accountNumberController,
                decoration: InputDecoration(
                  labelText: 'Account Number',
                  labelStyle: TextThemeUtils.smallText(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextThemeUtils.mediumText(context, color: Colors.red),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: controller.isLoading.value
                  ? null
                  : () async {
                      await controller.addBankDetails(
                        user,
                        bankNameController.text,
                        accountHolderNameController.text,
                        accountNumberController.text,
                      );
                      if (controller.bankDetailsAdded.value) {
                        Get.back();
                        _showWithdrawAmountDialog(context, user, controller);
                      }
                    },
              child: Text(
                controller.isLoading.value ? 'Loading...' : 'Save',
                style: TextThemeUtils.mediumText(
                  context,
                  color: controller.isLoading.value ? Colors.grey : ColorUtils.primaryBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWithdrawAmountDialog(BuildContext context, UserModel user, WithdrawController controller) {
    final amountController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Withdraw Funds', style: TextThemeUtils.headingText(context)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bank Details:', style: TextThemeUtils.mediumText(context)),
              const SizedBox(height: 8),
              Text('Bank Name: ${user.bankName}', style: TextThemeUtils.smallText(context)),
              Text('Account Holder: ${user.accountholderName}', style: TextThemeUtils.smallText(context)),
              Text('Account Number: ${user.accountNumber}', style: TextThemeUtils.smallText(context)),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: InputDecoration(
                  labelText: 'Amount (${user.currency})',
                  labelStyle: TextThemeUtils.smallText(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextThemeUtils.mediumText(context, color: Colors.red)),
          ),
          Obx(() => TextButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                        final amount = double.tryParse(amountController.text) ?? 0.0;
                        await controller.submitWithdrawalRequest(user, amount);
                        
                      },
                child: Text(
                  controller.isLoading.value ? 'Loading...' : 'Submit',
                  style: TextThemeUtils.mediumText(
                      context,
                      color: controller.isLoading.value ? Colors.grey : ColorUtils.primaryBlue),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildWithdrawalItem(
    BuildContext context, {
    required String amount,
    required String date,
    required String bank,
    required String status,
    required Color statusColor,
  }) {
    return Container(

   
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorUtils.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: TextThemeUtils.headingText(context).copyWith(color: ColorUtils.primaryBlue),
                ),
                const SizedBox(height: 4),
                Text('Date: $date', style: TextThemeUtils.smallText(context)),
                Text('Bank: $bank', style: TextThemeUtils.smallText(context)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextThemeUtils.smallText(context, color: statusColor).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}