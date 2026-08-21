// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';

// class SocialMediaLinks extends StatelessWidget {
//   final String facebookUrl;
//   final String youtubeUrl;
//   final String instagramUrl;
//   final String tiktokUrl;

//   const SocialMediaLinks({
//     super.key,
//     this.facebookUrl  = 'https://facebook.com/yourpage',
//     this.youtubeUrl   = 'https://youtube.com/@yourchannel',
//     this.instagramUrl = 'https://instagram.com/yourpage',
//     this.tiktokUrl    = 'https://tiktok.com/@yourpage',
//   });

//   Future<void> _open(BuildContext context, String url) async {
//     final uri = Uri.parse(url);
//     final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
//     if (!launched && context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Could not open link')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // ✅ Responsive sizing — scales with the drawer's actual width
//         // instead of assuming a fixed phone-sized drawer.
//         final width     = constraints.maxWidth;
//         final iconSize  = (width * 0.06).clamp(18.0, 26.0);
//         final padSize   = (width * 0.03).clamp(8.0, 14.0);
//         final gap       = (width * 0.035).clamp(10.0, 20.0);

//         return Wrap(
//           alignment: WrapAlignment.center,
//           spacing: gap,
//           runSpacing: 10,
//           children: [
//             _icon(context, Icons.facebook_rounded, const Color(0xFF1877F2),
//                 facebookUrl, iconSize, padSize, isDark),
//             _icon(context, Icons.play_circle_fill_rounded, const Color(0xFFFF0000),
//                 youtubeUrl, iconSize, padSize, isDark),
//             _icon(context, Icons.camera_alt_rounded, const Color(0xFFE1306C),
//                 instagramUrl, iconSize, padSize, isDark),
//             _icon(context, Icons.music_note_rounded,
//                 isDark ? Colors.white : Colors.black, tiktokUrl, iconSize, padSize, isDark),
//           ],
//         );
//       },
//     );
//   }

//   Widget _icon(
//     BuildContext context,
//     IconData icon,
//     Color color,
//     String url,
//     double iconSize,
//     double padSize,
//     bool isDark,
//   ) {
//     return GestureDetector(
//       onTap: () => _open(context, url),
//       child: Container(
//         padding: EdgeInsets.all(padSize),
//         decoration: BoxDecoration(
//           // ✅ Slightly stronger opacity in dark mode so the tinted
//           // circle stays visible against a dark drawer background
//           color: color.withOpacity(isDark ? 0.18 : 0.1),
//           shape: BoxShape.circle,
//           border: isDark
//               ? Border.all(color: color.withOpacity(0.3), width: 0.5)
//               : null,
//         ),
//         child: Icon(icon, size: iconSize, color: color),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialMediaLinks extends StatelessWidget {
  final String facebookUrl;
  final String youtubeUrl;
  final String instagramUrl;
  final String tiktokUrl;

  // ✅ Paths to your asset icons — adjust to match your actual filenames
  final String facebookIcon;
  final String youtubeIcon;
  final String instagramIcon;
  final String tiktokIcon;

  const SocialMediaLinks({
    super.key,
    this.facebookUrl  = 'https://facebook.com/share/1DJjW2kxLF/',
    this.youtubeUrl   = 'https://www.youtube.com/channel/UCzrQv2iovaqiEJa3KmmVQmA',
    this.instagramUrl = 'https://instagram.com/ghar.grocery',
    this.tiktokUrl    = 'https://tiktok.com/@grocery.ghar',
    this.facebookIcon  = 'assets/icons/ic_fb.png',
    this.youtubeIcon   = 'assets/icons/ic_youtube.png',
    this.instagramIcon = 'assets/icons/ic_insta.png',
    this.tiktokIcon    = 'assets/icons/ic_tiktok.png',
  });

  Future<void> _open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width    = constraints.maxWidth;
        final iconSize = (width * 0.06).clamp(20.0, 28.0);
        final padSize  = (width * 0.03).clamp(8.0, 14.0);
        final gap      = (width * 0.035).clamp(10.0, 20.0);

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: gap,
          runSpacing: 10,
          children: [
            _icon(context, facebookIcon,  facebookUrl,  iconSize, padSize, isDark),
            _icon(context, youtubeIcon,   youtubeUrl,   iconSize, padSize, isDark),
            _icon(context, instagramIcon, instagramUrl, iconSize, padSize, isDark),
            _icon(context, tiktokIcon,    tiktokUrl,    iconSize, padSize, isDark),
          ],
        );
      },
    );
  }

  Widget _icon(
    BuildContext context,
    String assetPath,
    String url,
    double iconSize,
    double padSize,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () => _open(context, url),
      child: Container(
        padding: EdgeInsets.all(padSize),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.06),
          shape: BoxShape.circle,
          border: isDark
              ? Border.all(color: Colors.white.withOpacity(0.15), width: 0.5)
              : null,
        ),
        child: Image.asset(
          assetPath,
          width: iconSize,
          height: iconSize,
          // If your icons are single-color/outline PNGs and you want
          // them to invert for dark mode, uncomment this:
          // color: isDark ? Colors.white : Colors.black87,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.link,
            size: iconSize,
            color: Colors.grey,
          ), // fallback if the asset path is wrong, so it fails safely
        ),
      ),
    );
  }
}