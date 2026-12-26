/// Pago na entrega; o app não cobra. O `name` é o valor gravado na API.
enum PaymentType {
  cash('Dinheiro'),
  card('Cartão'),
  pix('Pix');

  const PaymentType(this.label);

  final String label;
}
