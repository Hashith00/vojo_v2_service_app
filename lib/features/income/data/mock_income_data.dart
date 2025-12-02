class MockIncomeData {
  static final List<Map<String, dynamic>> monthlyIncome = [
    {'month': 'Jan', 'amount': 45000.0},
    {'month': 'Feb', 'amount': 52000.0},
    {'month': 'Mar', 'amount': 48000.0},
    {'month': 'Apr', 'amount': 61000.0},
    {'month': 'May', 'amount': 55000.0},
    {'month': 'Jun', 'amount': 67000.0},
    {'month': 'Jul', 'amount': 72000.0},
    {'month': 'Aug', 'amount': 68000.0},
    {'month': 'Sep', 'amount': 75000.0},
    {'month': 'Oct', 'amount': 82000.0},
    {'month': 'Nov', 'amount': 78000.0},
    {'month': 'Dec', 'amount': 85000.0},
  ];

  static double get totalIncome {
    return monthlyIncome.fold(
      0,
      (sum, item) => sum + (item['amount'] as double),
    );
  }
}
