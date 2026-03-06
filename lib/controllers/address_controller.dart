import 'package:get/get.dart';

import '../models/address.dart';

class AddressController extends GetxController {
  final addresses = <Address>[
    const Address(
      id: 'addr1',
      label: 'Home',
      recipient: 'Alex Mercer',
      phone: '+1 555 111 2222',
      line1: '742 Evergreen Terrace',
      line2: 'Apt 12B',
      city: 'Springfield',
      state: 'IL',
      zip: '62704',
      isDefault: true,
    ),
    const Address(
      id: 'addr2',
      label: 'Work',
      recipient: 'Alex Mercer',
      phone: '+1 555 111 2222',
      line1: '240 Market Street',
      line2: 'Floor 6',
      city: 'Chicago',
      state: 'IL',
      zip: '60601',
    ),
  ].obs;

  void setDefault(Address address) {
    final updated = addresses
        .map((item) => item.copyWith(isDefault: item.id == address.id))
        .toList();
    addresses.assignAll(updated);
  }

  void addAddress(Address address) {
    addresses.add(address);
  }
}











