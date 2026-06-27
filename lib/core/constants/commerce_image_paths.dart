/// Chemins des vignettes locales des commerces (assets).
abstract final class CommerceImagePaths {
  CommerceImagePaths._();

  static const _base = 'assets/images/commerces';

  static const artisanByName = <String, String>{
    'Garage Abdou': '$_base/artisan_01.png',
    'Atelier Couture Fatim': '$_base/artisan_02.png',
    'Salon Coiffure Elite': '$_base/artisan_03.png',
    'Électricité Pro': '$_base/artisan_04.png',
    'Plomberie Saïdou': '$_base/artisan_05.png',
    'Soudure Issa': '$_base/artisan_06.png',
    'Mécanique Express': '$_base/artisan_07.png',
    'Coiffure Star': '$_base/artisan_08.png',
    'Électricité Faso': '$_base/artisan_09.png',
    'Couture Aminata': '$_base/artisan_10.png',
    'Garage Central': '$_base/artisan_11.png',
    'Plomberie Rapide BF': '$_base/artisan_12.png',
  };

  static const businessByName = <String, String>{
    'Garage Abdou': '$_base/artisan_01.png',
    'Soudure Moderne': '$_base/business_soudeur.png',
    'Mécanique Express Cissin': '$_base/artisan_07.png',
    'Auto Abdou Pièces': '$_base/business_mecanique.png',
    'Garage Moto Plus': '$_base/artisan_01.png',
    'Atelier Soudure Tampouy': '$_base/business_soudeur.png',
    'Carrosserie Abdou': '$_base/business_mecanique.png',
    'Vidange Rapide BF': '$_base/artisan_01.png',
    'Pneus & Service': '$_base/business_mecanique.png',
    'Dépanage 24h Abdou': '$_base/artisan_01.png',
    'Clim Auto Pro': '$_base/business_mecanique.png',
    'Batteries & Électricité Auto': '$_base/artisan_09.png',
  };

  static String artisan(String name) => artisanByName[name] ?? '';

  static String business(String name) =>
      businessByName[name] ?? artisan(name);
}
