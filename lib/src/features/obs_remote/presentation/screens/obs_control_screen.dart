import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/core/config/theme.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/controllers/obs_controller.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/controllers/obs_state.dart';
import 'package:streaming_app/src/features/ui_kit/widgets/app_button.dart';

class OBSControlScreen extends ConsumerStatefulWidget {
  const OBSControlScreen({super.key});

  @override
  ConsumerState<OBSControlScreen> createState() => _OBSControlScreenState();
}

class _OBSControlScreenState extends ConsumerState<OBSControlScreen> {
  final _hostController = TextEditingController(text: 'localhost');
  final _portController = TextEditingController(text: '4455');
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final obsState = ref.watch(obsControllerProvider);
    final obsController = ref.read(obsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OBS Remote Control'),
        actions: [
          if (obsState.isConnected)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                obsController.loadScenes();
              },
            ),
        ],
      ),
      body: SafeArea(
        child: obsState.when(
          initial: () => _buildConnectionForm(context, obsController),
          connecting: () => const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Connecting to OBS...'),
              ],
            ),
          ),
          connected: (scenes, currentScene, isStreaming, isRecording, stats, streamStats, isLoadingScenes) => 
              _buildControlPanel(context, obsController, obsState.asConnected!),
          disconnected: () => _buildConnectionForm(context, obsController),
          error: (message) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                Text(
                  'Connection Error',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppButton(
                  onPressed: () {
                    obsController.disconnectFromOBS();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionForm(BuildContext context, OBSController obsController) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Center(
            child: Icon(
              Icons.computer,
              size: 120,
              color: AppColors.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Connect to OBS',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your OBS WebSocket server details',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _hostController,
            decoration: const InputDecoration(
              labelText: 'Host',
              hintText: 'e.g., localhost or 192.168.1.100',
              prefixIcon: Icon(Icons.computer),
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: 'Port',
              hintText: 'Default: 4455',
              prefixIcon: Icon(Icons.settings_ethernet),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Password (Optional)',
              hintText: 'OBS WebSocket password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 32),
          AppButton(
            onPressed: () {
              final host = _hostController.text.trim();
              final port = int.tryParse(_portController.text.trim()) ?? 4455;
              final password = _passwordController.text.trim();
              
              if (host.isNotEmpty) {
                obsController.connectToOBS(
                  host: host,
                  port: port,
                  password: password.isNotEmpty ? password : null,
                );
              }
            },
            fullWidth: true,
            child: const Text('Connect'),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {
                _showConnectionHelp(context);
              },
              child: const Text('How to setup OBS WebSocket?'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel(
    BuildContext context,
    OBSController obsController,
    OBSStateConnected state,
  ) {
    return Column(
      children: [
        // Connection Status Header
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.success.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connected to OBS',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      'Current Scene: ${state.currentScene ?? 'None'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  obsController.disconnectFromOBS();
                },
              ),
            ],
          ),
        ),

        // Streaming Controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  onPressed: () {
                    if (state.isStreaming) {
                      obsController.stopStreaming();
                    } else {
                      obsController.startStreaming();
                    }
                  },
                  backgroundColor: state.isStreaming 
                      ? AppColors.error 
                      : AppColors.success,
                  child: Text(
                    state.isStreaming ? 'Stop Stream' : 'Start Stream',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AppOutlinedButton(
                  onPressed: () {
                    // Recording controls would be here
                  },
                  child: Text(
                    state.isRecording ? 'Stop Record' : 'Start Record',
                  ),
                ),
              ),
            ],
          ),
        ),

        // Stats Section
        if (state.stats != null || state.streamStats != null) ...[
          const SizedBox(height: 24),
          _buildStatsSection(context, state),
        ],

        // Scenes Section
        Expanded(
          child: _buildScenesSection(context, obsController, state),
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, OBSStateConnected state) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stream Stats',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                'CPU',
                '${state.stats?.cpuUsage.toStringAsFixed(1) ?? '0.0'}%',
                Icons.memory,
              ),
              _buildStatItem(
                context,
                'FPS',
                '${state.stats?.activeFps.toStringAsFixed(0) ?? '0'}',
                Icons.speed,
              ),
              _buildStatItem(
                context,
                'Bitrate',
                '${state.streamStats?.averageBitrate ?? 0} kbps',
                Icons.network_check,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildScenesSection(
    BuildContext context,
    OBSController obsController,
    OBSStateConnected state,
  ) {
    if (state.isLoadingScenes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.scenes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.theater_comedy,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No scenes found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Create scenes in OBS to see them here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.scenes.length,
      itemBuilder: (context, index) {
        final scene = state.scenes[index];
        final isCurrentScene = scene.sceneName == state.currentScene;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: isCurrentScene ? 4 : 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isCurrentScene
                ? BorderSide(color: AppColors.primary, width: 2)
                : BorderSide.none,
          ),
          child: ListTile(
            leading: Icon(
              isCurrentScene ? Icons.play_circle : Icons.theater_comedy,
              color: isCurrentScene ? AppColors.primary : null,
            ),
            title: Text(
              scene.sceneName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isCurrentScene ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
            subtitle: Text(
              '${scene.sources.length} sources',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            trailing: isCurrentScene
                ? Icon(Icons.check, color: AppColors.success)
                : null,
            onTap: () {
              obsController.switchScene(scene.sceneName);
            },
          ),
        );
      },
    );
  }

  void _showConnectionHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('OBS WebSocket Setup'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '1. Open OBS Studio',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '2. Go to Tools → WebSocket Server Settings',
                ),
                SizedBox(height: 8),
                Text(
                  '3. Enable WebSocket Server',
                ),
                SizedBox(height: 8),
                Text(
                  '4. Set Server Port (default: 4455)',
                ),
                SizedBox(height: 8),
                Text(
                  '5. Set Server Password (optional but recommended)',
                ),
                SizedBox(height: 8),
                Text(
                  '6. Click "Show Connect Info" for details',
                ),
                SizedBox(height: 16),
                Text(
                  'For remote connections:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '• Use your computer\'s IP address instead of localhost',
                ),
                SizedBox(height: 8),
                Text(
                  '• Ensure port forwarding if connecting over internet',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }
}