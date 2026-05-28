import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';

Future<void> showTaskProofSheet(
  BuildContext context, {
  required String userId,
  required String taskId,
  required String taskTitle,
  required String taskDescription,
  String? existingProofUrl,
  required void Function(String proofUrl) onProofUploaded,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TaskProofSheet(
      userId: userId,
      taskId: taskId,
      taskTitle: taskTitle,
      existingProofUrl: existingProofUrl,
      onProofUploaded: onProofUploaded,
    ),
  );
}

class _TaskProofSheet extends StatefulWidget {
  final String userId;
  final String taskId;
  final String taskTitle;
  final String? existingProofUrl;
  final void Function(String proofUrl) onProofUploaded;

  const _TaskProofSheet({
    required this.userId,
    required this.taskId,
    required this.taskTitle,
    required this.existingProofUrl,
    required this.onProofUploaded,
  });

  @override
  State<_TaskProofSheet> createState() => _TaskProofSheetState();
}

class _TaskProofSheetState extends State<_TaskProofSheet> {
  final _picker = ImagePicker();
  XFile? _picked;
  bool _isVideo = false;
  bool _uploading = false;
  double _uploadProgress = 0;
  VideoPlayerController? _videoController;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source, {bool video = false}) async {
    final file = video
        ? await _picker.pickVideo(
            source: source, maxDuration: const Duration(minutes: 2))
        : await _picker.pickImage(
            source: source,
            imageQuality: 35,
            maxWidth: 800,
            maxHeight: 800,
          );
    if (file == null) return;

    _videoController?.dispose();
    _videoController = null;

    setState(() {
      _picked = file;
      _isVideo = video;
    });

    if (video) {
      final ctrl = VideoPlayerController.file(File(file.path));
      await ctrl.initialize();
      if (mounted) {
        setState(() => _videoController = ctrl);
        ctrl.setLooping(true);
        ctrl.play();
      }
    }
  }

  Future<void> _upload() async {
    if (_picked == null) return;

    setState(() {
      _uploading = true;
      _uploadProgress = 0;
    });

    try {
      setState(() => _uploadProgress = 0.3);
      final bytes = await File(_picked!.path).readAsBytes();
      setState(() => _uploadProgress = 0.7);
      final base64String = base64Encode(bytes);
      setState(() => _uploadProgress = 0.9);

      final db = FirebaseFirestore.instance;

      await db
          .collection('task_proofs')
          .doc('${widget.userId}_${widget.taskId}')
          .set({
        'userId': widget.userId,
        'taskId': widget.taskId,
        'imageBase64': base64String,
        'uploadedAt': FieldValue.serverTimestamp(),
      });

      await db
          .collection('users')
          .doc(widget.userId)
          .collection('eco_tasks')
          .doc(widget.taskId)
          .update({'proofUrl': 'proof_stored'});

      setState(() => _uploadProgress = 1.0);

      widget.onProofUploaded('proof_stored');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _uploading = false);
        final msg = e.toString().contains('exceeds')
            ? 'Image too large. Try a smaller photo.'
            : 'Failed to save proof: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Widget _buildPreview() {
    if (_picked == null) {
      if (widget.existingProofUrl == 'proof_stored') {
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('task_proofs')
              .doc('${widget.userId}_${widget.taskId}')
              .get(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            try {
              final b64 = (snap.data!.data()
                  as Map<String, dynamic>)['imageBase64'] as String;
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(b64),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            } catch (_) {
              return _noPreview();
            }
          },
        );
      }
      return _noPreview();
    }

    if (_isVideo &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(_picked!.path),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _noPreview() {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 36, color: Colors.grey.shade400),
            const SizedBox(height: 6),
            Text('No proof uploaded yet',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasExisting = widget.existingProofUrl != null && _picked == null;
    final readyToUpload = _picked != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.camera_alt_outlined,
                    color: Colors.green.shade600, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Task Proof',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(widget.taskTitle,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (hasExisting)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle,
                          size: 13, color: Colors.green.shade600),
                      const SizedBox(width: 4),
                      Text('Uploaded',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreview(),
          const SizedBox(height: 16),
          if (_uploading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _uploadProgress,
                minHeight: 6,
                backgroundColor: Colors.green.shade100,
                valueColor:
                    AlwaysStoppedAnimation<Color>(Colors.green.shade600),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Uploading… ${(_uploadProgress * 100).round()}%',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _SourceButton(
                    icon: Icons.camera_alt,
                    label: 'Take Photo',
                    onTap: () => _pick(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SourceButton(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    onTap: () => _pick(ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SourceButton(
                    icon: Icons.videocam,
                    label: 'Video',
                    onTap: () => _pick(ImageSource.camera, video: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: readyToUpload ? _upload : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  readyToUpload
                      ? 'Submit Proof'
                      : hasExisting
                          ? 'Replace Proof'
                          : 'Select Media First',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: Colors.green.shade600),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}
