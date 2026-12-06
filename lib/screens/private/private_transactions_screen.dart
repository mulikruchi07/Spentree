import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:spentree/core/app_style.dart';
import 'package:spentree/core/auth_helper.dart';
import 'package:spentree/core/database/local_transaction.dart';
import 'package:spentree/core/entitlement_service.dart';
import 'package:spentree/core/monthly_insights_service.dart';
import 'package:spentree/core/transaction_service.dart';
import 'private_transaction_models.dart';
import 'select_private_expenses_screen.dart';

class PrivateTransactionsScreen extends StatefulWidget {
  const PrivateTransactionsScreen({super.key});

  @override
  State<PrivateTransactionsScreen> createState() =>
      _PrivateTransactionsScreenState();
}

class _PrivateTransactionsScreenState extends State<PrivateTransactionsScreen> {
  bool _isPickerOpen = false;
  DateTime _focusedDate = DateTime.now();
  final DateTime _today = DateTime.now();

  final MonthlyInsightsService _insights = MonthlyInsightsService();
  int _dailyLimit = 500;

  // Live swipe progress/direction per transaction id, same pattern as the
  // Buckets expense-row swipe — a genuine red overlay layer, not a
  // background-color swap, ramped to full by 75% of the drag.
  final Map<int, double> _dragProgress = {};
  final Map<int, DismissDirection> _dragDirection = {};

