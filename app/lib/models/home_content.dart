// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/json_read.dart';

class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.imageUrl = '',
    this.badge = '',
    this.buttonLabel = '',
    this.actionType = 'catalog',
    this.actionValue = '',
    this.background = '#06172F',
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String badge;
  final String buttonLabel;
  final String actionType;
  final String actionValue;
  final String background;

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
    id: readString(json['id'], readInt(json['id']).toString()),
    title: readString(json['title']),
    subtitle: readString(json['subtitle']),
    imageUrl: readString(json['image_url']),
    badge: readString(json['badge']),
    buttonLabel: readString(json['button_label']),
    actionType: readString(json['action_type'], 'catalog'),
    actionValue: readString(json['action_value']),
    background: readString(json['background'], '#06172F'),
  );
}

class HomeBannerSettings {
  const HomeBannerSettings({
    this.autoplay = true,
    this.intervalSeconds = 5,
    this.showIndicators = true,
  });

  final bool autoplay;
  final int intervalSeconds;
  final bool showIndicators;

  factory HomeBannerSettings.fromJson(Map<String, dynamic> json) =>
      HomeBannerSettings(
        autoplay: readBool(json['autoplay'], true),
        intervalSeconds: readInt(json['interval_seconds'], 5).clamp(3, 20),
        showIndicators: readBool(json['show_indicators'], true),
      );
}

class HomeActionItem {
  const HomeActionItem({
    required this.id,
    required this.title,
    required this.icon,
    this.subtitle = '',
    this.actionType = 'catalog',
    this.actionValue = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final String actionType;
  final String actionValue;

  factory HomeActionItem.fromJson(Map<String, dynamic> json) => HomeActionItem(
    id: readString(json['id']),
    title: readString(json['title']),
    subtitle: readString(json['subtitle']),
    icon: readString(json['icon'], 'grid'),
    actionType: readString(json['action_type'], 'catalog'),
    actionValue: readString(json['action_value']),
  );
}

class HomeSectionConfig {
  const HomeSectionConfig({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.query = '',
    this.category = '',
    this.limit = 10,
  });

  final String id;
  final String title;
  final String subtitle;
  final String query;
  final String category;
  final int limit;

  factory HomeSectionConfig.fromJson(Map<String, dynamic> json) =>
      HomeSectionConfig(
        id: readString(json['id']),
        title: readString(json['title']),
        subtitle: readString(json['subtitle']),
        query: readString(json['query']),
        category: readString(json['category']),
        limit: readInt(json['limit'], 10),
      );
}

class HomeContent {
  const HomeContent({
    required this.appName,
    required this.logoUrl,
    required this.banners,
    required this.bannerSettings,
    required this.quickActions,
    required this.sections,
    this.supportText = '',
  });

  final String appName;
  final String logoUrl;
  final String supportText;
  final List<HomeBanner> banners;
  final HomeBannerSettings bannerSettings;
  final List<HomeActionItem> quickActions;
  final List<HomeSectionConfig> sections;

  factory HomeContent.fromJson(Map<String, dynamic> json) {
    final branding = readMap(json['branding']);
    final banners = readList(json['banners'])
        .map((item) => HomeBanner.fromJson(readMap(item)))
        .where((item) => item.title.isNotEmpty)
        .toList(growable: false);
    final bannerSettings = HomeBannerSettings.fromJson(
      readMap(json['banner_settings']),
    );
    final quickActions = readList(json['quick_actions'])
        .map((item) => HomeActionItem.fromJson(readMap(item)))
        .where((item) => item.title.isNotEmpty)
        .toList(growable: false);
    final sections = readList(json['sections'])
        .map((item) => HomeSectionConfig.fromJson(readMap(item)))
        .where((item) => item.title.isNotEmpty)
        .toList(growable: false);

    final fallback = HomeContent.fallback();
    return HomeContent(
      appName: readString(branding['name'], fallback.appName),
      logoUrl: readString(branding['logo_url'], fallback.logoUrl),
      supportText: readString(branding['support_text'], fallback.supportText),
      banners: banners.isEmpty ? fallback.banners : banners,
      bannerSettings: bannerSettings,
      quickActions: quickActions.isEmpty ? fallback.quickActions : quickActions,
      sections: sections.isEmpty ? fallback.sections : sections,
    );
  }

  factory HomeContent.fallback() => const HomeContent(
    appName: 'Океан.Маркет',
    logoUrl: '',
    supportText: 'Поставки продуктов для дома, бизнеса и HoReCa.',
    bannerSettings: HomeBannerSettings(),
    banners: [
      HomeBanner(
        id: 'welcome',
        title: 'Всё для кухни и HoReCa',
        subtitle: 'Рыба, морепродукты, ингредиенты для суши и бакалея.',
        badge: 'Океан.Маркет',
        buttonLabel: 'Открыть каталог',
        actionType: 'catalog',
        background: '#06172F',
      ),
      HomeBanner(
        id: 'wholesale',
        title: 'Оптовые цены в приложении',
        subtitle: 'Войдите в аккаунт и получите персональные условия.',
        badge: 'B2B',
        buttonLabel: 'Личный кабинет',
        actionType: 'profile',
        background: '#0B6CFF',
      ),
    ],
    quickActions: [
      HomeActionItem(
        id: 'categories',
        title: 'Категории',
        subtitle: 'Все разделы',
        icon: 'categories',
        actionType: 'categories',
      ),
      HomeActionItem(
        id: 'brands',
        title: 'Бренды',
        subtitle: 'Производители',
        icon: 'brands',
        actionType: 'brands',
      ),
      HomeActionItem(
        id: 'delivery',
        title: 'Доставка',
        subtitle: 'Маршруты и стоимость',
        icon: 'truck',
        actionType: 'delivery',
      ),
      HomeActionItem(
        id: 'discounts',
        title: 'Акции',
        subtitle: 'Выгодные товары',
        icon: 'discount',
        actionType: 'catalog',
      ),
      HomeActionItem(
        id: 'blog',
        title: 'Блог',
        subtitle: 'Статьи и советы',
        icon: 'blog',
        actionType: 'blog',
      ),
      HomeActionItem(
        id: 'orders',
        title: 'Заказы',
        subtitle: 'История покупок',
        icon: 'orders',
        actionType: 'orders',
      ),
      HomeActionItem(
        id: 'assistant',
        title: 'Ассистент',
        subtitle: 'Задать вопрос',
        icon: 'assistant',
        actionType: 'assistant',
      ),
      HomeActionItem(
        id: 'managers',
        title: 'Менеджеры',
        subtitle: 'Связаться быстро',
        icon: 'support',
        actionType: 'managers',
      ),
    ],
    sections: [
      HomeSectionConfig(
        id: 'popular',
        title: 'Популярное',
        subtitle: 'Часто выбирают покупатели',
        limit: 10,
      ),
      HomeSectionConfig(
        id: 'sale',
        title: 'Выгодно сейчас',
        subtitle: 'Товары с лучшими предложениями',
        limit: 10,
      ),
    ],
  );
}
