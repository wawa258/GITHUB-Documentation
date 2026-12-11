import 'package:flutter/material.dart';

import '../create_player_screen.dart' show inter, px;
import '../ui/pixel_wordmark.dart';

/// Colors of the Codenect website (same palette as the game).
abstract final class WebColors {
  static const ink = Color(0xFF0D0620);
  static const page = Color(0xFF130A2E);
  static const sidebar = Color(0xFF1A0F3D);
  static const panel = Color(0xFF221450);
  static const row = Color(0xFF2A1A5C);
  static const rowHover = Color(0xFF33206B);
  static const line = Color(0xFF3B2873);
  static const lineHi = Color(0xFF8F6BFF);
  static const gold = Color(0xFFFFC933);
  static const lav = Color(0xFFC6ADFF);
  static const muted = Color(0xFF9A8DD0);
  static const red = Color(0xFFFF7A7A);
  static const green = Color(0xFF8BE6B0);
}

/// Text styles for desktop screens.
TextStyle webText(
  double size, {
  Color color = Colors.white,
  FontWeight weight = FontWeight.w500,
}) => inter(size, color, w: weight, ls: 0);

/// Below this width the sidebar becomes a drawer.
const webCompactWidth = 900.0;

/// One item of the sidebar menu.
class WebNavItem {
  const WebNavItem({
    required this.id,
    required this.icon,
    required this.label,
    this.count,
  });

  final String id;
  final IconData icon;
  final String label;
  final int? count;
}

/// The page frame of a desktop website: sidebar menu on the left, a top bar
/// with the page title and actions, and the page content.
class WebShell extends StatelessWidget {
  const WebShell({
    super.key,
    required this.areaLabel,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.title,
    required this.userLabel,
    required this.onSignOut,
    required this.child,
    this.subtitle,
    this.actions = const [],
    this.sidebarFooter,
    this.signOutKey,
  });

  /// e.g. "ADMIN PANEL".
  final String areaLabel;
  final List<WebNavItem> items;
  final String selected;
  final ValueChanged<String> onSelect;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final String userLabel;
  final VoidCallback onSignOut;
  final Widget? sidebarFooter;
  final Key? signOutKey;
  final Widget child;