  BorderRadius _cardRadiusForDrag(int txId) {
    final raw = _dragProgress[txId] ?? 0.0;
    final direction = _dragDirection[txId];
    if (raw <= 0 || direction == null || direction == DismissDirection.none) {
      return BorderRadius.circular(15.0);
    }
    final squareAmount = (raw / 0.08).clamp(0.0, 1.0);
    final roundedRadius = const Radius.circular(15.0);
    final squaredRadius = Radius.circular(15.0 * (1 - squareAmount));

    final squareLeft = direction == DismissDirection.startToEnd;
    return BorderRadius.only(
      topLeft: squareLeft ? squaredRadius : roundedRadius,
      bottomLeft: squareLeft ? squaredRadius : roundedRadius,
      topRight: squareLeft ? roundedRadius : squaredRadius,
      bottomRight: squareLeft ? roundedRadius : squaredRadius,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDailyLimit();
  }

  Future<void> _loadDailyLimit() async {
    try {
      final fields = await AuthHelper.fetchDecryptedUserFields();
      final raw = fields?['daily_limit'];
      if (raw != null) {
        final parsed = double.tryParse(raw.toString());
        if (parsed != null && mounted)
          setState(() => _dailyLimit = parsed.round());
      }
    } catch (_) {
      // Keep the default.
    }
  }

  void _moveWeek(int days) =>
      setState(() => _focusedDate = _focusedDate.add(Duration(days: days)));

  List<DateTime> _getWeekDays() {
    int currentWeekday = _focusedDate.weekday;
    DateTime startOfWeek = _focusedDate.subtract(
      Duration(days: currentWeekday - 1),
    );
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  void _onMonthChanged(int newMonthIndex) {
    setState(() {
      int year = _focusedDate.year;
      int day = _focusedDate.day;
      int maxDays = DateTime(year, newMonthIndex + 2, 0).day;
      if (day > maxDays) day = maxDays;
      _focusedDate = DateTime(year, newMonthIndex + 1, day);
    });
  }

  void _onYearChanged(int newYear) {
    setState(
      () => _focusedDate = DateTime(
        newYear,
        _focusedDate.month,
        _focusedDate.day,
      ),
    );
  }

  Future<void> _removeFromPrivate(LocalTransaction tx) async {
    await PrivateTransactionService().unmarkPrivate(tx);
    setState(() {
      _dragProgress.remove(tx.id);
      _dragDirection.remove(tx.id); // Clear direction state
    });
  }

  @override
  Widget build(BuildContext context) {
    MediaQuery.platformBrightnessOf(context);

    // DEFENSE IN DEPTH ONLY, same posture as BucketsScreen — the real
    // enforcement belongs wherever this eventually talks to a backend.
    // For now (local-only, per the current build), this client check is
    // what stands between a Free account and the vault.
    return ListenableBuilder(
      listenable: EntitlementService(),
      builder: (context, _) {
        if (!EntitlementService().isProForCurrentUser) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && Navigator.canPop(context)) Navigator.pop(context);
          });
          return Scaffold(backgroundColor: AppColors.bgWhite);
        }
        return _buildScaffold(context);
      },
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return ListenableBuilder(
          listenable: PrivateTransactionService(),
          builder: (context, _) {
            final dayTransactions = PrivateTransactionService()
                .privateTransactionsForDay(_focusedDate);
            final totalToday = dayTransactions.fold(
              0.0,
              (sum, tx) => sum + tx.amount,
            );

            return Scaffold(
              backgroundColor: AppColors.bgWhite,
              body: SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Private",
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              color: AppColors.colblack,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "Expenses",
                            style: GoogleFonts.montserrat(
                              fontSize: 36,
                              color: AppColors.colblack,
                              fontWeight: FontWeight.w600,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildCalendarBox(),
                      const SizedBox(height: 28),
                      _buildTodaysExpenseCard(totalToday),
                      const SizedBox(height: 20),
                      _buildAddExpenseButton(),
                      const SizedBox(height: 20),

                      if (dayTransactions.isEmpty)
                        _buildEmptyState()
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dayTransactions.length,
                          itemBuilder: (context, index) =>
                              _buildTransactionCard(dayTransactions[index]),
                        ),

                      const SizedBox(height: 32),
                      _buildTipSection(),
                      const SizedBox(height: 20),
                      Divider(color: AppColors.divider, thickness: 1),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          "Planted with love in Mumbai, India",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTodaysExpenseCard(double total) {
    final pct = _insights.getDailyPercentage(total, _dailyLimit);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today's Expense",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Rs. ${total.toStringAsFixed(2)}",
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colblack,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddExpenseButton() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SelectPrivateExpensesScreen(initialDate: _focusedDate),
          ),
        );
      },
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primaryGreen,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.colwhite, size: 20),
            const SizedBox(width: 8),
            Text(
              "Add Expense",
              style: GoogleFonts.poppins(
                color: AppColors.colwhite,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Text(
          "You have not added\nany expense here",
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.white500,
          ),
        ),
      ),
    );
  }

  // --- SWIPE TO REMOVE FROM PRIVATE — both directions, same red-overlay
  // fade used in Buckets (a real layer drawn OVER the whole card, not a
  // background color change behind still-visible content). ---
  Widget _buildTransactionCard(LocalTransaction tx) {
    // The margin is moved outside the Dismissible into this Padding
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Dismissible(
          key: ValueKey(tx.id),
          direction: DismissDirection.horizontal,
          onDismissed: (_) => _removeFromPrivate(tx),
          onUpdate: (details) {
            setState(() {
              _dragProgress[tx.id] = details.progress;
              _dragDirection[tx.id] = details.direction; // Track direction
            });
          },
          background: _buildSwipeReveal(alignStart: true),
          secondaryBackground: _buildSwipeReveal(alignStart: false),
          child: _buildCardContent(tx),
        ),
      ),
    );
  }

  Widget _buildSwipeReveal({required bool alignStart}) {
    return Container(
      color: AppColors.destructiveRed,
      alignment: alignStart ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Icon(Icons.lock_open_rounded, color: AppColors.colwhite, size: 24),
    );
  }

  Widget _buildCardContent(LocalTransaction tx) {
    final rawProgress = (_dragProgress[tx.id] ?? 0.0).clamp(0.0, 1.0);
    final overlayOpacity = (rawProgress / 0.75).clamp(0.0, 1.0);
    final primaryTextColor = AppColors.transactionCardPrimaryText(tx.category);

    return Stack(
      children: [
        Container(
          // Margin removed from here
          width: double.infinity,
          height: 76.0,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.transactionCardBackground(tx.category),
            borderRadius: _cardRadiusForDrag(tx.id), // Apply dynamic radius
          ),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: AppColors.iconbox,
                  borderRadius: BorderRadius.circular(9.63),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.colblack.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  TransactionService().getIconForCategory(tx.category),
                  color: AppColors.colblack,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tx.receiverName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    Text(
                      (tx.type == 'Cash') ? "Cash" : "Bank account",
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "- Rs. ${NumberFormat('#,##0').format(tx.amount)}",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    TimeOfDay.fromDateTime(tx.dateTime).format(context),
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (overlayOpacity > 0)
          Positioned.fill(
            child: IgnorePointer(
              // Removed bottom: 15 to match full height
              child: Opacity(
                opacity: overlayOpacity,
                child: Container(
                  color: AppColors
                      .destructiveRed, // Simplified, parent ClipRRect handles corners
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- CALENDAR (identical structure/behaviour to Hide Transactions) ---
  Widget _buildCalendarBox() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _isPickerOpen = !_isPickerOpen),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => _moveWeek(-7),
                  child: Icon(
                    Icons.chevron_left,
                    size: 24,
                    color: AppColors.colblack,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      DateFormat('MMMM').format(_focusedDate),
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.colblack,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('yyyy').format(_focusedDate),
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.colblack,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _moveWeek(7),
                  child: Icon(
                    Icons.chevron_right,
                    size: 24,
                    color: AppColors.colblack,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _isPickerOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: _buildWeekStrip(),
            secondChild: _buildScrollPickers(),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip() {
    final weekDays = _getWeekDays();
    final dayNames = ["M", "T", "W", "T", "F", "S", "S"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        DateTime date = weekDays[index];
        bool isFocused =
            date.day == _focusedDate.day &&
            date.month == _focusedDate.month &&
            date.year == _focusedDate.year;
        bool isToday =
            date.day == _today.day &&
            date.month == _today.month &&
            date.year == _today.year;

        return GestureDetector(
          onTap: () => setState(() => _focusedDate = date),
          child: Column(
            children: [
              Text(
                dayNames[index],
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.white500,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 48,
                decoration: BoxDecoration(
                  color: isFocused ? AppColors.datebox : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isToday)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: AppColors.colblack,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 9),
                    Text(
                      "${date.day}",
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildScrollPickers() {
    return SizedBox(
      height: 120,
      child: Row(
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: FixedExtentScrollController(
                initialItem: _focusedDate.month - 1,
              ),
              itemExtent: 32,
              onSelectedItemChanged: _onMonthChanged,
              children: List.generate(
                12,
                (index) => Center(
                  child: Text(
                    DateFormat('MMMM').format(DateTime(2025, index + 1)),
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      color: AppColors.colblack,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: FixedExtentScrollController(
                initialItem: _focusedDate.year - 2025,
              ),
              itemExtent: 32,
              onSelectedItemChanged: (index) => _onYearChanged(2025 + index),
              children: List.generate(
                11,
                (index) => Center(
                  child: Text(
                    "${2025 + index}",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      color: AppColors.colblack,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tip of the day",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.colblack,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Cooking one meal at home can save enough to grow 3 new leaves.",
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w500,
            color: AppColors.white500,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
