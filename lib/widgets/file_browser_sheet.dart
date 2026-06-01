import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/connection_provider.dart';

class FileBrowserSheet extends ConsumerStatefulWidget {
  final Function(String path) onFileSelected;

  const FileBrowserSheet({super.key, required this.onFileSelected});

  @override
  ConsumerState<FileBrowserSheet> createState() => _FileBrowserSheetState();
}

class _FileBrowserSheetState extends ConsumerState<FileBrowserSheet> {
  String _currentPath = '.';
  List<Map<String, dynamic>> _entries = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDirectory(_currentPath);
  }

  Future<void> _loadDirectory(String path) async {
    setState(() => _loading = true);
    final conn = ref.read(connectionProvider.notifier);
    if (conn.apiService == null) return;

    try {
      final entries = await conn.apiService!.listFiles(path);
      setState(() {
        _currentPath = path;
        _entries = entries;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to browse: $e')),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: () {
                    if (_currentPath != '.') {
                      final parent = _currentPath.contains('/')
                          ? _currentPath.substring(
                              0, _currentPath.lastIndexOf('/'))
                          : '.';
                      _loadDirectory(parent);
                    }
                  },
                ),
                Expanded(
                  child: Text(
                    _currentPath,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (context, index) {
                      final entry = _entries[index];
                      final name = entry['name'] as String;
                      final isDir = entry['is_dir'] as bool? ?? false;

                      return ListTile(
                        leading: Icon(
                          isDir ? Icons.folder : Icons.insert_drive_file,
                          color: isDir ? Colors.amber : Colors.grey,
                        ),
                        title: Text(name),
                        onTap: () {
                          if (isDir) {
                            final newPath = _currentPath == '.'
                                ? name
                                : '$_currentPath/$name';
                            _loadDirectory(newPath);
                          } else {
                            final filePath = _currentPath == '.'
                                ? name
                                : '$_currentPath/$name';
                            widget.onFileSelected(filePath);
                            Navigator.pop(context);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
