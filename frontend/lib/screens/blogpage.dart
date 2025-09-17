import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class BlogPage extends StatefulWidget {
  @override
  _BlogPageState createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  List<File> _images = [];
  List<DocumentSnapshot> searchResults = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() async {
    String search = _searchController.text.toLowerCase();
    if (search.isNotEmpty) {
      final snapshot = await FirebaseFirestore.instance.collection('blogs').get();
      setState(() {
        searchResults = snapshot.docs.where((doc) {
          final data = doc.data() as  Map<String, dynamic>;
          final title = data['title']?.toLowerCase() ?? '';
          return title.contains(search);
        }).toList();
      });
    } else {
      setState(() {
        searchResults = [];
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _images.add(File(picked.path));
      });
    }
  }

  Future<void> _postBlog() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      List<String> imageUrls = [];
      for (File image in _images) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('blog_images')
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
        await ref.putFile(image);
        String imageUrl = await ref.getDownloadURL();
        imageUrls.add(imageUrl);
      }

      await FirebaseFirestore.instance.collection('blogs').add({
        'title': _titleController.text,
        'description': _descController.text,
        'imageUrls': imageUrls,
        'timestamp': FieldValue.serverTimestamp(),
        'likes': [],
        'authorId': FirebaseAuth.instance.currentUser?.uid,
      });

      _titleController.clear();
      _descController.clear();
      setState(() {
        _images.clear();
      });

      _onSearchChanged();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Success', style: TextStyle(color: Colors.blue.shade900)),
          content: Text('Blog posted successfully!', style: TextStyle(color: Colors.blue.shade900)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Done', style: TextStyle(color: Colors.blue.shade900)),
            ),
          ],
        ),
      );
    } catch (e) {
      print('Error posting blog: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBlogDetail(DocumentSnapshot blog) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BlogDetailPage(blog: blog)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: Text('Travel Blogs', style: TextStyle(color: Colors.white)),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search blogs...',
                fillColor: Colors.white,
                filled: true,
                prefixIcon: Icon(Icons.search, color: Colors.blue.shade900),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.blue.shade900),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: TextStyle(color: Colors.blue.shade900),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: TextStyle(color: Colors.blue.shade900),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: _images
                    .asMap()
                    .entries
                    .map((entry) => Stack(
                          children: [
                            Image.file(
                              entry.value,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _images.removeAt(entry.key);
                                  });
                                },
                                child: Container(
                                  color: Colors.white,
                                  child: Icon(Icons.close, color: Colors.red),
                                ),
                              ),
                            ),
                          ],
                        ))
                    .toList(),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade900,
                    ),
                    onPressed: _pickImage,
                    child: Text('Pick Image', style: TextStyle(color: Colors.white)),
                  ),
                  SizedBox(width: 10),
                  _isLoading
                      ? CircularProgressIndicator(color: Colors.blue.shade900)
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade900,
                          ),
                          onPressed: _postBlog,
                          child: Text('Post Blog', style: TextStyle(color: Colors.white)),
                        ),
                ],
              ),
              SizedBox(height: 20),
              Divider(color: Colors.blue.shade900),
              SizedBox(height: 10),
              Text('Search Results', style: TextStyle(color: Colors.blue.shade900, fontSize: 16)),
              SizedBox(height: 10),
              searchResults.isNotEmpty
                  ? ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final blog = searchResults[index];
                        final data = blog.data() as Map<String, dynamic>;
                        return Card(
                          color: Colors.blue.shade50,
                          child: ListTile(
                            title: Text(data['title'] ?? '', style: TextStyle(color: Colors.blue.shade900)),
                            onTap: () => _openBlogDetail(blog),
                          ),
                        );
                      },
                    )
                  : Text('No blogs to display.', style: TextStyle(color: Colors.blue.shade900)),
            ],
          ),
        ),
      ),
    );
  }
}

class BlogDetailPage extends StatefulWidget {
  final DocumentSnapshot blog;

  BlogDetailPage({required this.blog});

  @override
  _BlogDetailPageState createState() => _BlogDetailPageState();
}

class _BlogDetailPageState extends State<BlogDetailPage> {
  List<dynamic> likes = [];
  String? userId;
  late CollectionReference commentsRef;
  late Future<Map<String, dynamic>> userDataFuture;

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser?.uid;
    likes = List.from(widget.blog['likes'] ?? []);
    commentsRef = widget.blog.reference.collection('comments');
    if (userId != null) {
      userDataFuture = _fetchUserData(userId!);
    }
  }

  Future<Map<String, dynamic>> _fetchUserData(String userId) async {
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    return userDoc.data() ?? {};
  }

  Future<void> _likeBlog() async {
    if (userId == null) return;

    final blogRef = widget.blog.reference;
    final updatedLikes = List<String>.from(likes);

    if (!updatedLikes.contains(userId)) {
      updatedLikes.add(userId!);
    } else {
      updatedLikes.remove(userId!);
    }

    await blogRef.update({'likes': updatedLikes});
    setState(() {
      likes = updatedLikes;
    });
  }

  Future<void> _commentBlog(BuildContext context) async {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Add Comment', style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: commentController,
            decoration: InputDecoration(
              hintText: "Write your comment...",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (commentController.text.isNotEmpty && userId != null) {
                  final commentData = {
                    'comment': commentController.text,
                    'userId': userId,
                    'timestamp': FieldValue.serverTimestamp(),
                  };
                  await commentsRef.add(commentData);
                  Navigator.of(context).pop();
                  setState(() {});
                }
              },
              child: Text('Submit'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _shareBlog(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Share feature is not yet implemented")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.blog.data() as Map<String, dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: Text(data['title'] ?? '', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data['description'] ?? '',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),
              if (data['imageUrls'] != null)
                FutureBuilder<Map<String, dynamic>>(
                  future: userDataFuture,
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (userSnapshot.hasError) {
                      return Center(child: Text("Error fetching user data"));
                    }

                    final userData = userSnapshot.data ?? {};

                    return Column(
                      children: [
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10.0,
                            mainAxisSpacing: 10.0,
                            childAspectRatio: 1,
                          ),
                          itemCount: (data['imageUrls'] as List).length,
                          itemBuilder: (context, index) {
                            final imageUrl = data['imageUrls'][index];
                            return GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => Dialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(15),
                                      child: Image.network(imageUrl),
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _likeBlog,
                              icon: Icon(
                                likes.contains(userId)
                                    ? Icons.thumb_up
                                    : Icons.thumb_up_alt_outlined,
                                color: likes.contains(userId)
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                              label: Text('${likes.length} Likes'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: likes.contains(userId)
                                    ? Colors.blue.shade50
                                    : Colors.grey.shade100,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _commentBlog(context),
                              child: Text('Comment'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade100,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _shareBlog(context),
                              child: Text('Share'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade100,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        StreamBuilder<QuerySnapshot>(
                          stream: commentsRef.orderBy('timestamp', descending: true).snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return Center(child: CircularProgressIndicator());
                            }

                            final comments = snapshot.data!.docs;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Comments (${comments.length})',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                ...comments.map((doc) {
                                  final commentData = doc.data() as Map<String, dynamic>;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                                    child: ListTile(
                                      tileColor: Colors.grey[100],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      title: Text(commentData['comment'] ?? ''),
                                      subtitle: Text('User: ${userData['firstName'] ?? 'Unknown'} ${userData['lastName'] ?? 'Unknown'}'),
                                    ),
                                  );
                                }).toList(),
                              ],
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}