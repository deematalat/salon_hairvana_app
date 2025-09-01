import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/salon_address.dart';
import '../providers/address_provider.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

class AddressManagementCard extends ConsumerStatefulWidget {
  const AddressManagementCard({Key? key}) : super(key: key);

  @override
  ConsumerState<AddressManagementCard> createState() => _AddressManagementCardState();
}

class _AddressManagementCardState extends ConsumerState<AddressManagementCard> {
  bool _isEditing = false;
  bool _hasShownError = false;
  bool _hasShownSuccess = false;
  
  late TextEditingController streetAddressController;
  late TextEditingController cityController;
  late TextEditingController stateController;
  late TextEditingController zipCodeController;
  late TextEditingController countryController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAddress();
    });
  }

  void _initializeControllers() {
    streetAddressController = TextEditingController();
    cityController = TextEditingController();
    stateController = TextEditingController();
    zipCodeController = TextEditingController();
    countryController = TextEditingController();
  }

  void _loadAddress() {
    final selectedSalon = ref.read(selectedSalonProvider);
    if (selectedSalon != null) {
      ref.read(addressNotifierProvider.notifier).loadAddress(selectedSalon.id);
    }
  }

  void _populateControllers(SalonAddress address) {
    streetAddressController.text = address.streetAddress;
    cityController.text = address.city;
    stateController.text = address.state;
    zipCodeController.text = address.zipCode;
    countryController.text = address.country;
  }

  void _clearControllers() {
    streetAddressController.clear();
    cityController.clear();
    stateController.clear();
    zipCodeController.clear();
    countryController.clear();
  }

  @override
  void dispose() {
    streetAddressController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipCodeController.dispose();
    countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressNotifierProvider);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Listen for address changes and populate controllers
    ref.listen<SalonAddress?>(addressProvider, (previous, next) {
      if (next != null && !_isEditing) {
        _populateControllers(next);
      }
    });

    // Show success/error messages
    if (addressState.successMessage != null && !_hasShownSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hasShownSuccess = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(addressState.successMessage!),
            backgroundColor: Colors.green,
          ),
        );
        Future.delayed(const Duration(seconds: 3), () {
          ref.read(addressNotifierProvider.notifier).clearSuccessMessage();
          _hasShownSuccess = false;
        });
      });
    }

    if (addressState.error != null && !_hasShownError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hasShownError = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(addressState.error!),
            backgroundColor: Colors.red,
          ),
        );
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) {
            ref.read(addressNotifierProvider.notifier).clearError();
            _hasShownError = false;
          }
        });
      });
    }

    // Reset flags when state changes
    if (addressState.error == null) {
      _hasShownError = false;
    }
    if (addressState.successMessage == null) {
      _hasShownSuccess = false;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFB16CEA),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Salon Address',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (addressState.address != null && !_isEditing)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                        _populateControllers(addressState.address!);
                      });
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                  ),
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (addressState.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(color: Color(0xFFB16CEA)),
                    ),
                  )
                else if (addressState.address == null && !_isEditing)
                  _buildNoAddressView()
                else if (_isEditing)
                  _buildEditForm(addressState)
                else
                  _buildAddressDisplay(addressState.address!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAddressView() {
    return Column(
      children: [
        Icon(
          Icons.location_off,
          size: 48,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 16),
        Text(
          'No address set',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Add your salon address to help customers find you',
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isEditing = true;
                _clearControllers();
              });
            },
            icon: const Icon(Icons.add_location),
            label: const Text('Add Address'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB16CEA),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressDisplay(SalonAddress address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.location_on, color: const Color(0xFFB16CEA), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Current Address',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildAddressRow('Street', address.streetAddress),
        _buildAddressRow('City', address.city),
        _buildAddressRow('State', address.state),
        _buildAddressRow('ZIP Code', address.zipCode),
        _buildAddressRow('Country', address.country),
        const SizedBox(height: 20),
                 SizedBox(
           width: double.infinity,
           child: OutlinedButton.icon(
             onPressed: () {
               setState(() {
                 _isEditing = true;
                 _populateControllers(address);
               });
             },
             icon: const Icon(Icons.edit, size: 16),
             label: const Text('Edit'),
             style: OutlinedButton.styleFrom(
               foregroundColor: const Color(0xFFB16CEA),
               side: const BorderSide(color: Color(0xFFB16CEA)),
             ),
           ),
         ),
      ],
    );
  }

  Widget _buildAddressRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(AddressState addressState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Address Information',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: streetAddressController,
          label: 'Street Address',
          hint: 'Enter street address',
          icon: Icons.home,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: cityController,
                label: 'City',
                hint: 'Enter city',
                icon: Icons.location_city,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: stateController,
                label: 'State',
                hint: 'Enter state',
                icon: Icons.map,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: zipCodeController,
                label: 'ZIP Code',
                hint: 'Enter ZIP code',
                icon: Icons.pin_drop,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: countryController,
                label: 'Country',
                hint: 'Enter country',
                icon: Icons.public,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _isEditing = false;
                  });
                },
                child: const Text('Cancel'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                  side: BorderSide(color: Colors.grey[400]!),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: addressState.isCreating || addressState.isUpdating
                    ? null
                    : () => _saveAddress(),
                child: addressState.isCreating || addressState.isUpdating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB16CEA),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFB16CEA)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFB16CEA), width: 2),
        ),
      ),
    );
  }

  void _saveAddress() {
    final selectedSalon = ref.read(selectedSalonProvider);
    if (selectedSalon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a salon first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final streetAddress = streetAddressController.text.trim();
    final city = cityController.text.trim();
    final state = stateController.text.trim();
    final zipCode = zipCodeController.text.trim();
    final country = countryController.text.trim();

    if (streetAddress.isEmpty || city.isEmpty || state.isEmpty || zipCode.isEmpty || country.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all address fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final currentAddressState = ref.read(addressNotifierProvider);
    if (currentAddressState.address == null) {
      // Create new address
      ref.read(addressNotifierProvider.notifier).createAddress(
        salonId: selectedSalon.id,
        streetAddress: streetAddress,
        city: city,
        stateName: state,
        zipCode: zipCode,
        country: country,
      );
    } else {
      // Update existing address
      ref.read(addressNotifierProvider.notifier).updateAddress(
        salonId: selectedSalon.id,
        streetAddress: streetAddress,
        city: city,
        stateName: state,
        zipCode: zipCode,
        country: country,
      );
    }

    setState(() {
      _isEditing = false;
    });
  }


} 