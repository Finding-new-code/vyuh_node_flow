import 'package:flutter/material.dart';
import 'package:vyuh_node_flow/vyuh_node_flow.dart';

import '../../shared/ui_widgets.dart';

class ConnectionColorsExample extends StatefulWidget {
  const ConnectionColorsExample({super.key});

  @override
  State<ConnectionColorsExample> createState() =>
      _ConnectionColorsExampleState();
}

class _ConnectionColorsExampleState extends State<ConnectionColorsExample> {
  late final NodeFlowController<Map<String, dynamic>> _controller;
  late final NodeFlowTheme _theme;
  Connection? _selectedConnection;

  @override
  void initState() {
    super.initState();
    _theme = NodeFlowTheme.light;
    _controller = NodeFlowController<Map<String, dynamic>>(
      config: NodeFlowConfig(),
    );

    // Add initial nodes after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addInitialNodes();
    });

    // Listen for selection changes
    // Note: In a real app you might want to debounce this or listen to specific events
    // but checking on every reaction is fine for this demo
    _controller.connections.observe((change) {
      // Re-evaluate selection when connections list changes
      _updateSelectedConnection();
    });
  }

  void _updateSelectedConnection() {
    // Find the first selected connection (if any)
    try {
      final selected = _controller.connections.firstWhere(
        (c) => c.selected,
      );
      if (_selectedConnection != selected) {
        setState(() {
          _selectedConnection = selected;
        });
      }
    } catch (_) {
      if (_selectedConnection != null) {
        setState(() {
          _selectedConnection = null;
        });
      }
    }
  }

  void _addInitialNodes() {
    final node1 = Node<Map<String, dynamic>>(
      id: 'node-1',
      type: 'simple',
      position: const Offset(100, 150),
      data: {'label': 'Source'},
      size: const Size(120, 80),
      outputPorts: const [
        Port(
          id: 'out',
          name: '',
          position: PortPosition.right,
        ),
      ],
    );

    final node2 = Node<Map<String, dynamic>>(
      id: 'node-2',
      type: 'simple',
      position: const Offset(400, 150),
      data: {'label': 'Target'},
      size: const Size(120, 80),
      inputPorts: const [
        Port(
          id: 'in',
          name: '',
          position: PortPosition.left,
        ),
      ],
    );

    _controller.addNode(node1);
    _controller.addNode(node2);

    // Add a default connection
    _controller.addConnection(
      Connection(
        id: 'conn-1',
        sourceNodeId: 'node-1',
        sourcePortId: 'out',
        targetNodeId: 'node-2',
        targetPortId: 'in',
        label: ConnectionLabel.center(text: 'Click Me'),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fitToView();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildNode(BuildContext context, Node<Map<String, dynamic>> node) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          node.data['label'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // We need to use a periodic timer or MobX reaction to check for selection changes
    // because connection.selected is an observable but we are outside the MobX context here
    // A simple way for this demo is to wrap the config panel in an Observer

    return ResponsiveControlPanel(
      title: 'Connection Colors',
      width: 320,
      child: Listener(
        // Listen for pointer up events to check for selection changes
        // This is a workaround since we don't have a direct "selection changed" callback exposed yet
        onPointerUp: (_) {
           // Small delay to let the selection logic run first
           Future.delayed(const Duration(milliseconds: 50), _updateSelectedConnection);
        },
        child: NodeFlowEditor<Map<String, dynamic>>(
          controller: _controller,
          nodeBuilder: _buildNode,
          theme: _theme,
        ),
      ),
      children: [
        const InfoCard(
          title: 'Instructions',
          content: 'Select a connection to customize its colors.',
        ),
        const SizedBox(height: 20),
        if (_selectedConnection != null) ...[
          const SectionTitle('Connection Settings'),
          const SizedBox(height: 12),
          Text(
            'Selected: ${_selectedConnection!.id}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          _ColorPicker(
            label: 'Base Color',
            value: _selectedConnection!.color ?? _theme.connectionTheme.color,
            onChanged: (color) {
              _selectedConnection!.color = color;
              setState(() {}); // Force rebuild to update picker
            },
            onReset: () {
              _selectedConnection!.color = null;
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          _ColorPicker(
            label: 'Selected Color',
            value: _selectedConnection!.selectedColor ?? _theme.connectionTheme.selectedColor,
            onChanged: (color) {
              _selectedConnection!.selectedColor = color;
              setState(() {});
            },
             onReset: () {
              _selectedConnection!.selectedColor = null;
              setState(() {});
            },
          ),
        ] else
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No connection selected',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
      ],
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onReset,
  });

  final String label;
  final Color value;
  final ValueChanged<Color> onChanged;
  final VoidCallback onReset;

  static const List<Color> _colors = [
    Colors.grey,
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            TextButton(
              onPressed: onReset,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 24),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Reset', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _colors.map((color) {
            final isSelected = value.value == color.value;
            return GestureDetector(
              onTap: () => onChanged(color),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        spreadRadius: 1,
                      )
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
