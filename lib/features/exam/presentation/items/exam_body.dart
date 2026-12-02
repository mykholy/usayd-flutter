part of '../exam_screen.dart';

class _ExamBody extends StatelessWidget {
  const _ExamBody({required this.view, required this.viewModel});

  final ExamView view;
  final ExamViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.online,
      builder: (context, online) =>
          BlocBuilder<GenericCubit<String?>, GenericCubitState<String?>>(
            bloc: viewModel.selected,
            builder: (context, selected) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s16,
              children: [
                if (!online.data)
                  InlineAlert(
                    tone: AlertTone.offline,
                    title: l10n.examOfflineTitle,
                    body: l10n.examOfflineBody,
                  ),
                _ExamStatusRow(view: view, viewModel: viewModel),
                UsaydCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: UsaydSpace.s12,
                    children: [
                      Text(context.loc(view.prompt), style: context.type.title),
                      QuranReaderPlaceholder(
                        surahName: context.loc(view.surah),
                        ayahNumbers: view.ayahs,
                        highlighted: view.ayahs.isEmpty
                            ? null
                            : view.ayahs.first,
                      ),
                      Column(
                        children: [
                          for (var i = 0; i < view.options.length; i++)
                            ListRow(
                              title: context.loc(view.options[i].label),
                              leading: Icon(
                                selected.data == view.options[i].id
                                    ? UsaydIcons.circleDot
                                    : UsaydIcons.circle,
                                color: selected.data == view.options[i].id
                                    ? context.tokens.brass
                                    : context.tokens.lineStrong,
                              ),
                              selected: selected.data == view.options[i].id,
                              showDivider: i < view.options.length - 1,
                              onTap: () => viewModel.choose(view.options[i].id),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _ExamSubmit(
                  viewModel: viewModel,
                  online: online.data,
                  hasAnswer: selected.data != null,
                ),
              ],
            ),
          ),
    );
  }
}
