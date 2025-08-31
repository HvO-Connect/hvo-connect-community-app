class ProtocolDisplayNameBuilder {
  String buildProtocolDisplayName(Map<String, dynamic> protocol) {
    final List<dynamic> nameFieldOfProtocol = protocol['protocolModel']['NameFieldOfProtocol'] as List<dynamic>? ?? [];
    final String templateName = protocol['protocolModel']['templateName'] as String? ?? 'null';

    if (nameFieldOfProtocol.isEmpty) {
      return templateName;
    }

    final String nameParts = nameFieldOfProtocol.join(' - ');
    return '$templateName $nameParts';
  }
}


/*
class ProtocolDisplayNameBuilder{
  String buildProtocolDisplayName(Map<String, dynamic> protocol, Map<String, dynamic> template) {
    final List<dynamic> nameFieldOfProtocol = template['templateModel']['NameFieldOfProtocol'] as List<dynamic>? ?? [];
    final String templateName = template['templateModel']['Name'] as String? ?? 'null';

    if (nameFieldOfProtocol.isEmpty) {
      return templateName;
    }

    final List<dynamic> schemaList = protocol['protocolModel']['Schema'] as List<dynamic>? ?? [];

    final Map<String, List<String>> fieldValues = {};

    for (final category in schemaList) {
      final elements = category['Elements'] as List<dynamic>? ?? [];
      for (final element in elements) {
        final fieldId = element['ID'] as String?;
        final valuesDynamic = element['Value'] as List<dynamic>;
        if (fieldId != null) {
          final values = valuesDynamic.map((e) => e.toString()).toList();
          fieldValues[fieldId] = values;
        }
      }
    }

    final List<String> nameParts = [];
    for (final fieldId in nameFieldOfProtocol) {
      if (fieldId is String) {
        final values = fieldValues[fieldId];
        if (values != null && values.isNotEmpty) {
          nameParts.add(values.join(', '));
        }
      }
    }

    if (nameParts.isEmpty) {
      return templateName;
    } else {
      return '$templateName - ${nameParts.join(' - ')}';
    }
  }
}
 */