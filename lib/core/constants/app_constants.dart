class AppConst {
  static const appName = 'Smart Library';
  static const tagline = 'QR-powered library management';
  static const loanDays = 14;
  static const finePerDay = 2;
  static const currency = '₹';

  static const roleAdmin = 'ADMIN';
  static const roleLibrarian = 'LIBRARIAN';
  static const roleStudent = 'STUDENT';

  static const defaultStudentPassword = 'Student@123';

  static const categories = [
    'Computer Science',
    'Mathematics',
    'Physics',
    'Electronics',
    'Fiction',
    'Biography',
    'Management',
    'Other',
  ];

  static const departments = [
    'Computer Science',
    'Electronics',
    'Mechanical',
    'Civil',
    'Electrical',
    'Information Technology',
    'Other',
  ];

  static const paymentModes = ['Cash', 'UPI', 'Other'];
}
