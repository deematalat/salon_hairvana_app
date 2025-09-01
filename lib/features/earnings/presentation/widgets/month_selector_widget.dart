import 'package:flutter/material.dart';

class MonthSelectorWidget extends StatelessWidget {
  final int selectedYear;
  final int selectedMonth;
  final Function(int year, int month) onMonthChanged;

  const MonthSelectorWidget({
    Key? key,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onMonthChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 20 : 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 400) {
              // Stack vertically on very small screens
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: const Color(0xFF667eea),
                        size: isTablet ? 24 : 20,
                      ),
                      SizedBox(width: isTablet ? 12 : 8),
                      Expanded(
                        child: Text(
                          'Monthly Revenue for:',
                          style: TextStyle(
                            fontSize: isTablet ? 18 : 16,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isTablet ? 16 : 12),
                  Row(
                    children: [
                      Expanded(child: _buildMonthDropdown(context)),
                      SizedBox(width: isTablet ? 12 : 8),
                      Expanded(child: _buildYearDropdown(context)),
                    ],
                  ),
                ],
              );
            } else {
              // Row layout for larger screens
              return Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: const Color(0xFF667eea),
                    size: isTablet ? 24 : 20,
                  ),
                  SizedBox(width: isTablet ? 12 : 8),
                  Text(
                    'Monthly Revenue for:',
                    style: TextStyle(
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  _buildMonthDropdown(context),
                  SizedBox(width: isTablet ? 12 : 8),
                  _buildYearDropdown(context),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildMonthDropdown(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    const months = [
      {'value': 1, 'label': 'January'},
      {'value': 2, 'label': 'February'},
      {'value': 3, 'label': 'March'},
      {'value': 4, 'label': 'April'},
      {'value': 5, 'label': 'May'},
      {'value': 6, 'label': 'June'},
      {'value': 7, 'label': 'July'},
      {'value': 8, 'label': 'August'},
      {'value': 9, 'label': 'September'},
      {'value': 10, 'label': 'October'},
      {'value': 11, 'label': 'November'},
      {'value': 12, 'label': 'December'},
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 16 : 12, vertical: isTablet ? 12 : 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: DropdownButton<int>(
        value: selectedMonth,
        underline: Container(),
        isExpanded: true,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: isTablet ? 16 : 14,
          fontWeight: FontWeight.w500,
        ),
        items: months.map((month) {
          return DropdownMenuItem<int>(
            value: month['value'] as int,
            child: Text(
              month['label'] as String,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (int? newMonth) {
          if (newMonth != null) {
            onMonthChanged(selectedYear, newMonth);
          }
        },
      ),
    );
  }

  Widget _buildYearDropdown(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final currentYear = DateTime.now().year;
    final years = List.generate(5, (index) => currentYear - 2 + index);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 16 : 12, vertical: isTablet ? 12 : 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: DropdownButton<int>(
        value: selectedYear,
        underline: Container(),
        isExpanded: true,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: isTablet ? 16 : 14,
          fontWeight: FontWeight.w500,
        ),
        items: years.map((year) {
          return DropdownMenuItem<int>(
            value: year,
            child: Text(
              year.toString(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (int? newYear) {
          if (newYear != null) {
            onMonthChanged(newYear, selectedMonth);
          }
        },
      ),
    );
  }
} 