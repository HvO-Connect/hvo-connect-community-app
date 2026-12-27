import 'dart:js_interop';
import 'dart:js_interop_unsafe';

String getEnvVariable(String key, {String defaultValue = ''}) {
  try{
    final env = globalContext['env'];
    if (env == null) return defaultValue;
    final value = (env as JSObject)[key]?.dartify();
    return value is String ? value : defaultValue;
  }catch (e){
    return defaultValue;
  }
}
