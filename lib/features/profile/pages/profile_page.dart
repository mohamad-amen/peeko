import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:peeko/features/profile/provider/profile_provider.dart';
import 'package:peeko/features/profile/widgets/profile_video_item.dart';
import 'package:peeko/features/videos/models/video_model.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.username});

  final String username;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileProvider provider;

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).fetchUserData(widget.username);
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<ProfileProvider>(context);

    if (provider.user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    List<VideoModel> videosList = provider.user!.videos;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        provider.user = null;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Icon(Icons.account_circle_rounded, size: 100),
                  Text(
                    provider.user!.username,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "since ${DateFormat('d MMM yyyy').format(provider.user!.createdAt)}",
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [Text('videos'), Text(provider.user!.videosCount.toString())],
                      ),
                      Column(
                        children: [Text('views'), Text(provider.user!.viewsCount.toString())],
                      ),
                      Column(
                        children: [Text('likes'), Text(provider.user!.likesCount.toString())],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 20)),
            SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return ProfileVideoItem(videosList: videosList, videoIndex: index);
                },
                childCount: videosList.length,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 10 / 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
