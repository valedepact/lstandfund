import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class ReportFlowSheet extends StatefulWidget {
  const ReportFlowSheet({super.key});

  @override
  State<ReportFlowSheet> createState() => _ReportFlowSheetState();
}

class _ReportFlowSheetState extends State<ReportFlowSheet> {
  String? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 32),
          const Text("Report an Item", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text("Help the community by providing details", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 48),
          
          GestureDetector(
            onTap: () => setState(() => _selectedType = 'lost'),
            child: _reportOption(
              Icons.search, 
              "I lost something", 
              "Notify people in the area",
              _selectedType == 'lost',
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => setState(() => _selectedType = 'found'),
            child: _reportOption(
              Icons.camera_alt, 
              "I found something", 
              "Upload a photo to find the owner",
              _selectedType == 'found',
            ),
          ),
          
          const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _selectedType != null ? () async {
                  Navigator.pop(context);
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateReportScreen(type: _selectedType!),
                    ),
                  );
                  
                  // If report was successfully created, refresh the items list
                  if (result == true && context.mounted) {
                    context.read<AppProvider>().loadItems();
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedType != null ? const Color(0xFF4F46E5) : Colors.grey,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("CONTINUE", style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            )
        ],
      ),
    );
  }

  Widget _reportOption(IconData icon, String title, String sub, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4F46E5).withOpacity(0.1) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFFE5E7EB),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: isSelected ? const Color(0xFF4F46E5) : Colors.grey[600]),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFF4F46E5) : Colors.black,
              )),
              Text(sub, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          if (isSelected)
            const Icon(Icons.check_circle, color: Color(0xFF4F46E5), size: 24),
        ],
      ),
    );
  }
}

class CreateReportScreen extends StatefulWidget {
  final String type;
  
  const CreateReportScreen({super.key, required this.type});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Electronics';
  bool _isLoadingLocation = false;
  bool _isSubmitting = false;
  String? _currentLocationName;
  double? _latitude;
  double? _longitude;
  
  List<String> _categories = [];

  // Common location suggestions for better UX
  final List<String> _locationSuggestions = [
    'Starbucks Coffee',
    'Central Park',
    'Airport Terminal',
    'Shopping Mall',
    'University Campus',
    'Train Station',
    'Bus Stop',
    'Library',
    'Gym/Fitness Center',
    'Restaurant',
    'Hotel Lobby',
    'Office Building',
    'Parking Garage',
    'Beach',
    'Hospital',
  ];

