import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/features/auth/services/device_info_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:peeko/features/auth/services/auth_service.dart';

class APIService {
  // Auth //

  String? get authToken {
    final String? authToken = getIt<AuthService>().token;

    if (authToken == null) return null;

    return 'Bearer $authToken';
  }

  Future<Map> register(String username, String email, String password) async {
    Map body = {
      'username': username,
      'email': email,
      'password': password,
      'deviceInfo': await getIt<DeviceInfoService>().getAndroidDeviceInfo(),
    };

    http.Response response = await http.post(
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'user/register',
      ),
      body: jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  Future<Map> signin(String credential, String password) async {
    Map body = {
      'credential': credential,
      'password': password,
      'deviceInfo': await getIt<DeviceInfoService>().getAndroidDeviceInfo(),
    };

    http.Response response = await http.post(
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'user/signin',
      ),
      body: jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  Future<Map> activateAccount({required String activationCode, required String token}) async {
    Map body = {'activationCode': activationCode};

    http.Response response = await http.put(
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'user/activate',
      ),
      body: jsonEncode(body),
      headers: {'Authorization': token, 'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  // User //

  Future<Map> getUser(String username) async {
    http.Request request = http.Request(
      'Get',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'user/get/$username',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  // Video //

  Future<Map> getVideosData() async {
    http.Request request = http.Request(
      'GET',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'video/getVideos/20',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    }

    try {
      http.Response response = await http.Response.fromStream(await request.send());

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get videos data: ${e.toString()}');
    }
  }

  Future<Map> getSingleVideoData(String videoKey) async {
    http.Request request = http.Request(
      'GET',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'video/get/$videoKey',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    }

    http.Response response = await http.Response.fromStream(await request.send());

    bool success = jsonDecode(response.body)['success'];

    if (success) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Couldn't get the video data");
    }
  }

  Future<Map> uploadVideo(File videoFile) async {
    http.MultipartRequest request = http.MultipartRequest(
      'POST',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: '/video/upload',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    } else {
      throw Exception('No authorization token found');
    }

    request.files.add(
      await http.MultipartFile.fromPath(
        'videoFile',
        videoFile.path,
        contentType: MediaType('video', 'mp4'),
      ),
    );

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  Future<Map> deleteVideo(String videoKey) async {
    http.Request request = http.Request(
      'DELETE',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'video/delete/$videoKey',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    } else {
      throw Exception('No authorization token found');
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  // Comments & Likes //

  Future<Map> comment(String videoKey, String comment) async {
    http.Request request = http.Request(
      'POST',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'comment/post',
      ),
    );

    request.headers.addAll({'Content-Type': 'application/json'});
    request.body = jsonEncode({'videoKey': videoKey, 'comment': comment});

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    } else {
      throw Exception('No authorization token found');
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  Future<Map> deleteComment(String commentId) async {
    http.Request request = http.Request(
      'DELETE',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'comment/delete/$commentId',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    } else {
      throw Exception('No authorization token found');
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  Future<Map> getComments(String videoKey) async {
    http.Request request = http.Request(
      'GET',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'comment/getComments/$videoKey',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }

  Future<Map> toggleLike(String videoKey) async {
    http.Request request = http.Request(
      'PUT',
      Uri(
        scheme: 'https',
        host: 'api-peeko.onrender.com',
        path: 'feedback/toggle/$videoKey',
      ),
    );

    if (authToken != null) {
      request.headers.addAll({'Authorization': authToken!});
    } else {
      throw Exception('No authorization token found');
    }

    http.Response response = await http.Response.fromStream(await request.send());

    return jsonDecode(response.body);
  }
}
