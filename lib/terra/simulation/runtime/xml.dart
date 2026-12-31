// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// Navigation and serialization of Terra Vitae's XML tables and embedded
/// character records. Cursor state is local to the individual record.
class XmlRecord {
  List<xml.XmlElement> _elements = const [];
  final _parents = <(List<xml.XmlElement>, int)>[];
  int _current = -1;
  int _child = -1;
  String? _source;

  xml.XmlElement get _element => _elements[_current];

  void setDoc(String text) {
    final doc = xml.XmlDocument.parse(text);
    _source = text;
    _elements = [doc.rootElement];
    _parents.clear();
    _current = _child = -1;
  }

  bool findElem([String? tag]) {
    for (int i = _current + 1; i < _elements.length; i++) {
      if (tag == null || tag.isEmpty || _elements[i].name.local == tag) {
        _current = i;
        _child = -1;
        return true;
      }
    }
    return false;
  }

  bool intoElem() {
    if (_pending != null) {
      _openPending();
      return true;
    }
    if (_current < 0) return false;
    _parents.add((_elements, _current));
    _elements = _element.childElements.toList(growable: false);
    _current = _child;
    _child = -1;
    return true;
  }

  bool outOfElem() {
    if (_open.isNotEmpty) {
      _closeElement();
      return true;
    }
    if (_parents.isEmpty) return false;
    _child = _current;
    final parent = _parents.removeLast();
    _elements = parent.$1;
    _current = parent.$2;
    return true;
  }

  // CMarkup returns data for a leaf only. In particular a weapon can
  // be a name or a nested record specifying the clip and quantity.
  String _data(xml.XmlElement element) =>
      element.childElements.isEmpty ? element.innerText : '';
  String getData() => _data(_element);
  String getTagName() => _element.name.local;
  String getAttrib(String key) => _element.getAttribute(key) ?? '';
  String getSubDoc() => _element.toXmlString();

  bool findChildElem([String? tag]) {
    var index = -1;
    for (final child in _element.childElements) {
      if (++index <= _child) continue;
      if (tag == null || tag.isEmpty || child.name.local == tag) {
        _child = index;
        return true;
      }
    }
    return false;
  }

  xml.XmlElement get _selectedChild => _element.childElements.elementAt(_child);
  String getChildData() => _data(_selectedChild);
  String getChildTagName() => _selectedChild.name.local;

  // Serialize directly into the compact format used by the 40705 writer.
  // Empty fields must use a self-closing tag with no extra space.
  final _out = StringBuffer();
  final _open = <String>[];
  String? _pending;

  void _finishPending() {
    if (_pending != null) {
      _out.write('/>');
      _pending = null;
    }
  }

  void addElem(String tag, [Object? value, int flags = 0]) {
    _finishPending();
    _out.write('<$tag');
    final text = value?.toString() ?? '';
    if (text.isEmpty) {
      _pending = tag;
    } else {
      final escaped = text
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;');
      _out.write('>$escaped</$tag>');
    }
  }

  void _openPending() {
    _open.add(_pending!);
    _out.write('>');
    _pending = null;
  }

  void _closeElement() {
    _finishPending();
    _out.write('</${_open.removeLast()}>');
  }

  void addSubDoc(String text) {
    _finishPending();
    _out.write(text);
  }

  void addChildSubDoc(String text) {
    _openPending();
    _out.write(text);
    _closeElement();
  }

  String getDoc() {
    if (_out.isEmpty && _source != null) return _source!;
    _finishPending();
    while (_open.isNotEmpty) {
      _closeElement();
    }
    return _out.toString();
  }
}
