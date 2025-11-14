using System.Globalization;

namespace WheelyDare.Converters
{
    public class BoolToOpacityConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (value is bool isSelected)
            {
                if (parameter is string paramString)
                {
                    var values = paramString.Split('|');
                    if (values.Length == 2)
                    {
                        if (double.TryParse(values[0], NumberStyles.Number, CultureInfo.InvariantCulture, out var trueValue) &&
                            double.TryParse(values[1], NumberStyles.Number, CultureInfo.InvariantCulture, out var falseValue))
                        {
                            return isSelected ? trueValue : falseValue;
                        }
                    }
                }

                // Valeurs par défaut si le paramètre n'est pas correctement formaté
                return isSelected ? 1.0 : 0.6;
            }

            return 1.0; // Valeur par défaut si la valeur d'entrée n'est pas un booléen
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}