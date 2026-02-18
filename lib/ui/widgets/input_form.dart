import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../models/farm_data.dart';
import '../../providers/farm_provider.dart';

class InputForm extends StatefulWidget {
  final Function(FarmData) onGenerate;

  const InputForm({super.key, required this.onGenerate});

  @override
  State<InputForm> createState() => _InputFormState();
}

class _InputFormState extends State<InputForm> {
  final _formKey = GlobalKey<FormState>();

  // Form Controllers with default values (for demo)
  final TextEditingController _locationController = TextEditingController(
    text: "Tamil Nadu",
  );
  // Rainfall removed
  final TextEditingController _sizeController = TextEditingController(
    text: "3",
  );
  final TextEditingController _priceController = TextEditingController(
    text: "2600",
  );

  String _season = "Kharif";
  String _soilType = "Clay";
  String _waterSource = "Rainfed";
  String _tempRange = "28-34";
  String _marketTrend = "Rising";

  final List<String> _waterSourceOptions = [
    "Rainfed",
    "Borewell",
    "Canal",
    "Open Well",
    "Drip Irrigation",
  ];

  @override
  void dispose() {
    _locationController.dispose();
    _sizeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final farmProvider = Provider.of<FarmProvider>(context);
    final isLoading = farmProvider.isLoading;

    return Card(
      elevation: 4,
      shadowColor: Colors.black26,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Farm Parameters",
                style: GoogleFonts.inter(
                  color: Colors.green[800],
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              _buildTextField(
                "Location",
                _locationController,
                LucideIcons.mapPin,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildDropdown("Season", _season, [
                      "Kharif",
                      "Rabi",
                      "Zaid",
                    ], (val) => setState(() => _season = val!)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdown(
                      "Soil Type",
                      _soilType,
                      ["Clay", "Loam", "Sandy", "Black"],
                      (val) => setState(() => _soilType = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildDropdown(
                "Water Source",
                _waterSource,
                _waterSourceOptions,
                (val) => setState(() => _waterSource = val!),
              ),
              const SizedBox(height: 16),

              _buildDropdown("Temperature", _tempRange, [
                "20-25",
                "25-30",
                "28-34",
                "35-40",
              ], (val) => setState(() => _tempRange = val!)),
              const SizedBox(height: 16),

              // Rainfall removed
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      "Size (Acres)",
                      _sizeController,
                      LucideIcons.ruler,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      "Price (₹/Q)",
                      _priceController,
                      LucideIcons.coins,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildDropdown(
                "Market Price Trend",
                _marketTrend,
                ["Rising", "Stable", "Falling"],
                (val) => setState(() => _marketTrend = val!),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "Consulting AgriAI Models...",
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.sparkles, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              "Generate Agri-Insights",
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final data = FarmData(
        location: _locationController.text,
        season: _season,
        soilType: _soilType,
        waterSource: _waterSource,
        // Rainfall removed
        temperature: _tempRange,
        farmSize: double.tryParse(_sizeController.text) ?? 0,
        marketTrend: _marketTrend,
        currentPrice: double.tryParse(_priceController.text) ?? 0,
      );
      widget.onGenerate(data);
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (val) => val == null || val.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: Colors.grey[700]),
        prefixIcon: Icon(icon, size: 20, color: Colors.green[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.green[600]!, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.green[600]),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.green[600]!, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 0,
            ),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: GoogleFonts.inter()),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
