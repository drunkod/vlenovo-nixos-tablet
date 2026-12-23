# Sanitized equivalent of deployed preservation module.
# localAuthorizedKeyFile must be an owner-supplied local PUBLIC authorized-key
# file, not a private key. The deployed module's exact key is intentionally
# excluded from this repository.
{ localUser, localAuthorizedKeyFile, ... }: {
  services.openssh.settings.PasswordAuthentication = false;
  users.users.${localUser}.openssh.authorizedKeys.keyFiles = [ localAuthorizedKeyFile ];
}
