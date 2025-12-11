import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers for text fields
  final TextEditingController _dayController = TextEditingController();
  final TextEditingController _monthController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  
  // Result variables
  String _result = '';
  String _detailedResult = '';
  Color _resultColor = Colors.blue;
  
  // Focus nodes for better UX
  final FocusNode _dayFocus = FocusNode();
  final FocusNode _monthFocus = FocusNode();
  final FocusNode _yearFocus = FocusNode();
  
  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _dayFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    super.dispose();
  }
  
  void _calculateAge() {
    if (_formKey.currentState!.validate()) {
      final day = int.parse(_dayController.text);
      final month = int.parse(_monthController.text);
      final year = int.parse(_yearController.text);
      
      final birthDate = DateTime(year, month, day);
      final currentDate = DateTime.now();
      
      // Check if birthdate is in the future
      if (birthDate.isAfter(currentDate)) {
        setState(() {
          _result = 'Invalid Date';
          _detailedResult = 'Birth date cannot be in the future';
          _resultColor = Colors.red;
        });
        return;
      }
      
      // Calculate age
      int years = currentDate.year - birthDate.year;
      int months = currentDate.month - birthDate.month;
      int days = currentDate.day - birthDate.day;
      
      // Adjust for negative days/months
      if (days < 0) {
        months--;
        // Get days in previous month
        final previousMonth = DateTime(currentDate.year, currentDate.month - 1, 1);
        days += DateTime(previousMonth.year, previousMonth.month + 1, 0).day;
      }
      
      if (months < 0) {
        years--;
        months += 12;
      }
      
      // Format result
      final yearText = years == 1 ? 'year' : 'years';
      final monthText = months == 1 ? 'month' : 'months';
      final dayText = days == 1 ? 'day' : 'days';
      
      setState(() {
        _result = '$years $yearText';
        _detailedResult = 'Detailed: $years $yearText, $months $monthText, $days $dayText';
        _resultColor = Colors.green;
      });
      
      // Hide keyboard
      FocusScope.of(context).unfocus();
    }
  }
  
  void _clearFields() {
    _dayController.clear();
    _monthController.clear();
    _yearController.clear();
    setState(() {
      _result = '';
      _detailedResult = '';
    });
    FocusScope.of(context).requestFocus(_dayFocus);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Age Calculator',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade800,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  margin: const EdgeInsets.only(bottom: 30),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue.shade100, width: 1),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 50,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Enter your birth date',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        DateFormat('dd/MM/yyyy').format(DateTime.now()),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Input Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Day Input
                      _buildInputField(
                        controller: _dayController,
                        focusNode: _dayFocus,
                        label: 'Day',
                        hint: 'DD',
                        maxLength: 2,
                        nextFocus: _monthFocus,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter day';
                          }
                          final day = int.tryParse(value);
                          if (day == null || day < 1 || day > 31) {
                            return 'Enter valid day (1-31)';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Month Input
                      _buildInputField(
                        controller: _monthController,
                        focusNode: _monthFocus,
                        label: 'Month',
                        hint: 'MM',
                        maxLength: 2,
                        nextFocus: _yearFocus,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter month';
                          }
                          final month = int.tryParse(value);
                          if (month == null || month < 1 || month > 12) {
                            return 'Enter valid month (1-12)';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Year Input
                      _buildInputField(
                        controller: _yearController,
                        focusNode: _yearFocus,
                        label: 'Year',
                        hint: 'YYYY',
                        maxLength: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter year';
                          }
                          final year = int.tryParse(value);
                          final currentYear = DateTime.now().year;
                          if (year == null || year < 1900 || year > currentYear) {
                            return 'Enter valid year (1900-$currentYear)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _calculateAge,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calculate, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Calculate Age',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 60,
                      child: ElevatedButton(
                        onPressed: _clearFields,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Icon(Icons.refresh, size: 24),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // Result Display
                if (_result.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _resultColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: _resultColor.withOpacity(0.3), width: 1),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Your Age',
                          style: TextStyle(
                            fontSize: 16,
                            color: _resultColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _result,
                          style: TextStyle(
                            fontSize: 42,
                            color: _resultColor,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        if (_detailedResult.isNotEmpty)
                          Text(
                            _detailedResult,
                            style: TextStyle(
                              fontSize: 14,
                              color: _resultColor.withOpacity(0.8),
                            ),
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 30),
                
                // Info Section
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue.shade700,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Enter your birth date in DD/MM/YYYY format. '
                          'The calculator will show your exact age in years, months, and days.',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required int maxLength,
    required String? Function(String?) validator,
    FocusNode? nextFocus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: Icon(
              label == 'Day' 
                ? Icons.calendar_view_day
                : label == 'Month'
                  ? Icons.date_range
                  : Icons.calendar_month,
              color: Colors.blue.shade400,
            ),
          ),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          textInputAction: nextFocus != null ? TextInputAction.next : TextInputAction.done,
          onFieldSubmitted: (_) {
            if (nextFocus != null) {
              FocusScope.of(context).requestFocus(nextFocus);
            }
          },
          validator: validator,
        ),
      ],
    );
  }
}