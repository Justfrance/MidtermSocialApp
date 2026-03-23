import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../data/mock_data.dart';

// Mark's Note: Eto yung Reels page ko. Parang TikTok style na vertical scroll.
class ReelsPage extends StatelessWidget {
  const ReelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // PageView.builder: Ginagamit ito para sa "Full Screen" vertical scrolling. 
      // bawat scroll, isang buong page (video) ang lumilipat.
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: reels.length,
        itemBuilder: (context, index) {
          return ReelPlayer(reel: reels[index]);
        },
      ),
    );
  }
}

class ReelPlayer extends StatefulWidget {
  final Map<String, dynamic> reel;
  const ReelPlayer({super.key, required this.reel});

  @override
  State<ReelPlayer> createState() => _ReelPlayerState();
}

class _ReelPlayerState extends State<ReelPlayer> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _hasError = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    setState(() {
      _hasError = false;
      _errorMessage = "";
    });
    
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.reel["videoUrl"]))
      ..initialize().then((_) {
        setState(() {
          _initialized = true;
          _controller.setLooping(true);
          _controller.play();
        });
      }).catchError((error) {
        setState(() {
          _hasError = true;
          _errorMessage = error.toString();
        });
      });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _controller.dispose(); // Mark's Note: Importante ito para hindi bumagal yung phone (Memory Leak) kapag umalis sa page.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_hasError)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 50),
                const SizedBox(height: 16),
                const Text(
                  "Video failed to load",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _initializeVideo,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Tap to Retry"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          )
        else if (_initialized)
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.value.isPlaying ? _controller.pause() : _controller.play();
                  });
                },
                child: VideoPlayer(_controller),
              ),
              // Video Progress Bar
              Positioned(
                bottom: 100,
                left: 10,
                right: 10,
                child: ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (context, value, child) {
                    return Column(
                      children: [
                        Slider(
                          value: value.position.inSeconds.toDouble(),
                          min: 0,
                          max: value.duration.inSeconds.toDouble(),
                          onChanged: (newValue) {
                            _controller.seekTo(Duration(seconds: newValue.toInt()));
                          },
                          activeColor: Colors.white,
                          inactiveColor: Colors.white30,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(value.position),
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              Text(
                                _formatDuration(value.duration),
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Play/Pause and Seek Controls
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Back 10 seconds
                    IconButton(
                      onPressed: () {
                        final newPosition = _controller.value.position - const Duration(seconds: 10);
                        _controller.seekTo(newPosition > Duration.zero ? newPosition : Duration.zero);
                      },
                      icon: const Icon(Icons.replay_10, color: Colors.white, size: 35),
                    ),
                    const SizedBox(width: 20),
                    // Play/Pause
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _controller.value.isPlaying ? _controller.pause() : _controller.play();
                        });
                      },
                      icon: Icon(
                        _controller.value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Forward 10 seconds
                    IconButton(
                      onPressed: () {
                        final newPosition = _controller.value.position + const Duration(seconds: 10);
                        _controller.seekTo(
                          newPosition < _controller.value.duration ? newPosition : _controller.value.duration,
                        );
                      },
                      icon: const Icon(Icons.forward_10, color: Colors.white, size: 35),
                    ),
                  ],
                ),
              ),
            ],
          )
        else
          const Center(child: CircularProgressIndicator(color: Colors.white)),
        
        // Mark's Note: Eto yung overlay (Username at Caption) sa ibabaw ng video.
        Positioned(
          bottom: 20,
          left: 15,
          right: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 18, backgroundImage: NetworkImage(widget.reel["avatarUrl"])),
                  const SizedBox(width: 10),
                  Text(widget.reel["username"], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              Text(widget.reel["caption"], style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),

        // Side Actions (Likes, Comments, Share)
        Positioned(
          right: 15,
          bottom: 60,
          child: Column(
            children: [
              ReelActionIcon(icon: Icons.favorite, label: widget.reel["likes"]),
              const SizedBox(height: 20),
              ReelActionIcon(icon: Icons.chat_bubble, label: widget.reel["comments"]),
              const SizedBox(height: 20),
              const ReelActionIcon(icon: Icons.share, label: "Share"),
            ],
          ),
        ),
      ],
    );
  }
}

class ReelActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  const ReelActionIcon({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
