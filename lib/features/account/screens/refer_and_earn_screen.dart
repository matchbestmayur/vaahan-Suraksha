import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReferAndEarnScreen extends StatefulWidget {
  const ReferAndEarnScreen({super.key});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
  final String referralCode = '7814335905'; // UI-only placeholder
  bool showTerms = false;

  void _copyCode() async {
    await Clipboard.setData(ClipboardData(text: referralCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      appBar: AppBar(
        title: const Text('Refer & Earn'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 6,
        shadowColor: Colors.black54,
      ),
      body: Stack(
        children: [
          // Decorative blobs (pure UI – no gestures)
          Positioned(top: -70, left: -70, child: _blob(180, Colors.red.withOpacity(0.12))),
          Positioned(bottom: -90, right: -60, child: _blob(200, Colors.orange.withOpacity(0.10))),
          Positioned(bottom: 180, left: -90, child: _blob(160, Colors.blue.withOpacity(0.08))),

          // Soft gradient wash
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF7F9FF), Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // Content
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _HeroBanner(),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 14)),

              // Headline + subtext
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _Headline(),
                      SizedBox(height: 6),
                      Text(
                        'Invite friends to Vaahan Suraksha. You earn ₹1000 once their first order is completed — your friend gets ₹1000 on install.',
                        style: TextStyle(color: Colors.black54, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),

              // Referral card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ReferralCard(
                    code: referralCode,
                    onCopy: _copyCode,
                    onShareWhatsApp: () {}, // keep UI only
                    onShareSystem: () {},    // keep UI only
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),

              // How it works
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionCard(
                    title: 'How it works',
                    child: Column(
                      children: const [
                        _StepTile(
                          icon: Icons.person_add_alt_1_rounded,
                          title: 'Share your code with friends',
                          subtitle: 'Invite using WhatsApp or any app',
                        ),
                        SizedBox(height: 10),
                        _StepTile(
                          icon: Icons.download_done_rounded,
                          title: 'They install & sign in',
                          subtitle: 'Friend gets ₹1000 Vaahan Money',
                        ),
                        SizedBox(height: 10),
                        _StepTile(
                          icon: Icons.verified_rounded,
                          title: 'They place first order',
                          subtitle: 'You receive ₹1000 within 24–48h',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),

              // Progress + stats row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: const [
                      _ProgressStrip(percent: 0.65),
                      SizedBox(height: 12),
                      _StatsRow(),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),

              // Recent rewards (timeline feel)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionCard(
                    title: 'Recent rewards',
                    child: Column(
                      children: const [
                        _RewardTile(title: 'Aarav joined', caption: '₹1000 credited • 02 Aug'),
                        Divider(height: 14),
                        _RewardTile(title: 'Nisha completed first order', caption: '₹1000 credited • 28 Jul'),
                        Divider(height: 14),
                        _RewardTile(title: 'Rahul installed app', caption: 'Awaiting first order'),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 16)),

              // Terms / FAQ
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionCard(
                    title: 'Terms & FAQ',
                    child: Column(
                      children: [
                        _FaqTile(
                          q: 'When do I receive my reward?',
                          a: 'Within 24–48 hours after your friend completes their first order.',
                        ),
                        const SizedBox(height: 8),
                        _FaqTile(
                          q: 'Is there a limit to referrals?',
                          a: 'No hard limit. Rewards are subject to fair-use and fraud checks.',
                        ),
                        const SizedBox(height: 8),
                        _FaqTile(
                          q: 'Where do rewards appear?',
                          a: 'VaahanSuraksha Money wallet in your account screen.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ],
      ),
    );
  }

  // soft glowing blob
  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 80,
            spreadRadius: 20,
            offset: const Offset(0, 0),
          ),
        ],
      ),
    );
  }
}

/* ==================== Pieces ==================== */

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE5E7), Color(0xFFFFF3E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Refer friends, earn rewards',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text('Share the love and get ₹1000 for each friend who completes their first order.',
                      style: TextStyle(color: Colors.black87)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/refer_image.png',
                height: 90,
                width: 110,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: const TextSpan(
        style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w900),
        children: [
          TextSpan(text: 'Earn '),
          TextSpan(text: '₹1000 ', style: TextStyle(color: Colors.red)),
          TextSpan(text: 'per referral'),
        ],
      ),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  final String code;
  final VoidCallback onCopy;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onShareSystem;

  const _ReferralCard({
    required this.code,
    required this.onCopy,
    required this.onShareWhatsApp,
    required this.onShareSystem,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Your referral code', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tag, color: Colors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      code,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, color: Colors.blue),
                    tooltip: 'Copy',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onShareWhatsApp,
                    icon: const Icon(Icons.chat, color: Colors.white),
                    label: const Text('WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onShareSystem,
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: Colors.red),
                      foregroundColor: Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _StepTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.red.withOpacity(0.10),
          child: Icon(icon, color: Colors.red),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  final double percent; // 0..1
  const _ProgressStrip({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            const Icon(Icons.flag_rounded, color: Colors.deepPurple),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Referral goal • ${(percent * 100).toStringAsFixed(0)}% achieved',
                      style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _StatPill(label: 'Invited', value: '12', color: Colors.indigo)),
        SizedBox(width: 12),
        Expanded(child: _StatPill(label: 'Joined', value: '7', color: Colors.teal)),
        SizedBox(width: 12),
        Expanded(child: _StatPill(label: 'Rewards', value: '₹7000', color: Colors.orange)),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final MaterialColor color;
  const _StatPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: color.shade50,
        border: Border.all(color: color.shade100),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          const Spacer(),
          Text(value, style: TextStyle(color: color.shade700, fontWeight: FontWeight.w900, fontSize: 16)),
        ],
      ),
    );
  }
}

class _RewardTile extends StatelessWidget {
  final String title;
  final String caption;
  const _RewardTile({required this.title, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.monetization_on_outlined, color: Colors.amber),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(caption, style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String q;
  final String a;
  const _FaqTile({required this.q, required this.a});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          collapsedShape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          title: Text(q, style: const TextStyle(fontWeight: FontWeight.w600)),
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Text(a, style: const TextStyle(color: Colors.black54)),
            ),
          ],
        ),
      ),
    );
  }
}
