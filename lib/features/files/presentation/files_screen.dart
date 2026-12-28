import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/document_access.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/remote_files.dart';
import '../application/files_controller.dart';
import '../domain/file_names.dart';
import 'file_actions.dart';
import 'file_labels.dart';
import 'file_tile.dart';
import 'transfer_bar.dart';

/// The files on the server of one session. Figma: 48 Files.
class FilesScreen extends ConsumerWidget {
  const FilesScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = filesControllerProvider(sessionId);
    final controller = ref.watch(provider.notifier);
    final state = ref.watch(provider);
    final actions = FileActions(context, ref, sessionId);
    final folder = state.folder;
    final transfer = state.transfer;
    final canUpload =
        folder != null &&
        !state.isExchanging &&
        ref.watch(documentAccessProvider) != null;
    return PopScope(
      canPop: !controller.isBelowHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) actions.openParent();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.filesTitle),
          actions: [
            ShellTaktIconButton(
              icon: Icons.create_new_folder_rounded,
              label: l10n.filesNewFolder,
              onPressed: folder == null ? null : actions.createFolder,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(AppSpacing.s4),
            child: SizedBox(
              height: AppSpacing.s4,
              child: state.isLoading && folder != null
                  ? const LinearProgressIndicator()
                  : null,
            ),
          ),
        ),
        floatingActionButton: canUpload
            ? FloatingActionButton.extended(
                onPressed: actions.upload,
                icon: const Icon(Icons.upload_rounded),
                label: Text(l10n.filesUpload),
              )
            : null,
        body: ContentWidth(
          child: Column(
            children: [
              Expanded(
                child: switch (state) {
                  FilesState(:final error?) => ErrorView(
                    message: error.label(l10n),
                    retryLabel: l10n.actionRetry,
                    onRetry: controller.start,
                  ),
                  FilesState(:final folder?) => _FolderView(
                    folder: folder,
                    canGoUp: state.canGoUp,
                    isBusy: state.isExchanging,
                    actions: actions,
                  ),
                  _ => const LoadingView(),
                },
              ),
              if (transfer != null)
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.all(AppSpacing.s16),
                  child: TransferBar(
                    transfer: transfer,
                    onCancel: controller.cancelTransfer,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FolderView extends StatelessWidget {
  const _FolderView({
    required this.folder,
    required this.canGoUp,
    required this.isBusy,
    required this.actions,
  });

  /// Room for the button that floats over the last row.
  static const double _bottomPadding = 96;

  final RemoteFolder folder;
  final bool canGoUp;
  final bool isBusy;
  final FileActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final files = folder.files;
    return RefreshIndicator(
      onRefresh: actions.refresh,
      // One scroll view, so the path makes room in landscape.
      child: CustomScrollView(
        key: PageStorageKey(folder.path),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildPath(l10n)),
          if (!folder.isComplete)
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              sliver: SliverToBoxAdapter(
                child: InlineBanner(
                  tone: Tone.warning,
                  message: l10n.filesIncomplete(files.length),
                ),
              ),
            ),
          if (files.isEmpty)
            SliverToBoxAdapter(
              child: StateMessage(
                icon: Icons.folder_open_rounded,
                title: l10n.filesEmptyTitle,
                body: l10n.filesEmptyBody,
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: _bottomPadding),
            sliver: SliverList.builder(
              itemCount: files.length,
              itemBuilder: (_, index) => _buildFile(files[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPath(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s16,
      AppSpacing.s4,
      AppSpacing.s4,
      AppSpacing.s8,
    ),
    child: Row(
      spacing: AppSpacing.s4,
      children: [
        Expanded(child: CodeBox(visibleName(folder.path))),
        ShellTaktIconButton(
          icon: Icons.arrow_upward_rounded,
          label: l10n.filesUp,
          onPressed: canGoUp ? actions.openParent : null,
        ),
      ],
    ),
  );

  Widget _buildFile(RemoteFile file) {
    void showDetails() => actions.showDetails(file, isBusy: isBusy);
    return FileTile(
      key: ValueKey(file.name),
      file: file,
      onTap: file.isFolder ? () => actions.open(file.path) : showDetails,
      onMore: showDetails,
    );
  }
}
