import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:newapp/core/dummy_api_models/api_models.dart';


class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration timeoutDuration = Duration(seconds: 10);

  static const Map<String, String> headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  static Future<List<Post>> getAllPosts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/posts'),
            headers: headers,
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Post.fromJson(json)).toList();
      } else {
        throw HttpException('Failed to fetch posts. Status: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on FormatException {
      throw const FormatException('Invalid response format');
    } catch (e) {
      throw Exception('Error fetching posts: $e');
    }
  }

  // GET: Fetch single post by ID
  static Future<Post> getPostById(int id) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/posts/$id'),
            headers: headers,
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Post not found');
      } else {
        throw HttpException('Failed to fetch post. Status: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on FormatException {
      throw const FormatException('Invalid response format');
    } catch (e) {
      throw Exception('Error fetching post: $e');
    }
  }

  // POST: Create new post
  static Future<Post> createPost(Post post) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/posts'),
            headers: headers,
            body: json.encode(post.toJson()),
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 201) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to create post. Status: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on FormatException {
      throw const FormatException('Invalid response format');
    } catch (e) {
      throw Exception('Error creating post: $e');
    }
  }

  // PUT: Update existing post
  static Future<Post> updatePost(Post post) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/posts/${post.id}'),
            headers: headers,
            body: json.encode(post.toJson()),
          )
          .timeout(timeoutDuration);

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw HttpException('Failed to update post. Status: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } on FormatException {
      throw const FormatException('Invalid response format');
    } catch (e) {
      throw Exception('Error updating post: $e');
    }
  }

  // DELETE: Delete post
  static Future<void> deletePost(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/posts/$id'),
            headers: headers,
          )
          .timeout(timeoutDuration);

      if (response.statusCode != 200) {
        throw HttpException('Failed to delete post. Status: ${response.statusCode}');
      }
    } on SocketException {
      throw const SocketException('No internet connection');
    } catch (e) {
      throw Exception('Error deleting post: $e');
    }
  }
}