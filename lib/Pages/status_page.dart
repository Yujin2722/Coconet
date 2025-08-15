import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pie_chart/pie_chart.dart';

class StatusPage extends StatelessWidget {
  final int seedlingCount;
  final int immatureCount;
  final int cutCount;
  final int deformedCount;
  final int rodentdamagedCount;
  final Future<void> Function() fetchCounts;

  const StatusPage({
    super.key,
    required this.seedlingCount,
    required this.immatureCount,
    required this.cutCount,
    required this.deformedCount,
    required this.rodentdamagedCount,
    required this.fetchCounts,
  });

@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Seednut Status',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    color: const Color.fromRGBO(0, 196, 159, 1),
                    onPressed: () => fetchCounts(),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              // For Selection Row
              Center(
                child: Text(
                  'For Selection',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildCountBox(
                      'Seedlings',
                      seedlingCount,
                      const LinearGradient(
                        colors: [
                          Color.fromRGBO(0, 196, 159, 1),
                          Color.fromRGBO(131, 240, 174, 1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _buildCountBox(
                      'Immature',
                      immatureCount,
                      const LinearGradient(
                        colors: [
                          Color.fromRGBO(0, 196, 159, 1),
                          Color.fromRGBO(131, 240, 174, 1),
                        ],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                      context,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),
              // Enhanced Pie Chart
              _buildPieChart(
                context,
                dataMap: {
                  'Seedling': seedlingCount.toDouble(),
                  'Immature': immatureCount.toDouble(),
                },
                colorList: [
                  const Color.fromRGBO(241, 243, 241, 1),
                  const Color.fromRGBO(183, 210, 11, 1),
                ],
              ),
              const SizedBox(height: 24.0),
              // For Exclusion Row
              Center(
                child: Text(
                  'For Exclusion',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildCountBox(
                      'Deformed',
                      deformedCount,
                      const LinearGradient(
                        colors: [
                          Color(0xFF1A237E), // Deep indigo
                          Color(0xFF3949AB), // Indigo
                          Color(0xFF6A8FCB), // Lighter blue
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _buildCountBox(
                      'Cut',
                      cutCount,
                      const LinearGradient(
                        colors: [
                          Color(0xFF1A237E), // Deep indigo
                          Color(0xFF3949AB), // Indigo
                          Color(0xFF6A8FCB), // Lighter blue
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _buildCountBox(
                      'Rodent Damaged',
                      rodentdamagedCount,
                      const LinearGradient(
                        colors: [
                          Color(0xFF1A237E), // Deep indigo
                          Color(0xFF3949AB), // Indigo
                          Color(0xFF6A8FCB), // Lighter blue
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      context,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),
              // Enhanced Pie Chart
              _buildPieChart(
                context,
                dataMap: {
                  'Deformed': deformedCount.toDouble(),
                  'Cut': cutCount.toDouble(),
                  'Rodent Damaged': rodentdamagedCount.toDouble(),
                },
                colorList: [
                  const Color.fromRGBO(245, 193, 66, 1),
                  const Color.fromRGBO(255, 88, 77, 1),
                  const Color.fromRGBO(139, 69, 19, 1),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(BuildContext context,
    {required Map<String, double> dataMap, required List<Color> colorList}) {
  return Container(
    padding: const EdgeInsets.all(16.0), // Padding inside the box
    decoration: BoxDecoration(
      color: Colors.white, // Background color of the box
      borderRadius: BorderRadius.circular(16.0), // Rounded corners
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.3), // Shadow color
          spreadRadius: 3,
          blurRadius: 6,
          offset: const Offset(0, 3), // Shadow offset
        ),
      ],
    ),
    child: PieChart(
      dataMap: dataMap,
      colorList: colorList,
      chartType: ChartType.disc,
      chartRadius: MediaQuery.of(context).size.width / 2.5,
      legendOptions: const LegendOptions(
        legendPosition: LegendPosition.left,
        showLegends: true,
        legendTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      chartValuesOptions: const ChartValuesOptions(
        showChartValues: true,
        showChartValuesInPercentage: true,
        showChartValueBackground: false,
        chartValueStyle: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: Color.fromRGBO(26, 35, 126, 1),
        ),
      ),
    ),
  );
}


  Widget _buildCountBox(
      String label, int count, Gradient gradient, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.12,
      width: screenWidth * 0.35,
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: screenHeight * 0.008),
          Text(
            count.toString(),
            style: GoogleFonts.poppins(
              fontSize: screenWidth * 0.08,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
