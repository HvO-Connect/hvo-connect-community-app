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


