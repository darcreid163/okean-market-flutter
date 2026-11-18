// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_scope.dart';
import '../models/blog_post.dart';
import '../widgets/async_state.dart';

class BlogPostScreen extends StatefulWidget {
  const BlogPostScreen({required this.postId, super.key});
  final int postId;

  @override
  State<BlogPostScreen> createState() => _BlogPostScreenState();
}

class _BlogPostScreenState extends State<BlogPostScreen> {
  Future<BlogPostData>? future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= AppScope.of(context).discovery.post(widget.postId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Блог Океан.Маркет')),
    body: FutureBuilder<BlogPostData>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return ErrorState(
            message: snapshot.error?.toString() ?? 'Статья не найдена.',
            onRetry: () => setState(
              () => future = AppScope.of(context).discovery.post(widget.postId),
            ),
          );
        }
        final post = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 34),
          children: [
            if (post.image.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: post.image,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const ColoredBox(
                      color: Color(0xFFF0F3F7),
                      child: Icon(Icons.article_outlined, size: 64),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              post.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (post.author.isNotEmpty) Chip(label: Text(post.author)),
                if (post.date != null)
                  Chip(
                    label: Text(
                      '${post.date!.day.toString().padLeft(2, '0')}.'
                      '${post.date!.month.toString().padLeft(2, '0')}.'
                      '${post.date!.year}',
                    ),
                  ),
                ...post.categories
                    .take(3)
                    .map((item) => Chip(label: Text(item))),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              post.content.isEmpty ? post.excerpt : post.content,
              style: const TextStyle(fontSize: 16, height: 1.62),
            ),
            if (post.url.isNotEmpty) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () async {
                  final uri = Uri.tryParse(post.url);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Открыть статью на сайте'),
              ),
            ],
          ],
        );
      },
    ),
  );
}
