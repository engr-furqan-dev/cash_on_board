class CurrencyUtils {
  static final Map<String, Map<String, String>> countryCodeMap = {
    '+92': {'country': 'Pakistan', 'currency': 'PKR'},
    '+880': {'country': 'Bangladesh', 'currency': 'BDT'},
    '+91': {'country': 'India', 'currency': 'INR'},
    '+1': {'country': 'United States', 'currency': 'USD'},
    '+44': {'country': 'United Kingdom', 'currency': 'GBP'},
    '+977': {'country': 'Nepal', 'currency': 'NPR'},
    '+94': {'country': 'Sri Lanka', 'currency': 'LKR'},
    '+93': {'country': 'Afghanistan', 'currency': 'AFN'},
    '+975': {'country': 'Bhutan', 'currency': 'BTN'},
    '+960': {'country': 'Maldives', 'currency': 'MVR'},
    '+86': {'country': 'China', 'currency': 'CNY'},
    '+81': {'country': 'Japan', 'currency': 'JPY'},
    '+82': {'country': 'South Korea', 'currency': 'KRW'},
    '+62': {'country': 'Indonesia', 'currency': 'IDR'},
    '+60': {'country': 'Malaysia', 'currency': 'MYR'},
    '+63': {'country': 'Philippines', 'currency': 'PHP'},
    '+66': {'country': 'Thailand', 'currency': 'THB'},
    '+84': {'country': 'Vietnam', 'currency': 'VND'},
    '+65': {'country': 'Singapore', 'currency': 'SGD'},
    '+971': {'country': 'United Arab Emirates', 'currency': 'AED'},
    '+966': {'country': 'Saudi Arabia', 'currency': 'SAR'},
    '+974': {'country': 'Qatar', 'currency': 'QAR'},
    '+965': {'country': 'Kuwait', 'currency': 'KWD'},
    '+973': {'country': 'Bahrain', 'currency': 'BHD'},
    '+968': {'country': 'Oman', 'currency': 'OMR'},
    '+98': {'country': 'Iran', 'currency': 'IRR'},
    '+964': {'country': 'Iraq', 'currency': 'IQD'},
    '+962': {'country': 'Jordan', 'currency': 'JOD'},
    '+963': {'country': 'Syria', 'currency': 'SYP'},
    '+994': {'country': 'Azerbaijan', 'currency': 'AZN'},
    '+374': {'country': 'Armenia', 'currency': 'AMD'},
    '+995': {'country': 'Georgia', 'currency': 'GEL'},
    '+61': {'country': 'Australia', 'currency': 'AUD'},
    '+64': {'country': 'New Zealand', 'currency': 'NZD'},
    '+1': {'country': 'Canada', 'currency': 'CAD'}, // Note: +1 is shared by US and Canada
    '+52': {'country': 'Mexico', 'currency': 'MXN'},
    '+55': {'country': 'Brazil', 'currency': 'BRL'},
    '+54': {'country': 'Argentina', 'currency': 'ARS'},
    '+56': {'country': 'Chile', 'currency': 'CLP'},
    '+57': {'country': 'Colombia', 'currency': 'COP'},
    '+51': {'country': 'Peru', 'currency': 'PEN'},
    '+58': {'country': 'Venezuela', 'currency': 'VES'},
    '+53': {'country': 'Cuba', 'currency': 'CUP'},
    '+1': {'country': 'Puerto Rico', 'currency': 'USD'}, // Shared +1
    '+809': {'country': 'Dominican Republic', 'currency': 'DOP'},
    '+509': {'country': 'Haiti', 'currency': 'HTG'},
    '+876': {'country': 'Jamaica', 'currency': 'JMD'},
    '+39': {'country': 'Italy', 'currency': 'EUR'},
    '+33': {'country': 'France', 'currency': 'EUR'},
    '+49': {'country': 'Germany', 'currency': 'EUR'},
    '+34': {'country': 'Spain', 'currency': 'EUR'},
    '+351': {'country': 'Portugal', 'currency': 'EUR'},
    '+31': {'country': 'Netherlands', 'currency': 'EUR'},
    '+32': {'country': 'Belgium', 'currency': 'EUR'},
    '+46': {'country': 'Sweden', 'currency': 'SEK'},
    '+47': {'country': 'Norway', 'currency': 'NOK'},
    '+45': {'country': 'Denmark', 'currency': 'DKK'},
    '+358': {'country': 'Finland', 'currency': 'EUR'},
    '+354': {'country': 'Iceland', 'currency': 'ISK'},
    '+41': {'country': 'Switzerland', 'currency': 'CHF'},
    '+43': {'country': 'Austria', 'currency': 'EUR'},
    '+353': {'country': 'Ireland', 'currency': 'EUR'},
    '+30': {'country': 'Greece', 'currency': 'EUR'},
    '+48': {'country': 'Poland', 'currency': 'PLN'},
    '+420': {'country': 'Czech Republic', 'currency': 'CZK'},
    '+36': {'country': 'Hungary', 'currency': 'HUF'},
    '+40': {'country': 'Romania', 'currency': 'RON'},
    '+359': {'country': 'Bulgaria', 'currency': 'BGN'},
    '+421': {'country': 'Slovakia', 'currency': 'EUR'},
    '+385': {'country': 'Croatia', 'currency': 'HRK'},
    '+381': {'country': 'Serbia', 'currency': 'RSD'},
  };

  static String getCountryFromCode(String countryCode) {
    return countryCodeMap[countryCode]?['country'] ?? 'Pakistan';
  }

  static String getCurrencyForCountry(String countryCode) {
    return countryCodeMap[countryCode]?['currency'] ?? 'PKR';
  }

  static String formatCurrency(double amount, String currency) {
    return '$currency ${amount.toStringAsFixed(2)}';
  }
}