import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:news_c15/data/api_manager.dart';
import 'package:news_c15/data/model/article.dart';
import 'package:news_c15/domain/model/source.dart';
import 'package:news_c15/ui/utils/extensions/build_context_extensions.dart';
import 'package:news_c15/ui/widgets/error_view.dart';
import 'package:news_c15/ui/widgets/loading_view.dart';
import 'package:news_c15/ui/widgets/article_bottom_sheet.dart';

class NewsList extends StatefulWidget {
  final Source source;
  const NewsList({super.key, required this.source});

  @override
  State<NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<NewsList> {
  String query = "";

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: ApiManager.instance.loadArticles(widget.source.id ?? ""),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorView(message: snapshot.error.toString());
        } else if (snapshot.hasData) {
          var articles = snapshot.data!;

          final filtered = articles.where((a) {
            final title = a.title?.toLowerCase() ?? "";
            final author = a.author?.toLowerCase() ?? "";
            return title.contains(query.toLowerCase()) ||
                author.contains(query.toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    hintText: "Search",
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.grey[900],
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                    setState(() => query = value);
                  },
                ),
              ),

              Expanded(
                child: buildArticlesList(context, filtered),
              ),
            ],
          );
        } else {
          return const LoadingView();
        }
      },
    );
  }

  Widget buildArticlesList(BuildContext context, List<Article> articles) {
    if (articles.isEmpty) {
      return const Center(
        child: Text("No articles found"),
      );
    }

    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) =>
          buildArticleItem(context, articles[index]),
    );
  }

  Widget buildArticleItem(BuildContext context, Article article) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (context) => ArticleBottomSheet(article: article),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: context.secondaryColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl: article.urlToImage ?? "",
              placeholder: (_, __) => const LoadingView(),
              errorWidget: (_, __, ___) => const Icon(Icons.error),
              height: context.height * .25,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 8),
            Text(
              article.title ?? "",
              style: context.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    article.author ?? "",
                    style: context.textTheme.labelMedium,
                  ),
                ),
                Text(
                  article.publishedAt ?? "",
                  style: context.textTheme.labelMedium,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
