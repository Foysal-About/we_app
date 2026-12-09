import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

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
                          return Padding(
                            padding: EdgeInsets.only(top: inset),
                            child: const EmptyHero(
                              icon: Icons.rate_review_outlined,
                              title: 'No reviews yet',
                              message:
                                  'Share feedback on cement, bricks or geosynthetics you ordered.',
                              iconColor: kWarning,
                            ),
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
                                weight: FontWeight.w800,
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
                        radius: Rd.xl,
                        opacity: 0.9,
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
  const _ReviewCard({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final p = productById(review.productId);
    return SurfaceCard(
      padding: const EdgeInsets.all(Sp.x4),
      radius: Rd.lg,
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
                      style: dm(14, weight: FontWeight.w700, color: kInk),
                    ),
                    const SizedBox(height: 2),
                    StarRating(value: review.rating, size: 16),
                  ],
                ),
              ),
              Text(review.date, style: dm(12, color: kSubtle)),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: Sp.x3),
            Text(review.text, style: dm(14, color: kInk, height: 1.4)),
          ],
        ],
      ),
    );
  }
}
