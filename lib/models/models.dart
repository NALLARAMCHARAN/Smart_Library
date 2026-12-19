import '../core/constants/app_constants.dart';
import '../core/utils/helpers.dart';

String _s(dynamic v) => (v ?? '').toString();
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;

class AppUser {
  final int id;
  final String username, fullName, role;
  final int? studentId;
  final bool isActive;
  const AppUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    this.studentId,
    this.isActive = true,
  });
  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: _i(m['id']),
        username: _s(m['username']),
        fullName: _s(m['full_name']),
        role: _s(m['role']),
        studentId: m['student_id'] as int?,
        isActive: _i(m['is_active']) == 1,
      );
  bool get isAdmin => role == AppConst.roleAdmin;
  bool get isLibrarian => role == AppConst.roleLibrarian;
  bool get isStudent => role == AppConst.roleStudent;
  bool get canManage => isAdmin || isLibrarian;
}

class Book {
  final int? id;
  final String bookCode, title, author, publisher, isbn, category, edition, shelfNumber, description;
  final int publicationYear, totalCopies, availableCopies;
  final String createdAt;
  const Book({
    this.id,
    required this.bookCode,
    required this.title,
    required this.author,
    this.publisher = '',
    this.isbn = '',
    required this.category,
    this.edition = '',
    required this.publicationYear,
    required this.totalCopies,
    required this.availableCopies,
    this.shelfNumber = '',
    this.description = '',
    this.createdAt = '',
  });
  factory Book.fromMap(Map<String, dynamic> m) => Book(
        id: m['id'] as int?,
        bookCode: _s(m['book_code']),
        title: _s(m['title']),
        author: _s(m['author']),
        publisher: _s(m['publisher']),
        isbn: _s(m['isbn']),
        category: _s(m['category']),
        edition: _s(m['edition']),
        publicationYear: _i(m['publication_year']),
        totalCopies: _i(m['total_copies']),
        availableCopies: _i(m['available_copies']),
        shelfNumber: _s(m['shelf_number']),
        description: _s(m['description']),
        createdAt: _s(m['created_at']),
      );
  Map<String, Object?> toMap() => {
        'book_code': bookCode,
        'title': title,
        'author': author,
        'publisher': publisher,
        'isbn': isbn,
        'category': category,
        'edition': edition,
        'publication_year': publicationYear,
        'total_copies': totalCopies,
        'available_copies': availableCopies,
        'shelf_number': shelfNumber,
        'description': description,
        'created_at': createdAt.isEmpty ? sqlDateTime(DateTime.now()) : createdAt,
      };
  int get issuedCopies => totalCopies - availableCopies;
  String get qrPayload => 'BOOK:$bookCode';
}

class Student {
  final int? id;
  final String registerNumber, name, email, phone, department, section, gender, address, createdAt;
  final int year;
  const Student({
    this.id,
    required this.registerNumber,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.year,
    this.section = '',
    this.gender = '',
    this.address = '',
    this.createdAt = '',
  });
  factory Student.fromMap(Map<String, dynamic> m) => Student(
        id: m['id'] as int?,
        registerNumber: _s(m['register_number']),
        name: _s(m['name']),
        email: _s(m['email']),
        phone: _s(m['phone']),
        department: _s(m['department']),
        year: _i(m['year']),
        section: _s(m['section']),
        gender: _s(m['gender']),
        address: _s(m['address']),
        createdAt: _s(m['created_at']),
      );
  Map<String, Object?> toMap() => {
        'register_number': registerNumber,
        'name': name,
        'email': email,
        'phone': phone,
        'department': department,
        'year': year,
        'section': section,
        'gender': gender,
        'address': address,
        'created_at': createdAt.isEmpty ? sqlDateTime(DateTime.now()) : createdAt,
      };
}

class Librarian {
  final int? id, userId;
  final String employeeId, name, email, phone, username;
  final bool isActive;
  const Librarian({
    this.id,
    this.userId,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.phone,
    this.username = '',
    this.isActive = true,
  });
  factory Librarian.fromMap(Map<String, dynamic> m) => Librarian(
        id: m['id'] as int?,
        userId: m['user_id'] as int?,
        employeeId: _s(m['employee_id']),
        name: _s(m['name']),
        email: _s(m['email']),
        phone: _s(m['phone']),
        username: _s(m['username']),
        isActive: _i(m['is_active']) == 1,
      );
}

class Loan {
  final int id, bookId, studentId, fine;
  final String issueDate, dueDate, status;
  final String? returnDate;
  final String bookTitle, bookCode, studentName, registerNumber;
  const Loan({
    required this.id,
    required this.bookId,
    required this.studentId,
    required this.issueDate,
    required this.dueDate,
    this.returnDate,
    this.fine = 0,
    required this.status,
    this.bookTitle = '',
    this.bookCode = '',
    this.studentName = '',
    this.registerNumber = '',
  });
  factory Loan.fromMap(Map<String, dynamic> m) => Loan(
        id: _i(m['id']),
        bookId: _i(m['book_id']),
        studentId: _i(m['student_id']),
        issueDate: _s(m['issue_date']),
        dueDate: _s(m['due_date']),
        returnDate: m['return_date'] as String?,
        fine: _i(m['fine']),
        status: _s(m['status']),
        bookTitle: _s(m['book_title']),
        bookCode: _s(m['book_code']),
        studentName: _s(m['student_name']),
        registerNumber: _s(m['register_number']),
      );

  String get txnId => 'TXN${id.toString().padLeft(5, '0')}';
  bool get isReturned => status == 'RETURNED';

  int get overdueDays {
    final end = returnDate != null ? DateTime.parse(returnDate!) : DateTime.now();
    final d = dateOnly(end).difference(dateOnly(DateTime.parse(dueDate))).inDays;
    return d > 0 ? d : 0;
  }

  int get currentFine => isReturned ? fine : overdueDays * AppConst.finePerDay;
  String get effectiveStatus => isReturned ? 'RETURNED' : (overdueDays > 0 ? 'OVERDUE' : 'ISSUED');
}

class FinePayment {
  final int id, loanId, amount;
  final String? paymentDate, paymentMode;
  final String status, bookTitle, studentName, registerNumber;
  const FinePayment({
    required this.id,
    required this.loanId,
    required this.amount,
    this.paymentDate,
    this.paymentMode,
    required this.status,
    this.bookTitle = '',
    this.studentName = '',
    this.registerNumber = '',
  });
  factory FinePayment.fromMap(Map<String, dynamic> m) => FinePayment(
        id: _i(m['id']),
        loanId: _i(m['loan_id']),
        amount: _i(m['amount']),
        paymentDate: m['payment_date'] as String?,
        paymentMode: m['payment_mode'] as String?,
        status: _s(m['status']),
        bookTitle: _s(m['book_title']),
        studentName: _s(m['student_name']),
        registerNumber: _s(m['register_number']),
      );
}
