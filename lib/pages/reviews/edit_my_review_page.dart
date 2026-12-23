import 'package:bookify_fe_mhs/bloc/bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EditReviewPage extends StatefulWidget {
  const EditReviewPage({
    super.key,
    required this.reviewId,
    required this.businessId,
    required this.businessName,
    required this.initialRating,
    required this.initialComment,
  });

  final int reviewId;
  final int businessId;
  final String businessName;
  final int initialRating;
  final String initialComment;

  @override
  State<EditReviewPage> createState() => _EditReviewPageState();
}

class _EditReviewPageState extends State<EditReviewPage> {
  late final TextEditingController _commentC;
  late int _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
    _commentC = TextEditingController(text: widget.initialComment);
  }

  @override
  void dispose() {
    _commentC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit Review ${widget.businessName}')),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewStateSaved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            context.read<ReviewBloc>().add(MyReviewEventLoad(q: ''));
            context.pop(true);
          } else if (state is ReviewStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is ReviewStateLoading;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rating',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _rating,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  items: [1, 2, 3, 4, 5]
                      .map(
                        (e) =>
                            DropdownMenuItem(value: e, child: Text('⭐ $e')),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _rating = val);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentC,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Tulis komentar / review',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final comment = _commentC.text.trim();
                            if (comment.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Komentar tidak boleh kosong'),
                                ),
                              );
                              return;
                            }
                            context.read<ReviewBloc>().add(
                              ReviewEventSave(
                                reviewId: widget.reviewId,
                                businessId: widget.businessId,
                                rating: _rating,
                                comment: comment,
                              ),
                            );
                          },
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}