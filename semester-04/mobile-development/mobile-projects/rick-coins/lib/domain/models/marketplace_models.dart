import 'package:flutter/material.dart';

enum ContentCategory {
  scripts(
    label: 'Сценарии',
    icon: Icons.movie_creation_rounded,
    color: Color(0xFF39FF14),
  ),
  blueprints(
    label: 'Чертежи',
    icon: Icons.architecture_rounded,
    color: Color(0xFF00E5FF),
  ),
  theories(
    label: 'Теории',
    icon: Icons.psychology_rounded,
    color: Color(0xFFB388FF),
  ),
  interdimensionalTv(
    label: 'Межпростр. ТВ',
    icon: Icons.live_tv_rounded,
    color: Color(0xFFFFD600),
  );

  const ContentCategory({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class PdfPageData {
  const PdfPageData({
    required this.pageNumber,
    required this.heading,
    required this.body,
  });

  final int pageNumber;
  final String heading;
  final String body;
}

class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.authorName,
    required this.authorDimension,
    required this.description,
    required this.category,
    required this.priceRc,
    required this.rating,
    required this.salesCount,
    required this.fileSizeLabel,
    required this.pages,
    required this.stampCode,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String authorName;
  final String authorDimension;
  final String description;
  final ContentCategory category;
  final double priceRc;
  final double rating;
  final int salesCount;
  final String fileSizeLabel;
  final List<PdfPageData> pages;
  final String stampCode;
  final bool isFeatured;

  int get pagesCount => pages.length;

  ContentItem copyWith({
    int? salesCount,
  }) {
    return ContentItem(
      id: id,
      title: title,
      authorName: authorName,
      authorDimension: authorDimension,
      description: description,
      category: category,
      priceRc: priceRc,
      rating: rating,
      salesCount: salesCount ?? this.salesCount,
      fileSizeLabel: fileSizeLabel,
      pages: pages,
      stampCode: stampCode,
      isFeatured: isFeatured,
    );
  }
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.dimension,
    required this.badge,
    required this.pnlPercent,
    required this.portfolioRc,
    required this.authorEarnedRc,
    required this.publishedCount,
    required this.accentColor,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String dimension;
  final String badge;
  final double pnlPercent;
  final double portfolioRc;
  final double authorEarnedRc;
  final int publishedCount;
  final Color accentColor;
  final bool isCurrentUser;
}
