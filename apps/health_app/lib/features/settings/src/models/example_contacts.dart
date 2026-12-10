typedef ExampleContacts = ({String name, String phone, String email});

abstract interface class ExampleContactsStore {
  Future<ExampleContacts?> read();
  Future<void> save(ExampleContacts contacts);
}
