import 'package:flutter/material.dart';                   // Flutter UI toolkit
import 'package:newapp/core/dummy_api_models/api_models.dart';           // Your data models (e.g., Post)
import 'package:newapp/features/dummy_API/post_details_screen.dart'; // Screen to show a single post
import 'package:newapp/features/dummy_API/post_from_screen.dart';    // Screen to create/edit a post (form)
import 'package:newapp/core/services/api_services.dart';       // API calls (getAllPosts, deletePost)

class PostsListScreen extends StatefulWidget {            // A screen whose UI can change (stateful)
  const PostsListScreen({super.key});                     // Const constructor + optional key

  @override
  State<PostsListScreen> createState() => _PostsListScreenState(); // Connects to its State
}

class _PostsListScreenState extends State<PostsListScreen> { // Holds mutable state & logic
  List<Post> posts = [];                                   // Current list of posts to show
  bool isLoading = true;                                   // Loading flag for spinner
  String? errorMessage;                                    // Holds error text if loading fails

  @override
  void initState() {                                       // First lifecycle method on create
    super.initState();
    loadPosts();                                           // Immediately fetch posts
  }

  Future<void> loadPosts() async {                         // Fetch posts from API
    try {
      setState(() {                                        // Show loading + clear old error
        isLoading = true;
        errorMessage = null;
      });

      final fetchedPosts = await ApiService.getAllPosts(); // Await API call (list<Post>)

      setState(() {                                        // Update UI with new data
        posts = fetchedPosts;
        isLoading = false;
      });
    } catch (e) {
      setState(() {                                        // Capture & display error state
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> deletePost(int postId) async {              // Delete one post by id
    try {
      showDialog(                                          // Show blocking progress dialog
        context: context,
        barrierDismissible: false,                         // User can't dismiss by tapping outside
        builder: (context) => const Center(
          child: CircularProgressIndicator(),             // Spinning loader
        ),
      );

      await ApiService.deletePost(postId);                 // Await delete API call

      setState(() {                                        // Remove post from local list
        posts.removeWhere((post) => post.id == postId);
      });

      Navigator.of(context).pop();                         // Close the progress dialog

      ScaffoldMessenger.of(context).showSnackBar(          // Success toast
        const SnackBar(content: Text('Post deleted successfully!')),
      );
    } catch (e) {
      Navigator.of(context).pop();                         // Close dialog if error happens
      ScaffoldMessenger.of(context).showSnackBar(          // Error toast
        SnackBar(content: Text('Error deleting post: $e')),
      );
    }
  }

  void _showDeleteConfirmation(Post post) {                // Ask user to confirm deletion
    showDialog(
      context: context,
      builder: (context) => AlertDialog(                   // Native confirm dialog
        title: const Text('Delete Post'),
        content: Text('Are you sure you want to delete "${post.title}"?'),
        actions: [
          TextButton(                                      // Cancel: just close dialog
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(                                      // Delete: close + call deletePost
            onPressed: () {
              Navigator.of(context).pop();
              deletePost(post.id!);                        // Non-null id expected
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {                     // Builds the visible UI
    return Scaffold(                                       // Page layout: app bar + body
      appBar: AppBar(
        title: const Text('Posts'),                        // Title text
        backgroundColor: Colors.blue,                      // Bar background color
        foregroundColor: Colors.white,                     // Icons/text color
        actions: [
          IconButton(                                      // Refresh button in app bar
            onPressed: loadPosts,                          // Re-fetch posts on tap
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),                                  // Body decided by state
    );
  }

  Widget _buildBody() {                                    // Decides what to show
    if (isLoading) {                                       // 1) Loading state
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {                            // 2) Error state
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(                                    // Error icon
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading posts',                       // Friendly message
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage!,                               // Actual error for debugging
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(                                // Retry button
              onPressed: loadPosts,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (posts.isEmpty) {                                   // 3) Empty state (no data)
      return const Center(
        child: Text('No posts available'),
      );
    }

    return RefreshIndicator(                               // 4) Success state: list + pull-to-refresh
      onRefresh: loadPosts,                                // Pull down triggers re-fetch
      child: ListView.builder(                             // Efficient scrolling list
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];                       // Current item
          return Card(                                     // Card around each list tile
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(                                 // Post title (bold + ellipsis)
                post.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(                              // Post body preview (3 lines)
                post.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: PopupMenuButton(                   // 3-dot menu for actions
                itemBuilder: (context) => [
                  const PopupMenuItem(                     // Edit menu item
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(                     // Delete menu item (red)
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {                // Handle selected menu action
                  if (value == 'edit') {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => PostFormScreen(post: post), // Go to edit form
                      ),
                    );
                    if (result == true) {                  // If form returns true, re-fetch list
                      loadPosts();
                    }
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(post);         // Ask before deleting
                  }
                },
              ),
              onTap: () {                                  // Tap row → open details screen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PostDetailScreen(post: post),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
