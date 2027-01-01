enum PanelSize {
  normal(100),
  medium(150),
  large(200),
  extraLarge(250),
  fit(null);

  const PanelSize(this.percent);
  final int? percent;
  String get label => percent == null ? 'Fit to Window' : '$percent%';
  PanelSize get next => values[(index + 1) % values.length];
}
