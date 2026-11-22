import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/borrow_model.dart';
import '../../../../data/repositories/borrow_repository.dart';

final userBorrowsStreamProvider = StreamProvider.family<List<BorrowModel>, String>((ref, userId) {
  return ref.watch(borrowRepositoryProvider).watchUserBorrows(userId);
});