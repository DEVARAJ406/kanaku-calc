import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../config/ad_config.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _initialized = false;
  RewardedAd? _rewardedAd;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadRewarded();
    } catch (_) {
      _initialized = false;
    }
  }

  BannerAd? createBannerAd({
    required VoidCallback onLoaded,
    required VoidCallback onFailed,
  }) {
    if (!_initialized) return null;
    try {
      return BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => onLoaded(),
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            onFailed();
          },
        ),
      )..load();
    } catch (_) {
      return null;
    }
  }

  void _loadRewarded() {
    if (!_initialized) return;
    try {
      RewardedAd.load(
        adUnitId: AdConfig.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewardedAd = ad;
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _rewardedAd = null;
                _loadRewarded();
              },
              onAdFailedToShowFullScreenContent: (ad, _) {
                ad.dispose();
                _rewardedAd = null;
                _loadRewarded();
              },
            );
          },
          onAdFailedToLoad: (_) {
            _rewardedAd = null;
          },
        ),
      );
    } catch (_) {
      _rewardedAd = null;
    }
  }

  /// Shows a rewarded ad if available, otherwise proceeds immediately so
  /// offline users or essential actions are never blocked.
  Future<void> showRewardedOrProceed({
    required bool isPremium,
    required VoidCallback onProceed,
  }) async {
    if (isPremium || _rewardedAd == null) {
      onProceed();
      return;
    }
    final ad = _rewardedAd;
    _rewardedAd = null;
    try {
      await ad!.show(onUserEarnedReward: (_, __) {});
      onProceed();
    } catch (_) {
      onProceed();
    }
  }
}

/// Non-intrusive bottom banner widget for financial calculators.
/// Hidden automatically when Premium is active or when offline.
class SmartBannerAdWidget extends StatefulWidget {
  final bool isPremium;
  const SmartBannerAdWidget({super.key, required this.isPremium});

  @override
  State<SmartBannerAdWidget> createState() => _SmartBannerAdWidgetState();
}

class _SmartBannerAdWidgetState extends State<SmartBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isPremium) {
      _bannerAd = AdService.instance.createBannerAd(
        onLoaded: () {
          if (mounted) setState(() => _loaded = true);
        },
        onFailed: () {
          if (mounted) setState(() => _loaded = false);
        },
      );
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPremium || !_loaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }
    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      margin: const EdgeInsets.only(top: 12),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
