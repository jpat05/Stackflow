abstract final class ApiEndpoints {
  static const health = '/healthz';

  static const login = '/auth/login';
  static const register = '/auth/register';
  static const logout = '/auth/logout';
  static const me = '/me';

  static const books = '/books';
  static String book(int id) => '/books/$id';
  static String bookCopies(int bookId) => '/books/$bookId/copies';
  static String copy(int id) => '/copies/$id';
  static String copyStatus(int id) => '/copies/$id/status';

  static const loans = '/loans';
  static String loan(int id) => '/loans/$id';
  static String returnLoan(int id) => '/loans/$id/return';
  static String renewLoan(int id) => '/loans/$id/renew';

  static const settings = '/settings';

  static const members = '/members';
  static const users = '/users';
  static String user(int id) => '/users/$id';
  static String userPassword(int id) => '/users/$id/password';
}
