import 'package:flutter/material.dart';

import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';

/// Top-level sections of the Orion UI documentation & showcase site.
enum OrionSiteSection { home, docs, components, examples }

/// Metadata for a full end-to-end real-world example app under `/examples/<slug>`.
@immutable
class OrionExampleEntry {
  const OrionExampleEntry({
    required this.slug,
    required this.shortLabel,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.components,
  });

  final String slug;
  final String shortLabel;
  final String title;
  final String subtitle;
  final IconData icon;

  /// `(displayLabel, componentSlug)` links shown in the desktop header bar.
  final List<(String, String)> components;

  static const List<OrionExampleEntry> entries = <OrionExampleEntry>[
    OrionExampleEntry(
      slug: 'stays',
      shortLabel: 'Stays',
      title: 'Stays — Travel Booking',
      subtitle:
          'Airbnb-inspired mobile & responsive booking flow combining floating navigation, date range sheets, price range filters, rolling totals, and accordions.',
      icon: Icons.villa_outlined,
      components: <(String, String)>[
        ('Navigation', 'navigation'),
        ('Calendar', 'calendar'),
        ('Bottom sheet', 'bottom-sheet'),
        ('Slider', 'slider'),
        ('Counter', 'counter'),
        ('Chip', 'chip'),
        ('Accordion', 'accordion'),
        ('Swipe', 'swipe'),
        ('Toast', 'toast'),
      ],
    ),
    OrionExampleEntry(
      slug: 'transfers',
      shortLabel: 'Transfers',
      title: 'Transfers — Global Money',
      subtitle:
          'Wise-inspired multi-currency transfer app with a live FX calculator, dedicated Send flow, 2FA OTP dialogs, transfer timelines, and 3D schedule wheels.',
      icon: Icons.currency_exchange_rounded,
      components: <(String, String)>[
        ('Navigation', 'navigation'),
        ('Counter', 'counter'),
        ('OTP field', 'otp-field'),
        ('Wheel', 'wheel'),
        ('Swipe', 'swipe'),
        ('Segments', 'segments'),
        ('Progress', 'progress'),
        ('Skeleton', 'skeleton'),
        ('Toast', 'toast'),
      ],
    ),
  ];

  static OrionExampleEntry? findBySlug(String? slug) {
    if (slug == null || slug.isEmpty) {
      return null;
    }
    final String normalized = slug.toLowerCase();
    for (final OrionExampleEntry entry in entries) {
      if (entry.slug == normalized) {
        return entry;
      }
    }
    return null;
  }

  static List<OrionExampleEntry> filter(String query) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return entries;
    }
    return entries
        .where(
          (OrionExampleEntry entry) =>
              entry.title.toLowerCase().contains(needle) ||
              entry.subtitle.toLowerCase().contains(needle) ||
              entry.slug.contains(needle),
        )
        .toList(growable: false);
  }
}

/// Logical component categories displayed in the sidebar and Components index.
enum OrionShowcaseCategory {
  inputs('Inputs & Forms'),
  navigation('Navigation'),
  overlays('Overlays & Feedback'),
  data('Data & Pickers'),
  display('Display & Disclosure');

  const OrionShowcaseCategory(this.label);

  final String label;
}

