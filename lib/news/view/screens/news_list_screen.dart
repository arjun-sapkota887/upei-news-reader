import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:a1_fakenews/news/state/news_controller.dart';
import 'package:a1_fakenews/news/view/screens/news_details_screen.dart';
import 'package:intl/intl.dart';


class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<NewsController>().loadNews();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NewsController>();
    final dateFormatter = DateFormat.yMMMd();


    return Scaffold(
      appBar: AppBar(
        title: const Text('FakeNews Reader'),
      ),
      body: Builder(
        builder: (context) {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.errorMessage != null) {
            return Center(
              child: Text(controller.errorMessage!),
            );
          }

          if (controller.items.isEmpty) {
            return const Center(
              child: Text('No news available.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: controller.items.length,
            itemBuilder: (context, index) {
              final item = controller.items[index];
              /*Card gives each story a separate “article preview” container
Image.network(...) loads the generated image from the fake data
errorBuilder prevents the app from looking broken if an image URL fails
FontWeight.bold for unread items makes read/unread status obvious
the icon on the right gives another visual read/unread signal
padding and spacing make it feel like a real list instead of raw text
              * */
              return GestureDetector(
                onTap: () {
                  controller.markAsRead(item);
/*GestureDetector
This listens for taps on the whole card.

controller.markAsRead(item);
This updates the controller’s list so the article becomes read on the main screen.

Navigator.push(...)
This opens a new screen on top of the current one.

NewsDetailsScreen(item: item.readVersion())
This passes a read-version of the article to the details page so what you open is already considered “read”.


the controller updates the app state
notifyListeners() causes the list screen to rebuild
the tapped article becomes visually different when you come back
* */
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewsDetailsScreen(item: item.readVersion()),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item.image,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                width: double.infinity,
                                color: Colors.grey.shade300,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                            color: item.isRead ? Colors.grey.shade700 : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'By ${item.author}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormatter.format(item.date),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              item.isRead ? Icons.check_circle : Icons.fiber_new,
                              color: item.isRead ? Colors.green : Colors.red,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );

            },
          );
        },
      ),
    );
  }
}