  Widget _sidebar(BuildContext context, {required bool inDrawer}) => Container(
    width: 260,
    color: WebColors.sidebar,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: PixelWordmark(size: 22),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            child: Text(areaLabel, style: px(8, WebColors.gold)),
          ),
          for (final item in items)
            _NavTile(
              item: item,
              selected: item.id == selected,
              onTap: () {
                if (inDrawer) Navigator.of(context).pop();
                onSelect(item.id);
              },
            ),
          const Spacer(),
          if (sidebarFooter != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: sidebarFooter!,
            ),
          const Divider(color: WebColors.line, height: 32),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: WebColors.gold,
                  child: Text(
                    userLabel.isEmpty ? '?' : userLabel[0].toUpperCase(),
                    style: webText(
                      15,
                      color: WebColors.ink,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    userLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: webText(13, color: WebColors.lav),
                  ),
                ),
                IconButton(
                  key: signOutKey,
                  tooltip: 'Log out',
                  onPressed: onSignOut,
                  icon: const Icon(Icons.logout, color: WebColors.lav),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < webCompactWidth;
      final topBar = Container(
        height: 84,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 36),
        decoration: const BoxDecoration(
          color: WebColors.page,
          border: Border(bottom: BorderSide(color: WebColors.line)),
        ),
        child: Row(
          children: [
            if (compact)
              Builder(
                builder: (context) => IconButton(
                  tooltip: 'Menu',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu, color: Colors.white),
                ),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: webText(24, weight: FontWeight.w700),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: webText(13.5, color: WebColors.muted),
                    ),
                ],
              ),
            ),
            for (final action in actions) ...[
              const SizedBox(width: 10),
              action,
            ],
          ],
        ),
      );
      return Scaffold(
        backgroundColor: WebColors.page,
        drawer: compact
            ? Drawer(
                backgroundColor: WebColors.sidebar,
                width: 260,
                child: _sidebar(context, inDrawer: true),
              )
            : null,
        body: Row(
          children: [
            if (!compact) _sidebar(context, inDrawer: false),
            Expanded(
              child: Column(
                children: [
                  topBar,
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(compact ? 14 : 32),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final WebNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    child: Material(
      color: selected ? WebColors.row : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey('nav-${item.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? WebColors.lineHi : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 21,
                color: selected ? WebColors.gold : WebColors.lav,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: webText(
                    14.5,
                    color: selected ? Colors.white : WebColors.lav,
                    weight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (item.count != null && item.count! > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: WebColors.gold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${item.count}',
                    style: webText(
                      12,
                      color: WebColors.ink,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

enum WebButtonStyle { primary, outline, danger, quiet }

/// A desktop-size button.
class WebButton extends StatelessWidget {
  const WebButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = WebButtonStyle.outline,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final WebButtonStyle style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (style) {
      WebButtonStyle.primary => (WebColors.gold, WebColors.ink, WebColors.gold),
      WebButtonStyle.outline => (
        Colors.transparent,
        Colors.white,
        WebColors.lineHi,
      ),
      WebButtonStyle.danger => (
        Colors.transparent,
        WebColors.red,
        WebColors.red,
      ),
      WebButtonStyle.quiet => (
        Colors.transparent,
        WebColors.lav,
        Colors.transparent,
      ),
    };
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : .5,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: Container(
            height: compact ? 36 : 44,
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border, width: 1.3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: compact ? 17 : 19, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: webText(
                      compact ? 13 : 14,
                      color: fg,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A panel with a header, used for each block of a page.
class WebPanel extends StatelessWidget {
  const WebPanel({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing = const [],
    this.padding = const EdgeInsets.all(22),
    this.expand = false,
  });

  /// Fill the height it is given (for full-page tables).
  final bool expand;
  final String? title;
  final String? subtitle;
  final List<Widget> trailing;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: WebColors.panel,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: WebColors.line),
    ),
    padding: padding,
    child: Column(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title!, style: webText(18, weight: FontWeight.w700)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          subtitle!,
                          style: webText(13, color: WebColors.muted),
                        ),
                      ),
                  ],
                ),
              ),
              for (final t in trailing) ...[const SizedBox(width: 8), t],
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (expand) Expanded(child: child) else child,
      ],
    ),
  );
}

/// A number with a label, at the top of the overview page.
class WebStatCard extends StatelessWidget {
  const WebStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accent = WebColors.gold,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: WebColors.panel,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: WebColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: webText(28, weight: FontWeight.w700)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: webText(13.5, color: WebColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One column of a [WebTable].
class WebColumn {
  const WebColumn(this.label, {this.flex = 1, this.width});

  final String label;
  final int flex;

  /// A fixed width instead of [flex] (e.g. for the actions column).
  final double? width;
}

/// A desktop table: a header row and one row per item.
class WebTable extends StatelessWidget {
  const WebTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyText = 'Nothing here yet.',
    this.scrollable = false,
  });

  /// Scroll the rows inside the height it is given.
  final bool scrollable;
  final List<WebColumn> columns;
  final List<WebTableRow> rows;
  final String emptyText;

  Widget _cells(List<Widget> cells) => Row(
    children: [
      for (var i = 0; i < columns.length; i++)
        if (columns[i].width != null)
          SizedBox(width: columns[i].width, child: cells[i])
        else
          Expanded(
            flex: columns[i].flex,
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: cells[i],
            ),
          ),
    ],
  );

  Widget _row(WebTableRow row) {
    final content = Container(
      key: row.onTap == null ? row.key : null,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: _cells(row.cells),
    );
    if (row.onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: row.key,
        hoverColor: WebColors.rowHover,
        borderRadius: BorderRadius.circular(8),
        onTap: row.onTap,
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: WebColors.sidebar,
          borderRadius: BorderRadius.circular(8),
        ),
        child: _cells([
          for (final c in columns)
            Text(
              c.label.toUpperCase(),
              style: webText(
                11.5,
                color: WebColors.muted,
                weight: FontWeight.w700,
              ),
            ),
        ]),
      ),
      const SizedBox(height: 6),
      if (rows.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Text(
              emptyText,
              style: webText(14.5, color: WebColors.muted),
            ),
          ),
        )
      else if (scrollable)
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, _) =>
                const Divider(color: WebColors.line, height: 1),
            itemBuilder: (context, i) => _row(rows[i]),
          ),
        )
      else
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(color: WebColors.line, height: 1),
          _row(rows[i]),
        ],
    ],
  );
}

class WebTableRow {
  const WebTableRow({required this.cells, this.key, this.onTap});

  final Key? key;
  final List<Widget> cells;

  /// Opens the row's item, e.g. a student's page.
  final VoidCallback? onTap;
}

/// Plain table cell text, with an optional second line.
class WebCell extends StatelessWidget {
  const WebCell(this.text, {super.key, this.detail, this.strong = false});

  final String text;
  final String? detail;
  final bool strong;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: webText(
          14,
          color: strong ? Colors.white : WebColors.lav,
          weight: strong ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      if (detail != null && detail!.isNotEmpty)
        Text(
          detail!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: webText(12.5, color: WebColors.muted),
        ),
    ],
  );
}

/// A small colored label, e.g. "Open" or "Done".
class WebBadge extends StatelessWidget {
  const WebBadge(this.label, {super.key, this.color = WebColors.gold});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .6)),
      ),
      child: Text(
        label,
        style: webText(12, color: color, weight: FontWeight.w700),
      ),
    ),
  );
}

/// Text field styling for the website.
InputDecoration webInput(String label, {IconData? icon, String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: webText(14, color: WebColors.muted),
      hintStyle: webText(14, color: WebColors.muted),
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: WebColors.lav, size: 20),
      filled: true,
      fillColor: WebColors.ink,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: WebColors.line, width: 1.3),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: WebColors.gold, width: 1.5),
      ),
    );

/// A segmented filter: one chip per option.
class WebSegments extends StatelessWidget {
  const WebSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.keyPrefix = 'segment',
  });

  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: WebColors.ink,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: WebColors.line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (id, label) in options)
          Material(
            color: id == selected ? WebColors.row : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            child: InkWell(
              key: ValueKey('$keyPrefix-$id'),
              borderRadius: BorderRadius.circular(7),
              onTap: () => onSelect(id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  label,
                  style: webText(
                    13,
                    color: id == selected ? WebColors.gold : WebColors.lav,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

String webDate(DateTime? at) => at == null
    ? '—'
    : '${at.year}-${at.month.toString().padLeft(2, '0')}-'
          '${at.day.toString().padLeft(2, '0')}';
