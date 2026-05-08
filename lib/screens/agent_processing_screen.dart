import 'package:flutter/material.dart';
import '../models/farmer_produce_request.dart';
import '../services/agent_orchestrator_service.dart';
import 'agent_result_screen.dart';

class AgentProcessingScreen extends StatefulWidget {
  final FarmerProduceRequest request;

  const AgentProcessingScreen({super.key, required this.request});

  @override
  State<AgentProcessingScreen> createState() => _AgentProcessingScreenState();
}

class _AgentProcessingScreenState extends State<AgentProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  final List<_AgentStep> _steps = const [
    _AgentStep(
      title: 'Supervisor Agent',
      subtitle: 'Coordinator overview',
      icon: Icons.settings_rounded,
    ),
    _AgentStep(
      title: 'Quality & Verification Agent',
      subtitle: 'Crop quality analysis',
      icon: Icons.verified_rounded,
    ),
    _AgentStep(
      title: 'Scout Agent',
      subtitle: 'Market intelligence',
      icon: Icons.trending_up_rounded,
    ),
    _AgentStep(
      title: 'Micro-Cooperative Agent',
      subtitle: 'Community pooling',
      icon: Icons.groups_rounded,
    ),
    _AgentStep(
      title: 'Negotiator Agent',
      subtitle: 'Buyer strategy',
      icon: Icons.handshake_rounded,
    ),
    _AgentStep(
      title: 'Logistics & Subsidy Agent',
      subtitle: 'Route and support',
      icon: Icons.local_shipping_rounded,
    ),
    _AgentStep(
      title: 'Community Impact Agent',
      subtitle: 'Surplus social plan',
      icon: Icons.volunteer_activism_rounded,
    ),
  ];

  late List<String> _status;
  String _statusText = 'Starting agent coordinator...';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _status = List.filled(_steps.length, 'pending');
    WidgetsBinding.instance.addPostFrameCallback((_) => _runAgents());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runAgents() async {
    final results = await AgentOrchestratorService.runAgents(
      widget.request,
      onStepStatus: (index, status) {
        if (!mounted) return;
        setState(() {
          _status[index] = status;
          _statusText = status == 'running'
              ? '${_steps[index].title} is running...'
              : '${_steps[index].title} completed';
        });
      },
    );

    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 500));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AgentResultScreen(results: results),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F7),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 240,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A5C36), Color(0xFF2E9E60)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'AI Agents at Work',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'AgriSeva is coordinating market, quality, logistics and community agents.',
                      style: TextStyle(
                        color: Color(0xFFD6F9D8),
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.94),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F9F5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.bolt_rounded,
                                        color: Color(0xFF1A5C36), size: 22),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _statusText,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A3F2D),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF1A5C36),
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Expanded(
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  itemCount: _steps.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final step = _steps[index];
                                    final status = _status[index];
                                    return _buildAgentCard(step, status);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentCard(_AgentStep step, String status) {
    final isRunning = status == 'running';
    final isCompleted = status == 'completed';
    final isPending = status == 'pending';
    final color = isCompleted
        ? const Color(0xFF1A5C36)
        : isRunning
            ? const Color(0xFF2E7D3D)
            : const Color(0xFF9E9E9E);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPending ? const Color(0xFFF7F7F7) : const Color(0xFFF3F9F5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isRunning
              ? const Color(0xFF2E9E60)
              : isCompleted
                  ? const Color(0xFF1A5C36)
                  : const Color(0xFFE0E0E0),
          width: isRunning ? 2.2 : 1.0,
        ),
        boxShadow: [
          if (isRunning)
            BoxShadow(
              color: const Color(0xFF2E9E60).withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isPending ? const Color(0xFFEEEEEE) : color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(step.icon, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isPending
                          ? const Color(0xFF5A5A5A)
                          : const Color(0xFF1A3F2D),
                    )),
                const SizedBox(height: 6),
                Text(step.subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF707070),
                    )),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _buildStatusBadge(status),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = status == 'completed'
        ? const Color(0xFF1A5C36)
        : status == 'running'
            ? const Color(0xFF2E7D3D)
            : const Color(0xFFB0B0B0);
    final label = status == 'completed'
        ? 'Done'
        : status == 'running'
            ? 'Running'
            : 'Pending';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _AgentStep {
  final String title;
  final String subtitle;
  final IconData icon;

  const _AgentStep({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
