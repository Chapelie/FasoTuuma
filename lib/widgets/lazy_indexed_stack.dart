import 'package:flutter/material.dart';

/// IndexedStack qui ne construit un onglet qu'à la première visite,
/// puis le garde en mémoire (scroll, formulaires, etc.).
class LazyIndexedStack extends StatefulWidget {
  const LazyIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<LazyIndexedStack> {
  late List<bool> _visited;

  @override
  void initState() {
    super.initState();
    _visited = _initialVisited(widget.children.length, widget.index);
  }

  @override
  void didUpdateWidget(LazyIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.length != _visited.length) {
      final next = _initialVisited(widget.children.length, widget.index);
      for (var i = 0; i < _visited.length && i < next.length; i++) {
        if (_visited[i]) next[i] = true;
      }
      _visited = next;
    }
    if (!_visited[widget.index]) {
      setState(() => _visited[widget.index] = true);
    }
  }

  List<bool> _initialVisited(int length, int activeIndex) {
    return List.generate(length, (i) => i == activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      sizing: StackFit.expand,
      children: List.generate(widget.children.length, (i) {
        if (!_visited[i]) {
          return const SizedBox.shrink();
        }
        return widget.children[i];
      }),
    );
  }
}