/// Metadata for a documentation guide page under `/docs/<slug>`.
@immutable
class OrionDocEntry {
  const OrionDocEntry({
    required this.slug,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String slug;
  final String title;
  final String description;
  final IconData icon;

  static const List<OrionDocEntry> entries = <OrionDocEntry>[
    OrionDocEntry(
      slug: 'introduction',
      title: 'Introduction',
      description:
          'Zero-dependency, spring-driven Flutter components styled with authentic shadcn/ui v4 neutral tokens.',
      icon: Icons.auto_awesome_outlined,
    ),
    OrionDocEntry(
      slug: 'installation',
      title: 'Installation',
      description:
          'Add orion_ui to your Flutter app and configure light and dark themes in under a minute.',
      icon: Icons.download_outlined,
    ),
    OrionDocEntry(
      slug: 'theming',
      title: 'Theming & Accents',
      description:
          'Neutral shadcn/ui v4 tokens, matte dark surfaces, and WCAG AA brand accent derivation.',
      icon: Icons.palette_outlined,
    ),
    OrionDocEntry(
      slug: 'styling',
      title: '3-Layer Styling',
      description:
          'Compose built-in presets, app-wide ThemeExtensions, and per-instance style overrides cleanly.',
      icon: Icons.layers_outlined,
    ),
  ];

  static OrionDocEntry? findBySlug(String? slug) {
    if (slug == null || slug.isEmpty) {
      return null;
    }
    final String normalized = slug.toLowerCase();
    for (final OrionDocEntry entry in entries) {
      if (entry.slug == normalized) {
        return entry;
      }
    }
    return null;
  }

  static List<OrionDocEntry> filter(String query) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return entries;
    }
    return entries
        .where(
          (OrionDocEntry entry) =>
              entry.title.toLowerCase().contains(needle) ||
              entry.description.toLowerCase().contains(needle) ||
              entry.slug.contains(needle),
        )
        .toList(growable: false);
  }
}

/// Parsed immutable route for the Orion UI site.
///
/// Supports:
/// - `/` → Home landing page
/// - `/docs` and `/docs/<slug>` → Docs pages
/// - `/components` → Components overview grid
/// - `/components/<slug>` → Component detail playground
/// - `/examples` and `/examples/<slug>` → Real-world interactive example apps
/// - `/<component-slug>` → Backwards-compatible alias for `/components/<slug>`
@immutable
class OrionSiteRoute {
  const OrionSiteRoute.home() : section = OrionSiteSection.home, slug = null;

  const OrionSiteRoute.docs([String docSlug = 'introduction'])
    : section = OrionSiteSection.docs,
      slug = docSlug;

  const OrionSiteRoute.componentsIndex()
    : section = OrionSiteSection.components,
      slug = null;

  const OrionSiteRoute.component(String componentSlug)
    : section = OrionSiteSection.components,
      slug = componentSlug;

  const OrionSiteRoute.examples([String exampleSlug = 'stays'])
    : section = OrionSiteSection.examples,
      slug = exampleSlug;

  final OrionSiteSection section;
  final String? slug;

  bool get isHome => section == OrionSiteSection.home;
  bool get isDocs => section == OrionSiteSection.docs;
  bool get isExamples => section == OrionSiteSection.examples;
  bool get isComponentsIndex =>
      section == OrionSiteSection.components && slug == null;
  bool get isComponentDetail =>
      section == OrionSiteSection.components && slug != null;

  OrionDocEntry? get docEntry => isDocs
      ? (OrionDocEntry.findBySlug(slug) ?? OrionDocEntry.entries.first)
      : null;

  OrionExampleEntry? get exampleEntry => isExamples
      ? (OrionExampleEntry.findBySlug(slug) ?? OrionExampleEntry.entries.first)
      : null;

  OrionShowcaseEntry? get componentEntry =>
      isComponentDetail ? OrionShowcaseEntry.findBySlug(slug) : null;

  /// Canonical URI path serialized into browser history / hash URLs.
  Uri toUri() => switch (section) {
    OrionSiteSection.home => Uri(path: '/'),
    OrionSiteSection.docs => Uri(
      path: slug == null || slug == 'introduction' ? '/docs' : '/docs/$slug',
    ),
    OrionSiteSection.components => Uri(
      path: slug == null ? '/components' : '/components/$slug',
    ),
    OrionSiteSection.examples => Uri(
      path: slug == null || slug == 'stays' ? '/examples' : '/examples/$slug',
    ),
  };

