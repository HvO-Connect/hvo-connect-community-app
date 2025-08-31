import 'dart:js' as js;

String getEnvVariable(String key, {String defaultValue = ''}) {
  try{
    final env = js.context['env'];
    return env[key];
  }catch (e){
    return defaultValue;
  }
}
