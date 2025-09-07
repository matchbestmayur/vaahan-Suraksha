import 'dart:ui';
import 'package:flutter/material.dart';

class VaahanMoneyScreen extends StatefulWidget {
  const VaahanMoneyScreen({super.key});

  @override
  State<VaahanMoneyScreen> createState() => _VaahanMoneyScreenState();
}

class _VaahanMoneyScreenState extends State<VaahanMoneyScreen> {
  bool faqExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: _GlassAppBar(title: 'VaahanSuraksha Money'),
      body: Stack(
        children: [
          const _BackgroundBlobs(),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                children: [
                  // Refer & Earn
                  _SectionCard(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Refer & Earn coming soon')),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            _IconBadge(
                              icon: Icons.card_giftcard,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Refer And Earn',
                                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                  SizedBox(height: 4),
                                  Text('Guaranteed reward for every referral',
                                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Wallet balance
                  _SectionCard(
                    child: Row(
                      children: [
                        _WalletGauge(
                          value: 0.5, // purely visual (50% usable)
                          label: '₹ 3000',
                          sublabel: 'Balance',
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('VaahanSuraksha Money',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                              SizedBox(height: 8),
                              Text('50% Vaahan Money can be used upto 500',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quick actions (UI-only)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Add Money')),
                            );
                          },
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Add Money'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.black.withOpacity(0.12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Redeem')),
                            );
                          },
                          icon: const Icon(Icons.redeem_outlined),
                          label: const Text('Redeem'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // FAQ
                  _SectionCard(
                    child: Column(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => faqExpanded = !faqExpanded),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                _IconBadge(icon: Icons.help_outline, color: Colors.red),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Frequently Asked Questions',
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                  ),
                                ),
                                Icon(faqExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                              ],
                            ),
                          ),
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: const Padding(
                            padding: EdgeInsets.fromLTRB(8, 10, 8, 4),
                            child: Text(
                              'Here your FAQs will be shown.\nAdd your static/dynamic FAQ list here.',
                              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
                            ),
                          ),
                          crossFadeState:
                          faqExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 200),
                        ),
                      ],
                    ),
                  ),

                  // Wallet Activity
                  _SectionCard(
                    title: 'Wallet Activity',
                    child: Column(
                      children: [
                        _WalletTxnTile(
                          title: 'Mega Monsoon Sale',
                          date: '07 July 2025',
                          expiry: '23 July 2025',
                          amount: '+ 1500',
                          status: 'Amount Credited!',
                          accent: const Color(0xFF10B981),
                        ),
                        const _DividerLine(),
                        _WalletTxnTile(
                          title: 'Sign Up Credit',
                          date: '03 July 2025',
                          expiry: '03 July 2026',
                          amount: '+ 1500',
                          status: 'SIGNUP',
                          accent: const Color(0xFF2563EB),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- Small UI Pieces (visual only) -------------------- */

class _GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const _GlassAppBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white.withOpacity(0.55),
          foregroundColor: Colors.black,
          centerTitle: true,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final Widget? child;

  const _SectionCard({this.title, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          if (title != null)
            Row(
              children: [
                Text(title!, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ],
            ),
          if (title != null) const SizedBox(height: 8),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _WalletGauge extends StatelessWidget {
  final double value; // 0..1 purely visual
  final String label;
  final String sublabel;

  const _WalletGauge({
    required this.value,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value,
            strokeWidth: 6,
            backgroundColor: Colors.black.withOpacity(0.06),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12), textAlign: TextAlign.center),
                Text(sublabel,
                    style: const TextStyle(fontSize: 10, color: Colors.black54),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTxnTile extends StatelessWidget {
  final String title;
  final String date;
  final String expiry;
  final String amount;
  final String status;
  final Color accent;

  const _WalletTxnTile({
    required this.title,
    required this.date,
    required this.expiry,
    required this.amount,
    required this.status,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withOpacity(0.18)),
            ),
            child: Icon(Icons.account_balance_wallet_outlined, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.event, size: 14, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text(date, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    const Icon(Icons.timer_outlined, size: 14, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text('Expires: $expiry',
                        style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(color: accent, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withOpacity(0.25)),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) {
    return Divider(color: Colors.black.withOpacity(0.08), thickness: 1, height: 1);
  }
}

/* -------------------- Background -------------------- */

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFF1F2), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(top: -40, left: -30, child: _Blob(color: const Color(0xFFFCA5A5).withOpacity(0.35), size: 160)),
          Positioned(top: 110, right: -30, child: _Blob(color: const Color(0xFFFB7185).withOpacity(0.25), size: 140)),
          Positioned(bottom: -20, left: -20, child: _Blob(color: const Color(0xFFF87171).withOpacity(0.20), size: 120)),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
        boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 10)],
      ),
    );
  }
}
