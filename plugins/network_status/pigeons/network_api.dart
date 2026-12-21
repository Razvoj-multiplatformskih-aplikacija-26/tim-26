import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/network_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/rma/network_status/NetworkApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.rma.network_status'),
    dartPackageName: 'network_status',
  ),
)
enum NetworkState { online, offline }

@HostApi()
abstract class NetworkApi {
  NetworkState current();
}

@EventChannelApi()
abstract class NetworkEvents {
  NetworkState changes();
}
