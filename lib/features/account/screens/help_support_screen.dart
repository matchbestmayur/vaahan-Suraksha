import 'dart:ui';
import 'package:flutter/material.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchC = TextEditingController();
  final List<String> _categories = const [
    'All',
    'Booking',
    'Payments',
    'Services',
    'Warranty',
    'Accessories',
  ];
  String _activeCategory = 'All';

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: _GlassAppBar(title: 'Help & Support'),
      body: Stack(
        children: [
          const _BackgroundBlobs(),

          // Content
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    child: Column(
                      children: [
                        // Header
                        _HeaderCard(),

                        const SizedBox(height: 14),

                        // Search (UI only)
                        _SearchBar(
                          controller: _searchC,
                          onSubmitted: (q) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Searching FAQs for: "$q"')),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        // Category chips (local UI state)
                        _CategoryChips(
                          categories: _categories,
                          active: _activeCategory,
                          onTap: (c) => setState(() => _activeCategory = c),
                        ),

                        const SizedBox(height: 14),

                        // Chat card
                        _ChatCard(
                          onChat: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Opening chat…')),
                            );
                          },
                        ),

                        const SizedBox(height: 14),

                        // Topics / FAQs (expandable)
                        _SectionCard(
                          title: 'Quick Topics',
                          child: Column(
                            children: const [
                              _FaqTile(
                                icon: Icons.info_outline,
                                title: 'About VaahanSuraksha',
                                subtitle: 'Service Offered, Free Pickup',
                                details:
                                'VaahanSuraksha provides end-to-end car care with pickup & drop, verified workshops, and transparent pricing.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.settings_outlined,
                                title: 'Service Categories',
                                subtitle: 'Add-on Services, RSA',
                                details:
                                'Choose routine service, detailing, repairs, add-ons, and 24×7 roadside assistance plans.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.book_online_outlined,
                                title: 'Service Booking',
                                subtitle: 'Rescheduling, Cancelling',
                                details:
                                'You can reschedule from the booking screen or cancel before pickup without any penalty.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.payment_outlined,
                                title: 'Payment Options',
                                subtitle: 'Pay After Services, EMI',
                                details:
                                'We support UPI, cards, BNPL, and “Pay After Service” at select centers.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.car_rental_outlined,
                                title: 'Car Accessories',
                                subtitle: 'Home Delivery, Shop Installation',
                                details:
                                'Order accessories with home delivery or choose installation at partner stores.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.feedback_outlined,
                                title: 'Escalations & Feedback',
                                subtitle: 'Customer Care, Service Buddy',
                                details:
                                'Raise a ticket from order details. A Service Buddy will follow up within a business day.',
                              ),
                              _DividerLine(),
                              _FaqTile(
                                icon: Icons.verified_user_outlined,
                                title: 'Network Warranty',
                                subtitle: 'Spare Parts, Warranty Validity',
                                details:
                                'Parts and labour carry standard network warranty. Keep your invoice handy for claims.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sticky contact bar (UI only)
                _ContactBar(
                  onCall: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Calling support…')),
                  ),
                  onEmail: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening email…')),
                  ),
                  onWhatsApp: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening WhatsApp…')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- AppBar -------------------- */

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

/* -------------------- Header & Search -------------------- */

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE4E6), Color(0xFFFFF1F2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFECACA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.support_agent, color: Colors.red, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your one stop solution center.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('We are happy to help you.',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  const _SearchBar({required this.controller, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: 'Search FAQs, topics, or issues',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: const Color(0xFFFFF7F7),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.4),
        ),
      ),
    );
  }
}

/* -------------------- Categories -------------------- */

class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String active;
  final ValueChanged<String> onTap;
  const _CategoryChips({required this.categories, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) {
          final c = categories[i];
          final selected = c == active;
          return GestureDetector(
            onTap: () => onTap(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? Colors.red : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: selected ? Colors.red : Colors.black.withOpacity(0.12)),
                boxShadow: selected
                    ? [BoxShadow(color: Colors.red.withOpacity(0.22), blurRadius: 10, offset: const Offset(0, 4))]
                    : null,
              ),
              child: Text(
                c,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: categories.length,
      ),
    );
  }
}

/* -------------------- Cards and Tiles -------------------- */

class _ChatCard extends StatelessWidget {
  final VoidCallback onChat;
  const _ChatCard({required this.onChat});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Chat With Support',
      subtitle: 'Live Agents Available 24 Hours',
      trailing: ElevatedButton(
        onPressed: onChat,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
        child: const Text('Chat', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    this.subtitle,
    this.child,
    this.trailing,
  });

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
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                subtitle!,
                style: TextStyle(
                  color: Colors.black.withOpacity(0.65),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (child != null) ...[
            const SizedBox(height: 12),
            child!,
          ],
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String details;

  const _FaqTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.details,
  });

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _open ? Colors.red.withOpacity(0.03) : Colors.transparent,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.18)),
                  ),
                  child: Icon(widget.icon, color: Colors.red, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(_open ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.details,
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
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

/* -------------------- Sticky Contact Bar -------------------- */

class _ContactBar extends StatelessWidget {
  final VoidCallback onCall;
  final VoidCallback onEmail;
  final VoidCallback onWhatsApp;

  const _ContactBar({
    required this.onCall,
    required this.onEmail,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        border: Border(top: BorderSide(color: Colors.black.withOpacity(0.08))),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onCall,
              icon: const Icon(Icons.call),
              label: const Text('Call'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: Colors.black.withOpacity(0.12)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onEmail,
              icon: const Icon(Icons.mail_outline),
              label: const Text('Email'),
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
              onPressed: onWhatsApp,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('WhatsApp'),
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
    );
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
