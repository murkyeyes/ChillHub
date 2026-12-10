import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../domain/models.dart';
import '../app/app_controller.dart';

IconData kindIcon(ContentKind kind) => switch (kind) {
  ContentKind.audio => Icons.music_note_rounded,
  ContentKind.video => Icons.smart_display_rounded,
  ContentKind.article => Icons.newspaper_rounded,
};
String kindName(ContentKind kind) => switch (kind) {
  ContentKind.audio => 'Nhạc',
  ContentKind.video => 'Video',
  ContentKind.article => 'Tin',
};
String durationLabel(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
void message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
Future<bool> confirm(BuildContext context, String title, String detail) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    ) ??
    false;

class Cover extends StatelessWidget {
  const Cover(this.content, {super.key, this.size = 64});
  final Content content;
  final double size;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = ColoredBox(
      color: colors.secondaryContainer,
      child: Center(
        child: Icon(
          kindIcon(content.kind),
          size: size * .42,
          color: colors.onSecondaryContainer,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        height: size,
        child: content.image.isEmpty
            ? fallback
            : Image.network(
                content.image,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => fallback,
                excludeFromSemantics: true,
              ),
      ),
    );
  }
}

class ContentTile extends StatelessWidget {
  const ContentTile(
    this.content, {
    super.key,
    required this.onTap,
    this.trailing,
  });
  final Content content;
  final VoidCallback onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Cover(content, size: 56),
        title: Text(
          content.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          content.creator.isEmpty ? content.source : content.creator,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: onTap,
        trailing:
            trailing ??
            IconButton(
              tooltip: app.favorites.contains(content.id)
                  ? 'Bỏ lưu'
                  : 'Lưu vào Thư viện',
              icon: Icon(
                app.favorites.contains(content.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              onPressed: () async {
                await app.toggleFavorite(content);
              },
            ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.detail,
    this.action,
  });
  final String title, detail;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 12),
    child: Column(
      children: [
        Icon(
          Icons.inbox_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(detail, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action});
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?action,
      ],
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
    children: children,
  );
}
