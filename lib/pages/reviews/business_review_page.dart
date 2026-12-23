import 'package:bookify_fe_mhs/routes/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/bloc.dart';

class BusinessReviewsPage extends StatelessWidget {
  BusinessReviewsPage({super.key});

  final TextEditingController searchC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BusinessBloc>();
    if (bloc.state is BusinessStateInitial) {
      bloc.add(BusinessEventLoad());
    }

    return Scaffold(
      appBar: AppBar(title: const Text("BUSINESSES REVIEW")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.pushNamed(Routes.addBusiness);
        },
        icon: const Icon(Icons.add),
        label: const Text('+ Business'),
      ),

      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    autocorrect: false,
                    controller: searchC,
                    decoration: InputDecoration(
                      labelText: "Cari nama bisnis",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    context.read<BusinessBloc>().add(
                      BusinessEventLoad(page: 1, q: searchC.text.trim()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text("CARI"),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocConsumer<BusinessBloc, BusinessState>(
              listener: (context, state) {
                if (state is BusinessStateError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is BusinessStateLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is BusinessStateLoaded) {
                  final result = state.result;
                  if (result.data.isEmpty) {
                    return const Center(child: Text("Belum ada data bisnis."));
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: result.data.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final biz = result.data[index];
                            final authState = context.watch<AuthBloc>().state;
                            final currentUserId = authState is AuthStateLogin
                                ? authState.user.id
                                : null;
                            final isOwner =
                                currentUserId != null &&
                                biz.owner?.id == currentUserId;
                            final reviewBloc = context.read<ReviewBloc>();
                            final reviewState = reviewBloc.state;
                            final alreadyLoaded =
                                reviewState is ReviewStateLoaded &&
                                reviewState.summaries.containsKey(biz.id);

                            if (!alreadyLoaded) {
                              reviewBloc.add(
                                ReviewEventLoadSummary(businessId: biz.id),
                              );
                              reviewBloc.add(
                                ReviewEventLoad(businessId: biz.id),
                              );
                            }
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    title: Text(biz.name),
                                    subtitle: Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 2,
                                      children: [
                                        Text(
                                          '${biz.city ?? '-'} • Owner: ${biz.owner?.name ?? '-'}',
                                        ),
                                        BlocBuilder<ReviewBloc, ReviewState>(
                                          builder: (context, rState) {
                                            if (rState is! ReviewStateLoaded) {
                                              return const SizedBox.shrink();
                                            }
                                            final summary =
                                                rState.summaries[biz.id];
                                            if (summary == null)
                                              return const SizedBox.shrink();

                                            final avgRating =
                                                summary['average_rating'] ??
                                                summary['avg_rating'] ??
                                                summary['rating'] ??
                                                0;

                                            return Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  '• Rating keseluruhan : ',
                                                ),
                                                Text(
                                                  '$avgRating',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(width: 2),
                                                const Icon(
                                                  Icons.star,
                                                  size: 16,
                                                  color: Colors.amber,
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(biz.status),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.info_outline),
                                          onPressed: () {
                                            context.pushNamed(
                                              Routes.detailBusiness,
                                              extra: biz,
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.schedule_outlined,
                                          ),
                                          onPressed: () {
                                            context.pushNamed(
                                              Routes.schedules,
                                              extra: biz.id,
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(Icons.comment),
                                          tooltip: 'Tulis Review',
                                          onPressed: () {
                                            context.pushNamed(
                                              Routes.addReview,
                                              pathParameters: {
                                                'id': biz.id.toString(),
                                              },
                                              extra: biz.name,
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: () {
                                            context.pushNamed(
                                              Routes.editBusiness,
                                              extra: biz,
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () {
                                            context.read<BusinessBloc>().add(
                                              BusinessEventDelete(
                                                biz.id.toString(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  BlocBuilder<ReviewBloc, ReviewState>(
                                    builder: (context, reviewState) {
                                      if (reviewState is! ReviewStateLoaded) {
                                        return const SizedBox.shrink();
                                      }

                                      final bizReviews = reviewState.reviews
                                          .where((r) => r.businessId == biz.id)
                                          .toList();

                                      if (bizReviews.isEmpty) {
                                        return const SizedBox.shrink();
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          0,
                                          16,
                                          12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Divider(height: 12),
                                            ...bizReviews.map((r) {
                                              final hasReply =
                                                  r.ownerReply?.isNotEmpty ??
                                                  false;

                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 6,
                                                ),
                                                child: Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets.all(
                                                    10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey.shade100,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        '⭐ ${r.rating}/5 • ${r.userName ?? 'User #${r.userId}'}',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(r.comment),
                                                      if (hasReply) ...[
                                                        const SizedBox(
                                                          height: 6,
                                                        ),
                                                        Container(
                                                          width:
                                                              double.infinity,
                                                          padding:
                                                              const EdgeInsets.all(
                                                                8,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
                                                                ),
                                                            border: Border.all(
                                                              color: Colors
                                                                  .grey
                                                                  .shade300,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            'Balasan Owner: ${r.ownerReply}',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 12,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                      if (isOwner &&
                                                          !hasReply) ...[
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        _ReplyInputField(
                                                          reviewId: r.id,
                                                          businessId: biz.id,
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: result.isFirstPage
                                  ? null
                                  : () {
                                      context.read<BusinessBloc>().add(
                                        BusinessEventLoad(
                                          page: result.currentPage - 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text("Prev"),
                            ),
                            Text(
                              "Hal ${result.currentPage} / ${result.lastPage} (${result.total})",
                            ),
                            OutlinedButton(
                              onPressed: !result.hasMore
                                  ? null
                                  : () {
                                      context.read<BusinessBloc>().add(
                                        BusinessEventLoad(
                                          page: result.currentPage + 1,
                                          q: searchC.text.trim(),
                                        ),
                                      );
                                    },
                              child: const Text("Next"),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const Center(child: Text("Silakan refresh halaman ini"));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyInputField extends StatefulWidget {
  const _ReplyInputField({required this.reviewId, required this.businessId});

  final int reviewId;
  final int businessId;

  @override
  State<_ReplyInputField> createState() => _ReplyInputFieldState();
}

class _ReplyInputFieldState extends State<_ReplyInputField> {
  final TextEditingController _replyC = TextEditingController();

  @override
  void dispose() {
    _replyC.dispose();
    super.dispose();
  }

  void _sendReply() {
    final text = _replyC.text.trim();
    if (text.isEmpty) return;

    context.read<ReviewBloc>().add(
      ReviewEventReply(
        reviewId: widget.reviewId,
        businessId: widget.businessId,
        ownerReply: text,
      ),
    );
    _replyC.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _replyC,
            decoration: InputDecoration(
              hintText: 'Tulis balasan owner...',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: _sendReply,
          icon: const Icon(Icons.send, size: 20),
          tooltip: 'Kirim balasan',
        ),
      ],
    );
  }
}
