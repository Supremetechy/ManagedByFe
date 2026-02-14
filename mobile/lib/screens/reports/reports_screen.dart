import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/property_provider.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/maintenance_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'This Month';
  final List<String> _periods = ['This Week', 'This Month', 'This Quarter', 'This Year', 'All Time'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<PropertyProvider>().fetchProperties(),
      context.read<TenantProvider>().fetchTenants(),
      context.read<PaymentProvider>().fetchPayments(),
      context.read<MaintenanceProvider>().fetchMaintenanceRequests(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => _periods.map((period) {
              return PopupMenuItem(
                value: period,
                child: Text(period),
              );
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(_selectedPeriod, style: const TextStyle(fontSize: 14)),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Financial Overview
            _buildSectionTitle('Financial Overview'),
            _buildFinancialOverview(),
            const SizedBox(height: 24),

            // Revenue Chart
            _buildSectionTitle('Revenue Trend'),
            _buildRevenueChart(),
            const SizedBox(height: 24),

            // Occupancy Stats
            _buildSectionTitle('Occupancy Statistics'),
            _buildOccupancyStats(),
            const SizedBox(height: 24),

            // Payment Status
            _buildSectionTitle('Payment Status'),
            _buildPaymentStatusChart(),
            const SizedBox(height: 24),

            // Maintenance Stats
            _buildSectionTitle('Maintenance Overview'),
            _buildMaintenanceStats(),
            const SizedBox(height: 24),

            // Property Performance
            _buildSectionTitle('Property Performance'),
            _buildPropertyPerformance(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFinancialOverview() {
    return Consumer<PaymentProvider>(
      builder: (context, provider, child) {
        final totalRevenue = provider.getTotalRevenue();
        final paidPayments = provider.getPaidPayments();
        final pendingPayments = provider.getPendingPayments();
        final overduePayments = provider.getOverduePayments();

        final pendingAmount = pendingPayments.fold(0.0, (sum, p) => sum + p.amount);
        final overdueAmount = overduePayments.fold(0.0, (sum, p) => sum + p.amount);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Revenue',
                        NumberFormat.currency(symbol: '\$').format(totalRevenue),
                        Icons.trending_up,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        'Pending',
                        NumberFormat.currency(symbol: '\$').format(pendingAmount),
                        Icons.schedule,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Overdue',
                        NumberFormat.currency(symbol: '\$').format(overdueAmount),
                        Icons.warning,
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        'Collected',
                        '${paidPayments.length}',
                        Icons.check_circle,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    return Consumer<PaymentProvider>(
      builder: (context, provider, child) {
        final payments = provider.getPaidPayments();
        
        // Group payments by month
        final monthlyRevenue = <int, double>{};
        for (var payment in payments) {
          if (payment.paidDate != null) {
            final month = payment.paidDate!.month;
            monthlyRevenue[month] = (monthlyRevenue[month] ?? 0) + payment.amount;
          }
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${(value / 1000).toStringAsFixed(0)}k',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                                        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                          if (value.toInt() >= 1 && value.toInt() <= 12) {
                            return Text(
                              months[value.toInt() - 1],
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(12, (index) {
                        final month = index + 1;
                        return FlSpot(month.toDouble(), monthlyRevenue[month] ?? 0);
                      }),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOccupancyStats() {
    return Consumer<PropertyProvider>(
      builder: (context, propertyProvider, child) {
        final totalProperties = propertyProvider.properties.length;
        final occupiedProperties = propertyProvider.getOccupiedProperties().length;
        final vacantProperties = propertyProvider.getVacantProperties().length;
        final occupancyRate = totalProperties > 0 
            ? (occupiedProperties / totalProperties * 100).toStringAsFixed(1) 
            : '0.0';

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildOccupancyIndicator('Occupied', occupiedProperties, Colors.green),
                    _buildOccupancyIndicator('Vacant', vacantProperties, Colors.orange),
                    _buildOccupancyIndicator('Total', totalProperties, Colors.blue),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: totalProperties > 0 ? occupiedProperties / totalProperties : 0,
                  backgroundColor: Colors.grey[300],
                  color: Colors.green,
                  minHeight: 10,
                ),
                const SizedBox(height: 8),
                Text(
                  'Occupancy Rate: $occupancyRate%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOccupancyIndicator(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildPaymentStatusChart() {
    return Consumer<PaymentProvider>(
      builder: (context, provider, child) {
        final paidCount = provider.getPaidPayments().length;
        final pendingCount = provider.getPendingPayments().length;
        final overdueCount = provider.getOverduePayments().length;
        final total = paidCount + pendingCount + overdueCount;

        if (total == 0) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('No payment data available')),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: paidCount.toDouble(),
                            title: '$paidCount',
                            color: Colors.green,
                            radius: 60,
                          ),
                          PieChartSectionData(
                            value: pendingCount.toDouble(),
                            title: '$pendingCount',
                            color: Colors.orange,
                            radius: 60,
                          ),
                          PieChartSectionData(
                            value: overdueCount.toDouble(),
                            title: '$overdueCount',
                            color: Colors.red,
                            radius: 60,
                          ),
                        ],
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem('Paid', Colors.green, paidCount),
                    _buildLegendItem('Pending', Colors.orange, pendingCount),
                    _buildLegendItem('Overdue', Colors.red, overdueCount),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(String label, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('$label: $count'),
        ],
      ),
    );
  }

  Widget _buildMaintenanceStats() {
    return Consumer<MaintenanceProvider>(
      builder: (context, provider, child) {
        final pending = provider.getPendingRequests().length;
        final inProgress = provider.getInProgressRequests().length;
        final completed = provider.getCompletedRequests().length;
        final urgent = provider.getUrgentRequests().length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildMaintenanceCard('Pending', pending, Colors.orange),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMaintenanceCard('In Progress', inProgress, Colors.blue),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildMaintenanceCard('Completed', completed, Colors.green),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMaintenanceCard('Urgent', urgent, Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMaintenanceCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyPerformance() {
    return Consumer2<PropertyProvider, PaymentProvider>(
      builder: (context, propertyProvider, paymentProvider, child) {
        final properties = propertyProvider.properties;
        
        if (properties.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('No properties available')),
            ),
          );
        }

        return Column(
          children: properties.take(5).map((property) {
            // Calculate revenue for this property
            final propertyPayments = paymentProvider.payments
                .where((p) => p.propertyId == property.id && p.isPaid)
                .toList();
            final revenue = propertyPayments.fold(0.0, (sum, p) => sum + p.amount);

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: property.isOccupied ? Colors.green : Colors.orange,
                  child: Icon(
                    property.isOccupied ? Icons.check : Icons.home,
                    color: Colors.white,
                  ),
                ),
                title: Text(property.name),
                subtitle: Text(
                  '${property.numberOfUnits} units • ${property.isOccupied ? "Occupied" : "Vacant"}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormat.currency(symbol: '\$').format(revenue),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const Text(
                      'Revenue',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