  /// Parses path or hash-fragment URLs cleanly with backwards compatibility for
  /// legacy `/<component-slug>` deep links.
  static OrionSiteRoute parse(Uri uri) {
    List<String> segments = uri.pathSegments
        .where((String s) => s.isNotEmpty)
        .toList();
    if (segments.isEmpty && uri.fragment.isNotEmpty) {
      segments = Uri.parse(
        uri.fragment,
      ).pathSegments.where((String s) => s.isNotEmpty).toList();
    }
    if (segments.isEmpty) {
      return const OrionSiteRoute.home();
    }

    final String first = segments.first.toLowerCase();
    if (first == 'docs') {
      final String? candidate = segments.length > 1 ? segments[1] : null;
      final OrionDocEntry doc =
          OrionDocEntry.findBySlug(candidate) ?? OrionDocEntry.entries.first;
      return OrionSiteRoute.docs(doc.slug);
    }

    if (first == 'components') {
      if (segments.length > 1) {
        final OrionShowcaseEntry? match = OrionShowcaseEntry.findBySlug(
          segments[1],
        );
        if (match != null) {
          return OrionSiteRoute.component(match.slug);
        }
      }
      return const OrionSiteRoute.componentsIndex();
    }

    if (first == 'examples') {
      final String? candidate = segments.length > 1 ? segments[1] : null;
      final OrionExampleEntry example =
          OrionExampleEntry.findBySlug(candidate) ??
          OrionExampleEntry.entries.first;
      return OrionSiteRoute.examples(example.slug);
    }

    // Legacy `/<slug>` deep links (e.g. `/avatar`, `/buttons`).
    final OrionShowcaseEntry? legacyMatch = OrionShowcaseEntry.findBySlug(
      first,
    );
    if (legacyMatch != null) {
      return OrionSiteRoute.component(legacyMatch.slug);
    }

    return const OrionSiteRoute.home();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrionSiteRoute &&
          other.section == section &&
          other.slug == slug);

  @override
  int get hashCode => Object.hash(section, slug);
}

/// Ordered sequence of docs + components for Prev/Next page navigation.
abstract final class OrionSiteNeighbors {
  /// Returns `(previous, next)` routes for any doc or component detail page.
  static (OrionSiteRoute?, OrionSiteRoute?) forRoute(OrionSiteRoute route) {
    if (route.isDocs) {
      final List<OrionDocEntry> docs = OrionDocEntry.entries;
      final int idx = docs.indexWhere(
        (OrionDocEntry e) => e.slug == route.slug,
      );
      final int safeIdx = idx < 0 ? 0 : idx;
      final OrionSiteRoute? prev = safeIdx > 0
          ? OrionSiteRoute.docs(docs[safeIdx - 1].slug)
          : null;
      final OrionSiteRoute next = safeIdx + 1 < docs.length
          ? OrionSiteRoute.docs(docs[safeIdx + 1].slug)
          : const OrionSiteRoute.componentsIndex();
      return (prev, next);
    }

    if (route.isComponentDetail) {
      final List<OrionShowcaseEntry> ordered = orderedComponents;
      final int idx = ordered.indexWhere(
        (OrionShowcaseEntry e) => e.slug == route.slug,
      );
      if (idx < 0) {
        return (null, null);
      }
      final OrionSiteRoute prev = idx > 0
          ? OrionSiteRoute.component(ordered[idx - 1].slug)
          : const OrionSiteRoute.componentsIndex();
      final OrionSiteRoute? next = idx + 1 < ordered.length
          ? OrionSiteRoute.component(ordered[idx + 1].slug)
          : null;
      return (prev, next);
    }

    return (null, null);
  }

  /// All 26 components ordered by category to match the sidebar hierarchy.
  static List<OrionShowcaseEntry> get orderedComponents => <OrionShowcaseEntry>[
    for (final OrionShowcaseCategory category in OrionShowcaseCategory.values)
      ...OrionShowcaseEntry.entriesForCategory(category),
  ];

  /// Human-readable title for Prev/Next buttons.
  static String labelFor(OrionSiteRoute route) {
    if (route.isHome) return 'Home';
    if (route.isExamples) return route.exampleEntry?.shortLabel ?? 'Examples';
    if (route.isComponentsIndex) return 'Components';
    if (route.isDocs) return route.docEntry?.title ?? 'Docs';
    return route.componentEntry?.title ?? 'Components';
  }
}