  List<String> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();
    _locationController.addListener(_onLocationChanged);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final appProvider = context.read<AppProvider>();
    await appProvider.loadCategories();
    setState(() {
      _categories = appProvider.categories;
      if (_categories.isNotEmpty) {
        _selectedCategory = _categories.first;
      }
    });
  }

  void _onLocationChanged() {
    final query = _locationController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredSuggestions = []);
      return;
    }
    
    setState(() {
      _filteredSuggestions = _locationSuggestions
          .where((location) => location.toLowerCase().contains(query))
          .take(5)
          .toList();
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    
    try {
      // Simulate GPS location fetch (in real app, use geolocator package)
      await Future.delayed(const Duration(seconds: 2));
      
      // Mock location data - in real app, this would be actual GPS coordinates
      _latitude = 37.7749;
      _longitude = -122.4194;
      
      // Simulate reverse geocoding (in real app, use geocoding package)
      final mockLocationName = _getMockLocationName();
      
      setState(() {
        _currentLocationName = mockLocationName;
        _locationController.text = mockLocationName;
        _isLoadingLocation = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📍 Current location detected'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to get location. Please enter manually.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  String _getMockLocationName() {
    // Mock location names - in real app, this would come from reverse geocoding
    final locations = [
      'Starbucks, 123 Main St',
      'Central Library, Downtown',
      'City Mall, 2nd Floor',
      'University Campus, Building A',
      'Metro Station, Platform 2',
    ];
    return locations[DateTime.now().millisecond % locations.length];
  }

  void _selectSuggestion(String suggestion) {
    _locationController.text = suggestion;
    setState(() => _filteredSuggestions = []);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.type == 'lost' ? 'Report Lost Item' : 'Report Found Item'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: widget.type == 'lost' ? Colors.red[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.type == 'lost' ? Icons.search : Icons.camera_alt,
                    color: widget.type == 'lost' ? Colors.red : Colors.green,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.type == 'lost' ? 'Lost Item Report' : 'Found Item Report',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          widget.type == 'lost' 
                            ? 'Help others find your lost item'
                            : 'Help reunite someone with their item',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            _buildTextField('Item Title', _titleController, 'e.g., Blue MacBook Pro'),
            const SizedBox(height: 20),
            
            _buildLocationField(),
            const SizedBox(height: 20),
            
            const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  items: _categories.map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            _buildTextField('Description', _descriptionController, 'Provide more details...', maxLines: 4),
            
            const SizedBox(height: 32),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  Icon(Icons.add_a_photo, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  const Text('Add Photos', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Photos help identify items faster', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'SUBMIT REPORT',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Spacer(),
            TextButton.icon(
              onPressed: _isLoadingLocation ? null : _getCurrentLocation,
              icon: _isLoadingLocation 
                ? const SizedBox(
                    width: 16, 
                    height: 16, 
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, size: 16),
              label: Text(_isLoadingLocation ? 'Getting...' : 'Use Current'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF4F46E5),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        Stack(
          children: [
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                hintText: 'Where was it ${widget.type}?',
                prefixIcon: const Icon(Icons.location_on, color: Colors.grey),
                suffixIcon: _locationController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _locationController.clear();
                        setState(() => _filteredSuggestions = []);
                      },
                    )
                  : null,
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
                  borderSide: const BorderSide(color: Color(0xFF4F46E5)),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            
            // Location suggestions dropdown
            if (_filteredSuggestions.isNotEmpty)
              Positioned(
                top: 60,
                left: 0,
                right: 0,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredSuggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = _filteredSuggestions[index];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.location_on, size: 16, color: Colors.grey),
                          title: Text(suggestion, style: const TextStyle(fontSize: 14)),
                          onTap: () => _selectSuggestion(suggestion),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
        
        // Location accuracy indicator
        if (_currentLocationName != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.gps_fixed, size: 14, color: Colors.green[600]),
                const SizedBox(width: 4),
                Text(
                  'GPS location detected',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        
        // Quick location buttons
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _quickLocationChip('Current Location', Icons.my_location),
            _quickLocationChip('Home', Icons.home),
            _quickLocationChip('Work', Icons.work),
            _quickLocationChip('School', Icons.school),
          ],
        ),
      ],
    );
  }

  Widget _quickLocationChip(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        if (label == 'Current Location') {
          _getCurrentLocation();
        } else {
          // For demo purposes, set mock locations
          final mockLocations = {
            'Home': '123 Home Street, Residential Area',
            'Work': '456 Business Ave, Downtown',
            'School': '789 University Blvd, Campus',
          };
          _locationController.text = mockLocations[label] ?? label;
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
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
              borderSide: const BorderSide(color: Color(0xFF4F46E5)),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.removeListener(_onLocationChanged);
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    // Validate form
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an item title')),
      );
      return;
    }

    if (_locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a location')),
      );
      return;
    }

    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a description')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final appProvider = context.read<AppProvider>();
      
      // Use mock coordinates if GPS wasn't used
      final lat = _latitude ?? 37.7749; // Default to San Francisco
      final lng = _longitude ?? -122.4194;

      final result = await appProvider.createItem(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        itemType: widget.type,
        latitude: lat,
        longitude: lng,
        locationName: _locationController.text,
        karmaReward: 100,
      );

      if (mounted) {
        if (result['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${widget.type == 'lost' ? 'Lost' : 'Found'} item report submitted!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${result['error']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}