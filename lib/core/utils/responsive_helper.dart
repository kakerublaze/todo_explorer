double getMaxWidth(double width) {
  if (width < 600) return double.infinity;
  if (width < 900) return 600;
  return 800;
}
