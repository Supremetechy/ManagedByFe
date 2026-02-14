import 'package:flutter/foundation.dart';
import '../models/payment.dart';
import '../services/payment_service.dart';

class PaymentProvider with ChangeNotifier {
  final PaymentService _paymentService = PaymentService();
  
  List<Payment> _payments = [];
  Payment? _selectedPayment;
  bool _isLoading = false;
  String? _errorMessage;

  List<Payment> get payments => _payments;
  Payment? get selectedPayment => _selectedPayment;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPayments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.getPayments();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPaymentById(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedPayment = await _paymentService.getPaymentById(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPaymentsByTenant(String tenantId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.getPaymentsByTenant(tenantId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPaymentsByProperty(String propertyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.getPaymentsByProperty(propertyId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPayment(Payment payment) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newPayment = await _paymentService.createPayment(payment);
      _payments.add(newPayment);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePayment(Payment payment) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedPayment = await _paymentService.updatePayment(payment);
      final index = _payments.indexWhere((p) => p.id == updatedPayment.id);
      if (index != -1) {
        _payments[index] = updatedPayment;
      }
      _selectedPayment = updatedPayment;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePayment(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _paymentService.deletePayment(id);
      _payments.removeWhere((p) => p.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<Payment> getPendingPayments() {
    return _payments.where((p) => p.status == 'Pending').toList();
  }

  List<Payment> getOverduePayments() {
    return _payments.where((p) => p.isOverdue).toList();
  }

  List<Payment> getPaidPayments() {
    return _payments.where((p) => p.isPaid).toList();
  }

  double getTotalRevenue({DateTime? startDate, DateTime? endDate}) {
    var paidPayments = _payments.where((p) => p.isPaid);
    
    if (startDate != null) {
      paidPayments = paidPayments.where((p) => 
        p.paidDate != null && p.paidDate!.isAfter(startDate)
      );
    }
    
    if (endDate != null) {
      paidPayments = paidPayments.where((p) => 
        p.paidDate != null && p.paidDate!.isBefore(endDate)
      );
    }
    
    return paidPayments.fold(0.0, (sum, payment) => sum + payment.amount);
  }
}
