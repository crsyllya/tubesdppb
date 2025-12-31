class UserStore {
  static List<Map<String, dynamic>> users = [
    {
      "id": 1,
      "name": "Ali",
      "email": "admin@gmail.com",
      "password": "123",
      "role": "admin",
      "isActive": true,
    },
    {
      "id": 2,
      "name": "Budi",
      "email": "organizer@gmail.com",
      "password": "123",
      "role": "penyelenggara",
      "isActive": true,
    },
    {
      "id": 3,
      "name": "Citra",
      "email": "user@gmail.com",
      "password": "123",
      "role": "pengunjung",
      "isActive": true,
    },
  ];

  static bool isEmailExists(String email) {
    return users.any((u) => u["email"] == email);
  }

  static void addUser(String name, String email, String password, String role) {
  users.add({
    "id": users.length + 1,
    "name": name,
    "email": email,
    "password": password,
    "role": role, // dari dropdown
    "isActive": true,
  });
  }
}
