import 'package:flutter/material.dart';
import 'rushd_home_logo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/error_messages.dart';
import '../services/money_format.dart';

import '../models/app_settings.dart';
import '../models/loan_offer.dart';
import '../services/loan_offer_service.dart';

import 'add_offer_screen.dart';
import 'home_screen.dart';
import 'review_requests_screen.dart';

class ManageOffersScreen extends StatefulWidget {
  final List<LoanOffer> offers;

  const ManageOffersScreen({super.key, this.offers = const []});

  @override
  State<ManageOffersScreen> createState() => _ManageOffersScreenState();
}

class _ManageOffersScreenState extends State<ManageOffersScreen> {
  final LoanOfferService _offerService = LoanOfferService();

  List<LoanOffer> _currentOffers = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _currentOffers = List.from(widget.offers);

    _loadOffers();
  }

  Future<void> _loadOffers() async {
    try {
      final offers = await _offerService.getMyOffers();

      if (!mounted) return;

      setState(() {
        _currentOffers = offers;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppSettings.instance.tr('Error loading offers:')} ${friendlyError(error)}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppSettings.instance.tr('Error signing out:')} ${friendlyError(error)}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _deleteOffer(int index) async {
    final offerToDelete = _currentOffers[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: AppText('Delete Offer'),
          content: Text(
            '${AppSettings.instance.tr('Are you sure you want to delete this offer?')}\n${offerToDelete.offerName}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: AppText('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: AppText('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _offerService.deleteOffer(offerToDelete.id);

      if (!mounted) return;

      setState(() {
        _currentOffers.removeAt(index);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppSettings.instance.tr('Offer deleted:')} ${offerToDelete.offerName}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(friendlyError(error)),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _editOffer(int index) async {
    final updatedOffer = await Navigator.push<LoanOffer>(
      context,
      MaterialPageRoute(
        builder: (_) => AddOfferScreen(existingOffer: _currentOffers[index]),
      ),
    );

    if (updatedOffer != null) {
      await _loadOffers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 600;
    final title = AppText(
      'Manage Offers',
      style: TextStyle(
        color: Colors.white,
        fontSize: mobile ? 22 : 28,
        fontWeight: FontWeight.bold,
      ),
    );
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppPalette.bg1, AppPalette.bg2, AppPalette.bg3],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (mobile)
                _mobileTopBar(context)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RushdHomeLogo(
                        width: 180,
                        errorBuilder: (context, error, stackTrace) {
                          return AppText(
                            'Rushd',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
  
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: _navItem("Home"),
                          ),
  
                          const SizedBox(width: 35),
  
                          _navItem("Manage Offers", active: true),
  
                          const SizedBox(width: 35),
  
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ReviewRequestsScreen(),
                                ),
                              );
                            },
                            child: _navItem("Review Requests"),
                          ),
                        ],
                      ),
  
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        onPressed: _signOut,
                        child: AppText(
                          "Sign Out",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: mobile ? 16 : 40,
                    vertical: mobile ? 12 : 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            constraints: mobile
                                ? const BoxConstraints.tightFor(
                                    width: 40,
                                    height: 44,
                                  )
                                : null,
                            padding: mobile ? EdgeInsets.zero : null,
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.pop(context, _currentOffers);
                            },
                          ),

                          SizedBox(width: mobile ? 4 : 10),

                          if (mobile) ...[
                            Expanded(child: title),
                            const SizedBox(width: 8),
                          ] else ...[
                            title,
                            const Spacer(),
                          ],

                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.lightBlue,
                              padding: mobile
                                  ? const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    )
                                  : null,
                              minimumSize: mobile ? const Size(0, 40) : null,
                              textStyle: mobile
                                  ? const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : null,
                            ),
                            onPressed: () async {
                              final result = await Navigator.push<LoanOffer>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AddOfferScreen(),
                                ),
                              );

                              if (result != null) {
                                await _loadOffers();
                              }
                            },
                            icon: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: mobile ? 16 : null,
                            ),
                            label: mobile
                                ? Text(
                                    AppSettings.instance.tr('Add Offer'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  )
                                : const Text(
                                    'Add Offer',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _currentOffers.isEmpty
                            ? Center(
                                child: AppText(
                                  "No offers available.",
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 16,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _currentOffers.length,
                                itemBuilder: (context, index) {
                                  final offer = _currentOffers[index];

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AppText(
                                                offer.offerName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),

                                              const SizedBox(height: 8),

                                              AppText(
                                                "${offer.bankName} • ${formatSar(double.tryParse(offer.amount), decimals: 0)} • ${offer.loanType}",
                                                style: const TextStyle(
                                                  color: Colors.white60,
                                                  fontSize: 13,
                                                ),
                                              ),

                                              const SizedBox(height: 4),

                                              AppText(
                                                '${AppSettings.instance.tr('Rate:')} ${offer.interestRate}% • ${AppSettings.instance.tr('Term:')} ${offer.term} ${AppSettings.instance.tr('months')}',
                                                style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        Row(
                                          children: [
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.lightBlue,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () =>
                                                  _editOffer(index),
                                              child: AppText(
                                                "Edit",
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),

                                            const SizedBox(width: 10),

                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.redAccent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () =>
                                                  _deleteOffer(index),
                                              child: AppText(
                                                "Delete",
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mobileTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              RushdHomeLogo(width: 115),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _signOut,
                child: const AppText(
                  'Sign Out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _mobileNavItem('Home', onTap: () => Navigator.pop(context)),
              _mobileNavItem('Manage Offers', active: true),
              _mobileNavItem(
                'Review Requests',
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReviewRequestsScreen(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mobileNavItem(
    String title, {
    bool active = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: _navItem(title, active: active, compact: true),
        ),
      ),
    );
  }

  Widget _navItem(String title, {bool active = false, bool compact = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(
          title,
          textAlign: compact ? TextAlign.center : null,
          style: TextStyle(
            color: active ? Colors.lightBlue : Colors.white60,
            fontSize: compact ? 12 : 14,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),

        if (active)
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 25,
            height: 2,
            color: Colors.lightBlue,
          )
        else if (compact)
          const SizedBox(height: 6),
      ],
    );
  }
}
