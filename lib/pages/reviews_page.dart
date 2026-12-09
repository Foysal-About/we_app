import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// A review from another customer (demo data, shown next to the user's own).
class CustomerReview {
  const CustomerReview(this.name, this.review);
  final String name;
  final Review review;
}

const customerReviews = [
  CustomerReview(
    'Tanvir H.',
    Review(
      productId: 'opc',
      rating: 5,
      text:
          'Used it for the roof slab of our 4-storey building. Sets fast and the finish is excellent.',
      date: '02-12-2026',
    ),
  ),
  CustomerReview(
    'Nusrat J.',
    Review(
      productId: 'opc',
      rating: 4,
      text: 'Consistent quality across 60 bags. Delivery came a day early.',
      date: '18-11-2026',
    ),
  ),
  CustomerReview(
    'Arif Construction',
    Review(
      productId: 'ppc',
      rating: 5,
      text: 'Our go-to for plaster and brickwork. Good workability, no lumps.',
      date: '27-11-2026',
    ),
  ),
  CustomerReview(
    'Sabbir R.',
    Review(
      productId: 'brick3',
      rating: 4,
      text: 'Uniform size, very few broken pieces in a 3,000 brick order.',
      date: '09-11-2026',
    ),
  ),
  CustomerReview(
    'Mehedi K.',
    Review(
      productId: 'geobag',
      rating: 5,
      text: 'Held up well through the monsoon on our riverbank project.',
      date: '30-10-2026',
    ),
  ),
  CustomerReview(
    'Farhana S.',
    Review(
      productId: 'paver_zigzag',
      rating: 5,
      text: 'Laid our parking yard with these. Interlock is tight and even.',
      date: '14-11-2026',
    ),
  ),
  CustomerReview(
    'Rashed A.',
    Review(
      productId: 'geosheet_200',
      rating: 4,
      text: 'Good separation layer under the road base. Easy to cut and lay.',
      date: '21-10-2026',
    ),
  ),
];

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final barBottom = bottom < 12 ? 12.0 : bottom;
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final reviews = app.reviews;
          return GlassHeaderColumn(
            children: [
              const PageHeader(title: 'Feedback'),
              Expanded(
                child: Stack(
                  children: [
                    Builder(
                      builder: (ctx) {
                        final inset = GlassTopInset.of(ctx);
                        if (reviews.isEmpty) {
                          return ListView(
                            padding: EdgeInsets.fromLTRB(
                              Sp.page,
                              inset + Sp.x2,
                              Sp.page,
                              barBottom + 96,
                            ),
                            children: [
                              const FormSectionHeader(
                                title: 'No reviews yet',
                                subtitle:
                                    'Share feedback on cement, bricks or geosynthetics you ordered.',
                              ),
                              Text(
                                'What customers say',
                                style: urbanist(
                                  18,
                                  weight: FontWeight.w700,
                                  color: kInk,
                                ),
                              ),
                              const SizedBox(height: Sp.x3),
                              for (final c in customerReviews)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: Sp.x3),
                                  child: _ReviewCard(
                                    review: c.review,
                                    author: c.name,
                                  ),
                                ),
                            ],
                          );
                        }
                        return ListView(
                          padding: EdgeInsets.fromLTRB(
                            Sp.page,
                            inset + Sp.x2,
                            Sp.page,
                            barBottom + 96,
                          ),
                          children: [
                            const FormSectionHeader(
                              title: 'My Reviews',
                              subtitle:
                                  'Your ratings across construction supplies.',
                            ),
                            _Summary(reviews: reviews),
                            const SizedBox(height: Sp.x5),
                            Text(
                              'Your reviews',
                              style: urbanist(
                                18,
                                weight: FontWeight.w700,
                                color: kInk,
                              ),
                            ),
                            const SizedBox(height: Sp.x3),
                            for (final r in reviews)
                              Padding(
                                padding: const EdgeInsets.only(bottom: Sp.x3),
                                child: _ReviewCard(review: r),
                              ),
                          ],
                        );
                      },
                    ),
                    Positioned(
                      left: Sp.x4,
                      right: Sp.x4,
                      bottom: barBottom,
                      child: GlassPanel(
                        radius: Rd.xxl,
                        opacity: 0.82,
                        child: Padding(
                          padding: const EdgeInsets.all(Sp.x3),
                          child: PrimaryButton(
                            label: 'Write a review',
                            icon: Icons.edit_outlined,
                            color: kBrandGreen,
                            width: double.infinity,
                            onTap: () => _write(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _write(BuildContext context) {
    final text = TextEditingController();
    var selected = products.first.id;
    var rating = 5;
    showFormSheet<void>(
      context,
      title: 'Write a review',
      child: StatefulBuilder(
        builder: (ctx, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select product',
              style: dm(14, weight: FontWeight.w700, color: kInk),
            ),
            const SizedBox(height: Sp.x2),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(width: Sp.x2),
                itemBuilder: (_, i) {
                  final p = products[i];
                  final on = selected == p.id;
                  return GestureDetector(
                    onTap: () => setState(() => selected = p.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 96,
                      padding: const EdgeInsets.all(Sp.x2),
                      decoration: BoxDecoration(
                        color: on
                            ? kSoftGreen.withValues(alpha: 0.45)
                            : kSurfaceMuted,
                        borderRadius: BorderRadius.circular(Rd.md),
                        border: Border.all(
                          color: on ? kBrandGreen : kBorder,
                          width: on ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Rd.sm),
                              child: ProductImage.of(p),
                            ),
                          ),
                          const SizedBox(height: Sp.x1),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: dm(
                              11,
                              weight: on ? FontWeight.w700 : FontWeight.w600,
                              color: kInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: Sp.x4),
            Center(
              child: StarRating(
                value: rating,
                size: 38,
                onChanged: (v) => setState(() => rating = v),
              ),
            ),
            const SizedBox(height: Sp.x4),
            WeTextField(label: 'Your review', controller: text, maxLines: 4),
            const SizedBox(height: Sp.x4),
            PrimaryButton(
              label: 'Submit review',
              color: kBrandGreen,
              width: double.infinity,
              onTap: () {
                app.addReview(selected, rating, text.text);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.reviews});
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final n = reviews.length;
    final avg = reviews.fold<int>(0, (a, r) => a + r.rating) / n;
    int count(int star) => reviews.where((r) => r.rating == star).length;
    return SurfaceCard(
      padding: const EdgeInsets.all(Sp.x5),
      radius: Rd.xl,
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: urbanist(
                  34,
                  weight: FontWeight.w800,
                  color: kInk,
                  tabular: true,
                ),
              ),
              const SizedBox(height: Sp.x1),
              StarRating(value: avg.round(), size: 16),
              const SizedBox(height: Sp.x1),
              Text(
                '$n ${n == 1 ? 'review' : 'reviews'}',
                style: dm(12, color: kMuted),
              ),
            ],
          ),
          const SizedBox(width: Sp.x5),
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          child: Text(
                            '$star',
                            style: dm(
                              12,
                              weight: FontWeight.w600,
                              color: kMuted,
                              tabular: true,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: Sp.x2),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(Rd.pill),
                            child: LinearProgressIndicator(
                              value: count(star) / n,
                              minHeight: 6,
                              backgroundColor: kSurfaceMuted,
                              valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFF59E0B),
                              ),
                            ),
                          ),
                        ),
                      ],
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, this.author});
  final Review review;
  final String? author;

  @override
  Widget build(BuildContext context) {
    final p = productById(review.productId);
    return SurfaceCard(
      padding: const EdgeInsets.all(Sp.x4),
      radius: Rd.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: p.photo
                      ? kSurfaceMuted
                      : p.tint.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(Rd.md),
                ),
                child: ProductImage.of(p),
              ),
              const SizedBox(width: Sp.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: dm(14, weight: FontWeight.w600, color: kInk),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        StarRating(value: review.rating, size: 14),
                        if (author != null) ...[
                          const SizedBox(width: Sp.x2),
                          Flexible(
                            child: Text(
                              author!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: dm(12, color: kMuted),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Text(review.date, style: dm(12, color: kSubtle)),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: Sp.x3),
            Text(review.text, style: dm(14, color: kMuted, height: 1.45)),
          ],
        ],
      ),
    );
  }
}
