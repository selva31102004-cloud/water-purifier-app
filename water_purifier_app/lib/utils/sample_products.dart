import '../models/product.dart';

const _brands = [
  'AquaPure',
  'BlueDrop',
  'ClearLife',
  'HydroSafe',
  'PureNest',
  'CrystalFlow',
];

// (model name, category, base price, description)
const _models = [
  ('RO Compact 7L', 'RO', 7999, 'Compact RO purifier for small families.'),
  ('RO Smart 10L', 'RO', 10999, 'RO purifier with filter change alert.'),
  ('UV Wall Mount', 'UV', 4999, 'Slim UV purifier for municipal water.'),
  ('UV Plus 8L', 'UV', 6499, 'UV purifier with 8 litre storage.'),
  ('RO+UV 9L', 'RO+UV', 11999, 'RO and UV protection with 9 litre tank.'),
  ('RO+UV+UF 12L', 'RO+UV', 14499, 'Three stage purification for hard water.'),
  ('Gravity 16L', 'Gravity', 1499, 'Works without electricity.'),
  ('Gravity 22L', 'Gravity', 2299, 'Large storage, no electricity needed.'),
  ('Commercial RO 25L', 'Commercial', 18999, 'For offices and shops.'),
];
const _images = [
  'https://res.cloudinary.com/reobriag/image/upload/v1798133956/pexels-helenalopes-27176108.jpg', // RO Compact 7L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135007/pexels-1434506-11066339.jpg', // RO Smart 10L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135007/pexels-fahadputhawala-31944365.jpg', // UV Wall Mount
  'https://res.cloudinary.com/reobriag/image/upload/v1798135011/pexels-rephile-bioscience-899721763-36847822.jpg', // UV Plus 8L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135030/pexels-rephile-water-40367341-7298558.jpg', // RO+UV 9L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135028/pexels-cicosvk-39317590.jpg', // RO+UV+UF 12L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135012/pexels-irwan-zahuri-259816440-16303981.jpg', // Gravity 16L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135024/pexels-ekaterina-bolovtsova-6766267.jpg', // Gravity 22L
  'https://res.cloudinary.com/reobriag/image/upload/v1798135011/pexels-boom-12644991.jpg', // Commercial RO 25L
];

final List<Product> sampleProducts = [
  for (var i = 0; i < _brands.length; i++)
    for (var j = 0; j < _models.length; j++)
      Product(
        name: '${_brands[i]} ${_models[j].$1}',
        category: _models[j].$2,
        price: _models[j].$3 + i * 350,
        description: _models[j].$4,
        imageUrl: _images[j],
      ),
];