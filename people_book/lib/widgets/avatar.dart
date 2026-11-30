import 'package:flutter/material.dart';

class Avatar extends StatelessWidget {
  const Avatar(this.url, {super.key, this.size = 44});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (context, error, stack) => Container(
          width: size,
          height: size,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(Icons.person, size: size * 0.6),
        ),
      ),
    );
  }
}
