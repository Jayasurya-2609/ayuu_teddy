import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import '../models/banner_model.dart';

final List<BannerModel> banners = [
  BannerModel(
    image: 'assets/images/customize_banner.png',
    title: 'Customize Your Products',
    subtitle: 'Design it your way',
    id: '1',
  ),
  // BannerModel(
  //   image: 'assets/images/keychain_banner.png',
  //   title: 'Customize Your Key Chain',
  //   subtitle: 'Design it your way',
  //   id: '2',
  // ),
  BannerModel(
    image: 'assets/images/banner_2.jpeg',
    title: 'Ready-Made Collections',
    subtitle: 'Best prices on T-shirts, sarees & caps',
    id: '3',
  ),
];

class BannerCarousel extends StatelessWidget {
  final VoidCallback? onTapCustomTShirt;
  final VoidCallback? onTapCustomKeyChain;

  const BannerCarousel({
    super.key,
    this.onTapCustomTShirt,
    this.onTapCustomKeyChain,
  });

  @override
  Widget build(BuildContext context) {
    return CarouselSlider.builder(
      itemCount: banners.length,
      options: CarouselOptions(
        viewportFraction: 0.92,
        aspectRatio: 13 / 7,
        autoPlay: true,
        enlargeCenterPage: true,
      ),
      itemBuilder: (context, index, _) {
        final banner = banners[index];
        return InkWell(
          onTap: banner.id == '1'
              ? onTapCustomTShirt
              : banner.id == '2'
              ? onTapCustomKeyChain
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ✅ Asset Image
                Image.asset(banner.image, fit: BoxFit.cover),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.65),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                // ✅ Text Content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        banner.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      // const SizedBox(height: 8),
                      // Text(
                      //   banner.subtitle,
                      //   style: Theme.of(context).textTheme.titleMedium
                      //       ?.copyWith(color: Colors.white70),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
