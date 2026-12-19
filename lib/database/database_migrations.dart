import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/helpers.dart';

class Migrations {
  /// Bump this and add an `if (oldVersion < N)` block in [onUpgrade] for schema changes.
  static const version = 1;

  static Future<void> onCreate(Database db, int v) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        register_number TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        department TEXT NOT NULL,
        year INTEGER NOT NULL,
        section TEXT,
        gender TEXT,
        address TEXT,
        created_at TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        student_id INTEGER,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE books(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_code TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        publisher TEXT,
        isbn TEXT,
        category TEXT NOT NULL,
        edition TEXT,
        publication_year INTEGER,
        total_copies INTEGER NOT NULL CHECK(total_copies >= 0),
        available_copies INTEGER NOT NULL CHECK(available_copies >= 0),
        shelf_number TEXT,
        description TEXT,
        created_at TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE librarians(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        user_id INTEGER NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE loans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        issue_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        return_date TEXT,
        fine INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'ISSUED',
        FOREIGN KEY(book_id) REFERENCES books(id) ON DELETE CASCADE,
        FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE fine_payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        loan_id INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        payment_date TEXT,
        payment_mode TEXT,
        status TEXT NOT NULL DEFAULT 'PENDING',
        FOREIGN KEY(loan_id) REFERENCES loans(id) ON DELETE CASCADE
      )''');

    await db.execute('CREATE INDEX idx_books_title ON books(title)');
    await db.execute('CREATE INDEX idx_books_author ON books(author)');
    await db.execute('CREATE INDEX idx_students_name ON students(name)');
    await db.execute('CREATE INDEX idx_loans_book ON loans(book_id)');
    await db.execute('CREATE INDEX idx_loans_student ON loans(student_id)');
    await db.execute('CREATE INDEX idx_loans_status ON loans(status)');
    await db.execute('CREATE INDEX idx_fines_loan ON fine_payments(loan_id)');
    await db.execute('CREATE INDEX idx_fines_status ON fine_payments(status)');

    await Seed.run(db);
  }

  static Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Example for future versions:
    // if (oldVersion < 2) { await db.execute('ALTER TABLE books ADD COLUMN cover_path TEXT'); }
  }
}

class Seed {
  static Future<void> run(Database db) async {
    final now = DateTime.now();
    String at(int daysFromNow) => sqlDateTime(now.add(Duration(days: daysFromNow)));
    String day(int daysFromNow) => sqlDay(now.add(Duration(days: daysFromNow)));
    final created = sqlDateTime(now);

    // Books
    final books = <List<Object>>[
      ['Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', '9780262046305', 'Computer Science', '4th', 2022, 5, 'A-01'],
      ['Clean Code', 'Robert C. Martin', 'Prentice Hall', '9780132350884', 'Computer Science', '1st', 2008, 4, 'A-02'],
      ['Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', '9780078022159', 'Computer Science', '6th', 2010, 3, 'A-03'],
      ['Operating System Concepts', 'Abraham Silberschatz', 'Wiley', '9781119800361', 'Computer Science', '10th', 2018, 4, 'A-04'],
      ['Engineering Mathematics', 'B. S. Grewal', 'Khanna Publishers', '9788174091352', 'Mathematics', '43rd', 2015, 6, 'B-01'],
      ['Concepts of Physics', 'H. C. Verma', 'Bharati Bhawan', '9788177091878', 'Physics', '1st', 2017, 3, 'C-01'],
      ['Wings of Fire', 'A. P. J. Abdul Kalam', 'Universities Press', '9788173711466', 'Biography', '1st', 1999, 3, 'D-01'],
      ['The Alchemist', 'Paulo Coelho', 'HarperCollins', '9780062315007', 'Fiction', '1st', 1988, 2, 'E-01'],
      ['Digital Electronics', 'Morris Mano', 'Pearson', '9780132774208', 'Electronics', '5th', 2012, 3, 'F-01'],
      ['Artificial Intelligence: A Modern Approach', 'Stuart Russell', 'Pearson', '9780134610993', 'Computer Science', '4th', 2020, 4, 'A-05'],
    ];
    for (var i = 0; i < books.length; i++) {
      final b = books[i];
      await db.insert('books', {
        'book_code': 'BK${(i + 1).toString().padLeft(3, '0')}',
        'title': b[0],
        'author': b[1],
        'publisher': b[2],
        'isbn': b[3],
        'category': b[4],
        'edition': b[5],
        'publication_year': b[6],
        'total_copies': b[7],
        'available_copies': b[7],
        'shelf_number': b[8],
        'description': 'Sample book added for demonstration.',
        'created_at': created,
      });
    }

    // Students
    final students = <List<Object>>[
      ['CS2021001', 'Ravi Teja', 'ravi.teja@example.com', '9876543210', 'Computer Science', 3, 'A'],
      ['CS2021002', 'Sneha Reddy', 'sneha.reddy@example.com', '9876543211', 'Computer Science', 3, 'A'],
      ['EC2022014', 'Kiran Kumar', 'kiran.kumar@example.com', '9876543212', 'Electronics', 2, 'B'],
      ['IT2020007', 'Priya Sharma', 'priya.sharma@example.com', '9876543213', 'Information Technology', 4, 'C'],
    ];
    for (final s in students) {
      await db.insert('students', {
        'register_number': s[0],
        'name': s[1],
        'email': s[2],
        'phone': s[3],
        'department': s[4],
        'year': s[5],
        'section': s[6],
        'gender': '',
        'address': '',
        'created_at': created,
      });
    }

    // Users
    await db.insert('users', {
      'username': 'admin',
      'password_hash': hashPassword('Admin@123'),
      'full_name': 'System Administrator',
      'role': AppConst.roleAdmin,
      'is_active': 1,
      'created_at': created,
    });
    final libUser = await db.insert('users', {
      'username': 'librarian',
      'password_hash': hashPassword('Lib@123'),
      'full_name': 'Lakshmi Devi',
      'role': AppConst.roleLibrarian,
      'is_active': 1,
      'created_at': created,
    });
    await db.insert('librarians', {
      'employee_id': 'EMP001',
      'name': 'Lakshmi Devi',
      'email': 'lakshmi.devi@example.com',
      'phone': '9000000001',
      'user_id': libUser,
    });
    await db.insert('users', {
      'username': 'student',
      'password_hash': hashPassword('Student@123'),
      'full_name': 'Ravi Teja',
      'role': AppConst.roleStudent,
      'student_id': 1,
      'is_active': 1,
      'created_at': created,
    });

    // Loans (book_id, student_id, issueOffset, dueOffset, returnOffset?, fine)
    final loans = <List<int?>>[
      [1, 1, -45, -31, -28, 6],
      [2, 2, -80, -66, -70, 0],
      [3, 1, -20, -6, null, 0],
      [4, 1, -3, 11, null, 0],
      [5, 3, -10, 4, null, 0],
      [1, 2, -100, -86, -90, 0],
    ];
    for (final l in loans) {
      final returned = l[4] != null;
      final id = await db.insert('loans', {
        'book_id': l[0],
        'student_id': l[1],
        'issue_date': at(l[2]!),
        'due_date': day(l[3]!),
        'return_date': returned ? at(l[4]!) : null,
        'fine': l[5],
        'status': returned ? 'RETURNED' : 'ISSUED',
      });
      if (!returned) {
        await db.rawUpdate(
            'UPDATE books SET available_copies = available_copies - 1 WHERE id = ?', [l[0]]);
      }
      if (returned && (l[5] ?? 0) > 0) {
        await db.insert('fine_payments', {
          'loan_id': id,
          'amount': l[5],
          'payment_date': at(l[4]!),
          'payment_mode': 'Cash',
          'status': 'PAID',
        });
      }
    }
  }
}
