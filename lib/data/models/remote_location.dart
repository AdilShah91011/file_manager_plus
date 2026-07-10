enum RemoteType { localNetwork, smb, ftp, sftp, webdav }
enum CloudType { dropbox, googleDrive, oneDrive, box, nextcloud, pCloud, yandex }

class RemoteLocation {
  final String id;
  final RemoteType type;
  final String host;
  final String? username;
  final int? port;
  final String? path;

  const RemoteLocation({
    required this.id,
    required this.type,
    required this.host,
    this.username,
    this.port,
    this.path,
  });

  String get displayName {
    switch (type) {
      case RemoteType.localNetwork: return 'Local Network';
      case RemoteType.smb: return 'SMB - $host';
      case RemoteType.ftp: return 'FTP - $host';
      case RemoteType.sftp: return 'SFTP - $host';
      case RemoteType.webdav: return 'WebDAV - $host';
    }
  }
}

class CloudLocation {
  final String id;
  final CloudType type;
  final String accountEmail;

  const CloudLocation({
    required this.id,
    required this.type,
    required this.accountEmail,
  });

  String get displayName {
    switch (type) {
      case CloudType.dropbox: return 'Dropbox';
      case CloudType.googleDrive: return 'Google Drive';
      case CloudType.oneDrive: return 'OneDrive';
      case CloudType.box: return 'Box';
      case CloudType.nextcloud: return 'Nextcloud';
      case CloudType.pCloud: return 'pCloud';
      case CloudType.yandex: return 'Yandex';
    }
  }
}
