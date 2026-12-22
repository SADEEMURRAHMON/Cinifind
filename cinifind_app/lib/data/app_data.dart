/// Curated, in-app selection lists — used instead of free-text fields
/// so people can't introduce spelling variants of the same city
/// ("chennai" vs "Chenai" vs "chennai ") that would silently break
/// search/filtering later.

const List<String> tamilNaduCities = [
  'Chennai',
  'Coimbatore',
  'Madurai',
  'Tiruchirappalli',
  'Salem',
  'Tirunelveli',
  'Erode',
  'Vellore',
  'Thoothukudi',
  'Dindigul',
  'Thanjavur',
  'Kanchipuram',
  'Tiruppur',
  'Nagercoil',
  'Karur',
];

/// Localities shown once a city is picked. Only Chennai has a curated
/// list for now, since that's the actual seed market — other cities
/// fall back to a free-text field rather than an empty/fake dropdown.
const Map<String, List<String>> localitiesByCity = {
  'Chennai': [
    'Perungalathur',
    'Tambaram',
    'Pallavaram',
    'Chromepet',
    'Adyar',
    'T Nagar',
    'Anna Nagar',
    'Velachery',
    'Porur',
    'OMR',
    'Guindy',
    'Egmore',
    'Mylapore',
    'Nungambakkam',
    'Ambattur',
  ],
};

const List<String> genderOptions = ['Male', 'Female', 'Other'];

/// Predefined skill tags shown as selectable chips, rather than free
/// text — keeps the data clean and filterable later, and matches the
/// "granular skill tags" feature from the blueprint.
const List<String> predefinedSkillTags = [
  'Tamil dialect',
  'Telugu dialect',
  'Stunts',
  'Classical dance',
  'Western dance',
  'Singing',
  'Martial arts',
  'Horse riding',
  'Swimming',
  'Comedy timing',
  'Method acting',
  'Improvisation',
  'Voice dubbing',
  'Mimicry',
  'Stage combat',
];

/// Common typo'd email domains — if someone types one of these, we
/// block submission and tell them what they probably meant, instead
/// of silently accepting a mistyped address they'll never receive
/// mail at.
const Map<String, String> commonEmailTypos = {
  'gmil.com': 'gmail.com',
  'gmial.com': 'gmail.com',
  'gmai.com': 'gmail.com',
  'gnail.com': 'gmail.com',
  'yaho.com': 'yahoo.com',
  'yahooo.com': 'yahoo.com',
  'outlok.com': 'outlook.com',
  'hotmial.com': 'hotmail.com',
  'hotmil.com': 'hotmail.com',
};

/// Proper email format check (not just "contains @"), plus a
/// friendly message when the domain looks like a common typo.
/// Returns null when the email is fine, or an error string to show.
String? validateEmail(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Enter your email';

  final emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');
  if (!emailPattern.hasMatch(trimmed)) {
    return 'Enter a valid email address';
  }

  final domain = trimmed.split('@').last.toLowerCase();
  if (commonEmailTypos.containsKey(domain)) {
    final suggestion = trimmed.replaceAll(domain, commonEmailTypos[domain]!);
    return 'Did you mean $suggestion?';
  }

  return null;
}
