abstract interface class CredentialStore {
  Future<Map<String, String>> read(String projectId);

  Future<void> write(String projectId, Map<String, String> credentials);

  Future<void> delete(String projectId);
}
