enum ReferenceColor {
  red,
  green,
  blue,
}

class ReferenceObject {
  final String id;
  final String name;
  final double areaCm2;
  final ReferenceColor color;
  final String description;

  ReferenceObject({
    required this.id,
    required this.name,
    required this.areaCm2,
    required this.color,
    required this.description,
  });

  static List<ReferenceObject> predefinedObjects = [
    ReferenceObject(
      id: 'square_2cm',
      name: '2cm Square',
      areaCm2: 4.0,
      color: ReferenceColor.red,
      description: '2cm x 2cm red square',
    ),
    ReferenceObject(
      id: 'coin_quarter',
      name: 'US Quarter',
      areaCm2: 4.52,
      color: ReferenceColor.red,
      description: 'US Quarter coin (2.4cm diameter)',
    ),
    ReferenceObject(
      id: 'coin_penny',
      name: 'US Penny',
      areaCm2: 2.85,
      color: ReferenceColor.red,
      description: 'US Penny coin (1.9cm diameter)',
    ),
    ReferenceObject(
      id: 'credit_card',
      name: 'Credit Card',
      areaCm2: 46.0,
      color: ReferenceColor.blue,
      description: 'Standard credit card (8.56 x 5.398 cm)',
    ),
  ];
}

