import 'package:bookify_fe_mhs/bloc/bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AddReviewPage extends StatefulWidget {
  const AddReviewPage({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  final int businessId;
  final String businessName;

  @override
  State<AddReviewPage> createState() => _AddReviewPageState();
}

class _AddReviewPageState extends State<AddReviewPage> {
  final TextEditingController _commentC = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Review ${widget.businessName}')),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewStateSaved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            // Muat ulang review bisnis ini lalu kembali
            context.read<ReviewBloc>().add(
              ReviewEventLoad(businessId: widget.businessId),
            );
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
                                businessId: widget.businessId,
                                rating: _rating,
                                comment: comment,
                              ),
                            );
                          },
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Kirim Review'),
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
