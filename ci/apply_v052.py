#!/usr/bin/env python3
"""Apply Океан.Маркет Flutter 0.5.2 changes to the verified 0.5.1 tree.

Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.
"""
from __future__ import annotations

import argparse
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def replace_once(path: Path, old: str, new: str) -> None:
    text = path.read_text(encoding="utf-8")
    if old not in text:
        raise SystemExit(f"Expected block not found in {path}: {old[:80]!r}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True, type=Path)
    args = parser.parse_args()
    project = args.project.resolve()

    shutil.copy2(
        ROOT / "ci" / "v052_discover_screen.dart",
        project / "lib" / "screens" / "discover_screen.dart",
    )
    shutil.copy2(
        ROOT / "ci" / "v052_create_logo_assets.py",
        project / "tool" / "create_logo_assets.py",
    )

    replace_once(
        project / "pubspec.yaml",
        "version: 0.5.1+6",
        "version: 0.5.2+7",
    )

    changelog = project / "CHANGELOG.md"
    changelog_text = changelog.read_text(encoding="utf-8")
    if "## 0.5.2" not in changelog_text:
        entry = """# Changelog\n\n## 0.5.2\n\n- Splash использует исходный логотип Океан.Маркет без автоматического вырезания и перекрашивания.\n- Логотип на Flutter- и Android-экране запуска увеличен.\n- Категории, бренды и блог отображаются компактными горизонтальными карточками по две в ряд.\n- На главной странице горизонтальная лента показывает все категории без ограничения первыми десятью.\n- Плавающая кнопка Океан.Ассистента уменьшена.\n- Видимость кнопки ассистента управляется через меню главного экрана и сохраняется между запусками.\n\n"""
        if changelog_text.startswith("# Changelog\n\n"):
            changelog_text = entry + changelog_text[len("# Changelog\n\n"):]
        else:
            changelog_text = entry + changelog_text
        changelog.write_text(changelog_text, encoding="utf-8")

    readme = project / "README.md"
    readme_text = readme.read_text(encoding="utf-8")
    if "## Версия 0.5.2" not in readme_text:
        readme.write_text(
            readme_text
            + """\n\n## Версия 0.5.2\n\n- компактные списки категорий, брендов и блога;\n- все категории доступны в горизонтальной прокрутке главной;\n- уменьшенная и скрываемая кнопка Океан.Ассистента;\n- исходный логотип Океан.Маркет на splash без автоматической обработки.\n""",
            encoding="utf-8",
        )

    splash = project / "lib" / "screens" / "splash_screen.dart"
    replace_once(
        splash,
        """                          Image.asset(\n                            'assets/images/okean_logo_mark.png',\n                            width: 184,\n                            height: 184,\n                            fit: BoxFit.contain,\n                            errorBuilder: (_, __, ___) =>\n                                const BrandLogo(size: 150),\n                          ),\n""",
        """                          Image.asset(\n                            'assets/images/okean_logo.png',\n                            width: 220,\n                            height: 220,\n                            fit: BoxFit.contain,\n                            errorBuilder: (_, __, ___) =>\n                                const BrandLogo(size: 178),\n                          ),\n""",
    )

    assistant = project / "lib" / "widgets" / "assistant_dock.dart"
    replace_once(
        assistant,
        """    if (!expanded) {\n      return Positioned(\n        right: 16,\n        bottom: 92,\n        child: FloatingActionButton.extended(\n          heroTag: 'okean-assistant',\n          onPressed: () => setState(() => expanded = true),\n          icon: const Icon(Icons.forum_outlined),\n          label: const Text('Ассистент'),\n        ),\n      );\n    }\n""",
        """    if (!expanded) {\n      return Positioned(\n        right: 12,\n        bottom: 86,\n        child: FloatingActionButton.small(\n          heroTag: 'okean-assistant',\n          tooltip: 'Океан.Ассистент',\n          onPressed: () => setState(() => expanded = true),\n          child: const Icon(Icons.forum_outlined, size: 21),\n        ),\n      );\n    }\n""",
    )

    shell = project / "lib" / "screens" / "main_shell.dart"
    replace_once(
        shell,
        "import 'package:flutter/material.dart';\n",
        "import 'package:flutter/material.dart';\nimport 'package:shared_preferences/shared_preferences.dart';\n",
    )
    replace_once(
        shell,
        """class _MainShellState extends State<MainShell> {\n  int index = 0;\n""",
        """class _MainShellState extends State<MainShell> {\n  static const _assistantVisibleKey = 'okean_assistant_visible';\n\n  int index = 0;\n  bool assistantVisible = true;\n\n  @override\n  void initState() {\n    super.initState();\n    _restoreAssistantVisibility();\n  }\n\n  Future<void> _restoreAssistantVisibility() async {\n    final preferences = await SharedPreferences.getInstance();\n    if (!mounted) return;\n    setState(\n      () => assistantVisible =\n          preferences.getBool(_assistantVisibleKey) ?? true,\n    );\n  }\n\n  Future<void> setAssistantVisible(bool value) async {\n    if (assistantVisible == value) return;\n    setState(() => assistantVisible = value);\n    final preferences = await SharedPreferences.getInstance();\n    await preferences.setBool(_assistantVisibleKey, value);\n  }\n""",
    )
    replace_once(
        shell,
        "      HomeScreen(onOpenTab: openTab),",
        """      HomeScreen(\n        onOpenTab: openTab,\n        assistantVisible: assistantVisible,\n        onAssistantVisibilityChanged: setAssistantVisible,\n      ),""",
    )
    replace_once(
        shell,
        "            const AssistantDock(),",
        "            if (assistantVisible) const AssistantDock(),",
    )

    home = project / "lib" / "screens" / "home_screen.dart"
    replace_once(
        home,
        """class HomeScreen extends StatelessWidget {\n  const HomeScreen({required this.onOpenTab, super.key});\n\n  final ValueChanged<int> onOpenTab;\n""",
        """class HomeScreen extends StatelessWidget {\n  const HomeScreen({\n    required this.onOpenTab,\n    required this.assistantVisible,\n    required this.onAssistantVisibilityChanged,\n    super.key,\n  });\n\n  final ValueChanged<int> onOpenTab;\n  final bool assistantVisible;\n  final ValueChanged<bool> onAssistantVisibilityChanged;\n""",
    )
    replace_once(
        home,
        """                  child: _Header(\n                    appName: content.appName,\n                    onSearch: () => onOpenTab(1),\n                  ),\n""",
        """                  child: _Header(\n                    appName: content.appName,\n                    onSearch: () => onOpenTab(1),\n                    assistantVisible: assistantVisible,\n                    onAssistantVisibilityChanged:\n                        onAssistantVisibilityChanged,\n                  ),\n""",
    )
    replace_once(
        home,
        """      case 'assistant':\n        ScaffoldMessenger.of(context).showSnackBar(\n          const SnackBar(content: Text('Откройте Океан.Ассистент кнопкой справа.')),\n        );\n        return;\n""",
        """      case 'assistant':\n        if (!assistantVisible) {\n          onAssistantVisibilityChanged(true);\n        }\n        ScaffoldMessenger.of(context).showSnackBar(\n          const SnackBar(\n            content: Text('Океан.Ассистент доступен справа внизу.'),\n          ),\n        );\n        return;\n""",
    )
    replace_once(
        home,
        """class _Header extends StatelessWidget {\n  const _Header({required this.appName, required this.onSearch});\n\n  final String appName;\n  final VoidCallback onSearch;\n""",
        """class _Header extends StatelessWidget {\n  const _Header({\n    required this.appName,\n    required this.onSearch,\n    required this.assistantVisible,\n    required this.onAssistantVisibilityChanged,\n  });\n\n  final String appName;\n  final VoidCallback onSearch;\n  final bool assistantVisible;\n  final ValueChanged<bool> onAssistantVisibilityChanged;\n""",
    )
    replace_once(
        home,
        """                IconButton.filledTonal(\n                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(\n                    const SnackBar(\n                      content: Text('Центр уведомлений добавим следующим этапом.'),\n                    ),\n                  ),\n                  icon: const Icon(Icons.notifications_none_rounded),\n                ),\n""",
        """                PopupMenuButton<String>(\n                  tooltip: 'Меню главного экрана',\n                  icon: const Icon(Icons.more_vert_rounded),\n                  onSelected: (value) {\n                    if (value == 'assistant') {\n                      onAssistantVisibilityChanged(!assistantVisible);\n                      ScaffoldMessenger.of(context).showSnackBar(\n                        SnackBar(\n                          content: Text(\n                            assistantVisible\n                                ? 'Кнопка Океан.Ассистента скрыта.'\n                                : 'Кнопка Океан.Ассистента показана.',\n                          ),\n                        ),\n                      );\n                    }\n                  },\n                  itemBuilder: (context) => [\n                    PopupMenuItem<String>(\n                      value: 'assistant',\n                      child: Row(\n                        children: [\n                          Icon(\n                            assistantVisible\n                                ? Icons.visibility_off_outlined\n                                : Icons.visibility_outlined,\n                          ),\n                          const SizedBox(width: 10),\n                          Expanded(\n                            child: Text(\n                              assistantVisible\n                                  ? 'Скрыть Океан.Ассистент'\n                                  : 'Показать Океан.Ассистент',\n                            ),\n                          ),\n                        ],\n                      ),\n                    ),\n                  ],\n                ),\n""",
    )
    replace_once(
        home,
        "itemCount: categories.take(10).length,",
        "itemCount: categories.length,",
    )

    print(f"Applied Flutter 0.5.2 changes to {project}")


if __name__ == "__main__":
    main()
