Future<List<String>> fetchNews() async {

  await Future.delayed(const Duration(seconds: 2));

  return [
    "Tin 1",
    "Tin 2",
    "Tin 3",
  ];
}

Future<void> main() async {

  print("Bắt đầu tải tin...");

  final news = await fetchNews();

  print(news);
}